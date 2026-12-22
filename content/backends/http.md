+++
title = "HTTP Backend"
weight = 2
+++

The HTTP backend generates OCaml code that uses HTTP networking to communicate with other participants. We use the `GET` method for `receive` and `recv_label`, and the `POST` method for `send` and `choose`.

## Addresses

As with all backends, each NetIR file declares the choreography's participants.
But in addition to the participant name, location declaration
in this backend also contain an HTTP location of the form `http://<host>:<port>`.
Namely, the host is a name or IP made of letters, digits, `.` and `-`, and the
port is in the inclusive range from 1 to 65535. We reject paths, queries,
fragments and user info, but allow a trailing `/`.

Each participant has a server thread that listens for messages other
participants send to its own address. To `send` a message to a participant,
it finds the address corresponding to that participant's name and issues
a `POST` request.

## Generated files

To start the aforementioned server, each generated file calls `Http_runtime.init`
before executing anything else. It passes the participant's own name and address,
along with the list of its peers:

```ocaml
let () =
  Http_runtime.init
    ~self:{ Http_runtime.name = "Bob"; host = "localhost"; port = 8001 }
    [{ Http_runtime.name = "Alice"; host = "localhost"; port = 8000 }]
```

`init` starts listening on the given participant's address for `GET` and `POST`
requests sent by other participants. If the generated file calls another
runtime function before `init`, the backend will trap.

## Communication

The NetIR primitives map onto the runtime as follows:

| NetIR | Generated OCaml |
| --- | --- |
| `send X to bob` | `Http_runtime.send "Bob" X` |
| `receive int from bob` | `(Http_runtime.recv "Bob" : int)` |
| `choose L for bob` | `Http_runtime.choose "Bob" "L"` |
| `allow bob choice \| [L] -> ...` | `match Http_runtime.recv_label "Bob" with \| "L" -> ... \| other -> failwith ...` |

`send` and `choose` block until the peer calls the matching `recv` or
`recv_label`. `recv` and `recv_label` block until a message from that peer
arrives. If the label received from `bob` matches none of the `allow` branches,
the program fails.

## Values

Values are sent with OCaml's `Marshal`, so a sent value must be marshalable.
For instance, NetIR programs can't send closures.

`recv` has no way to check the type of what arrives. The generated code
annotates the expected type, and the runtime trusts that annotation. If the
sender and receiver disagree on a type, the result is undefined behavior.

## The runtime

The runtime lives in `lib/NetIR/backends/http_runtime.ml`, and is published as
the `pirc.http_runtime` library. Generated programs link against it, so the
compiler itself does not depend on the HTTP libraries.
