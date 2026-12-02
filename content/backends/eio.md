+++
title = "Eio Backend"
weight = 2
+++

Eio Documentation can be found on their git page [here](https://github.com/ocaml-multicore/eio). They have a very well written README, so I highly suggest checking it out.

## How Eio works (with fibers)

This is a simple hello world program in OCaml using the Eio library:
`let () = Eio_main.run (fun _env -> Eio.traceln "hello world")`

Often in Eio, you’ll see the OCaml function application operator ‘@@’ being used instead of nested parenthesis, which looks like this:
`let () = Eio_main.run @@ fun _env -> Eio.traceln "hello world"`

Eio_main.run will be used to run all of our programs. It functions as a sort of program wrapper for the Eio library to capture effects, exceptions, and so that Eio can choose the correct concurrency type based on your hardware.

### Simple send and receive example:

`let () =  ` \
 &ensp; `Eio_main.run @@ fun _ -> ` \
 &ensp; `let s = Eio.Stream.create 10 in ` \
 &ensp; `Eio.Fiber.both` \
 &ensp; &ensp; `(fun () -> Eio.Stream.add s 42)` \
 &ensp; &ensp; `(fun () -> Eio.traceln "got %d" (Eio.Stream.take s))`


This example shows a simple concurrent communication between two fibers. Fibers are lightweight threads, so they don’t technically run in parallel. Domains are used for that. 

Here, the number 42 is added to a stream which has a capacity of 10 items. Streams can be thought of as queues where the message is enqueued when it is added with `Eio.Stream.add`and dequeued with `Eio.Stream.take`.

`Eio.Fiber.both` is a function that runs two concurrent fibers and only returns once both have finished. This is a very helpful function for blocking communications between processes, like the simple send and receive above. It also has exception handling so that it fails gracefully if either fiber throws an exception.

## EIO Processes (Fiber vs Domain vs Process)

EIO offers three main ways of representing programs: Fibers, Domains, and Processes. 

`Eio.Fiber`: Fibers are analogous to operating system level threads, where each process/task runs as a thread. There is no fixed limit to how many fibers can be used, so one could have thousands or even more “processes” running at once, but importantly they run in series, not in parallel.

`Eio.Domain_manager`: Domains are heavy weight threads. Though multiple Domains can be run on the same core, it is more fitting for our use case to use one Domain per core and represent every process as a unique domain. This will allow us to run processes in parallel and give us the multiprocessed backend that we want.

`Eio.Process`: Eio processes are used for running external child processes. We don't have any interest in these for the Pirouette backend.

The end goal of our backend is to have true parallelism between processes. That means that one process can do its tasks the same time another process does its own. At the hardware level, that means each task will run on its own core. This is multiprocessing, and Domains will be the tool we use to achieve this. 

## EIO Processes Final Decision

We decided to use Eio.Domain_manager, with each Pirouette location represented by its own OCaml domain. This approach allows locations to execute independently and potentially in parallel, while using Eio.Stream for communication between them.

Before implementing this functionality in the backend, we created two proof-of-concept tests to verify how communication between domains works.

Test 1: Successful Communication (domain_test.ml)

The first test creates two domains, Alice and Bob, and uses an Eio stream to communicate between them. Alice sends the integer 42 using Eio.Stream.add, and Bob receives it using Eio.Stream.take.

The test successfully demonstrated that two domains can communicate through a shared stream on a single machine. It also confirmed that we could use this approach to represent communication between Pirouette locations.

Test 2: Blocked Communication (domaintest2.ml)

The second test was intentionally designed to demonstrate what happens when communication between domains is implemented incorrectly. Instead of sending a value using Eio.Stream.add, Alice attempts to receive a value using Eio.Stream.take. Bob also attempts to receive from the same stream.

Since neither domain sends a message, both domains wait indefinitely for data that never arrives. This demonstrates the blocking behavior of Eio.Stream.take when a stream is empty.

We intentionally included this test to better understand how Eio handles communication when messages are not available and to identify potential problems that could occur in the backend.

Conclusion

Together, these tests demonstrated both successful communication and a failure scenario involving blocked communication between domains. They helped establish that Eio streams are a suitable mechanism for communication between Pirouette locations while also highlighting the importance of correctly coordinating sending and receiving operations.

Based on these results, we decided to move forward with using one domain per Pirouette location, with Eio streams handling communication between them.

## How the backend works

In the dummy backend, we were able to easily implement each of the core backend functions like send, receive, etc with trivial print and failwith statements. With Eio, it was not so simple. Many helper functions had to be created in order to set up a communication network for each process and ensure they could send and receive properly. Additionally, because of the way each process's code needs to be run, we had to create a unique declaration for each one.

All of these helper functions and other declarations are generated by the `eio_domains_backend.ml` program and inserted at the top of the program as an OCaml module during code generation. Declaring it as a module makes it easier to segment it from the rest of the program and prevents naming conflicts between the generated code and the user's code.

The backend takes in a NetIR AST and uses ppxlib to build it into an OCaml AST, which we use to get our final generated OCaml program.

```
NetIR AST  ->  [ Eio Backend ]  ->  OCaml AST
```

---

### Three parts of the generated program

#### 1. The Runtime module

At the top is a runtime module, `Pir_runtime`, which holds all of the Eio-specific communication code like send and receive.

#### 2. Program modules

Next comes one module per location (`Loc_Alice`, `Loc_Bob`, and so on).

Each of these holds that location's type declarations and its identity (`pir_me` and `pir_am_i`), and wraps its definitions in a `run` function so nothing runs until the program actually starts.

#### 3. The Entry Point

Last is an entry point that calls `Pir_runtime.run` with every location's `run` function.

When the program starts, `Pir_runtime.run` sets everything up inside `Eio_main.run`:

- It creates one unbounded `Eio.Stream` for every ordered pair of locations, so `Alice → Bob` and `Bob → Alice` are separate channels, and stores them in a hashtable that maps `(from -> to)`. There is a channel in each direction between every process, so this gives us `n(n-1)` total channels for `n` processes.
- `Eio.Fiber.all` is then used to start every location in its own domain through `Eio.Domain_manager.run`, which lets the locations run in parallel.

---

### Communication

- In each location's code, a NetIR `Send` or `Recv` becomes a call to `Pir_runtime.send` or `Pir_runtime.recv`, which looks up the correct stream and calls `Eio.Stream.add` or `Eio.Stream.take`.
- Choices work the same way: `ChooseFor` sends a `Label` message, and `AllowChoice` receives that label and matches on it.

> Because each location only ever sees an abstract `channel_table`, all of the specifics of Eio stay within the module, and the code for each location is just in standard OCaml.

## Implementation of backend functions

Each function lives in `lib/NetIR/eio_backend/eio_domains_backend.ml` and
generates OCaml code through Ppxlib. Communication calls go through the
`Pir_runtime` module, which wraps Eio.

| Function | Generated code | Eio call |
|---|---|---|
| `location_type` | `pir_emulated_location` | — |
| `who_i_am` | `let pir_me = Pir_Alice` <br> `let pir_am_i l = l = pir_me` | — |
| `send` | `Pir_runtime.send pir_chans ~me ~dest v` | `Eio.Stream.add` |
| `recv` | `(Pir_runtime.recv pir_chans ~me ~src : ty)` | `Eio.Stream.take` |
| `choose` | `Pir_runtime.send_label pir_chans ~me ~dest "label"` | `Eio.Stream.add` |
| `am_i` | `pir_am_i e` | — |

**`location_type`**: Locations are an OCaml variant
(`type pir_emulated_location = Pir_Alice | Pir_Bob`), so the type checker
catches any undeclared location.

**`who_i_am`**: Sets the location's identity (`pir_me`) and defines
`pir_am_i` to compare a location against it.

**`send`**: Wraps the value as `Value (Obj.repr v)` and adds it to the
`(me, dest)` stream.

**`recv`**: Takes the next message from the `(src, me)` stream, blocking until
one arrives, then unwraps it with `Obj.obj`. The generated type annotation
fixes the result type.

**`choose`**: Sends a `Label` instead of a `Value` on the same stream. On the
other side, `AllowChoice` receives the label and matches on it to pick a
branch.

**`am_i`**: Calls `pir_am_i`, so in Alice's module `pir_am_i Pir_Alice` is
`true` and `pir_am_i Pir_Bob` is `false`.