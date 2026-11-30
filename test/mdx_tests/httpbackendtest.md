# HTTP backend
The following tests verify that the Http_backend functions generate
the expected OCaml expressions, which call into the `Http_runtime` runtime.
Each function is called with sample arguments, and the resulting AST is
printed using `Pprintast`.

Setup:

```ocaml
open Ppxlib
let loc = Location.none
let show e = print_endline (Pprintast.string_of_expression e)
let int_ty = Ast_builder.Default.ptyp_constr ~loc (Ast_builder.Default.Located.lident ~loc "int") []
```

Init starts the runtime with every declared location:

```ocaml
# print_endline (Pprintast.string_of_structure (Backend.Http_backend.init "Bob" [ ("Alice", ((), "localhost", 8000)); ("Bob", ((), "localhost", 8001)) ]));;
let () =
  Http_runtime.init ~self:"Bob"
    [{ Http_runtime.name = "Alice"; host = "localhost"; port = 8000 };
    { Http_runtime.name = "Bob"; host = "localhost"; port = 8001 }]
- : unit = ()
```

Send passes the payload to the destination:

```ocaml
# show (Backend.Http_backend.send "Bob" (Ast_builder.Default.eint ~loc 3) "Alice");;
Http_runtime.send "Alice" 3
- : unit = ()
```

Recv annotates the expected type:

```ocaml
# show (Backend.Http_backend.recv "Bob" int_ty "Alice");;
(Http_runtime.recv "Alice" : int)
- : unit = ()
```

Choose passes the label to the destination:

```ocaml
# show (Backend.Http_backend.choose "Bob" "Alice" "L");;
Http_runtime.choose "Alice" "L"
- : unit = ()
```

Recv label receives from the source:

```ocaml
# show (Backend.Http_backend.recv_label "Alice" "Bob");;
Http_runtime.recv_label "Bob"
- : unit = ()
```

AmI checks against the participant's constructor:

```ocaml
# show (Backend.Http_backend.am_i "Bob" (Ast_builder.Default.evar ~loc "x"));;
match x with | Pir_Bob -> true | _ -> false
- : unit = ()
```
