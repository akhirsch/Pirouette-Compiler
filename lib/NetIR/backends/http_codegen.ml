(* http_codegen.ml — code generation for the HTTP backend

   Generated programs call into the `Http_backend` runtime library, which
   sends values between participants over HTTP. *)
open Ppxlib
open Ast_builder.Default

let loc = Location.none

type 'm address = 'm * string * int

(* Locations are values of the generated location variant, like in the dummy
   backend. Since we know [me] at compile time, `am_i` doesn't need the
   runtime either. *)
let location_type = Dummybackend.location_type
let who_i_am = Dummybackend.who_i_am
let am_i = Dummybackend.am_i

(* Generated:
   let () = Http_backend.init ~self:"Alice"
     [ { Http_backend.name = "Alice"; host = "localhost"; port = 8000 }; ... ] *)
let init (me : string) (locations : (string * 'm address) list) : structure =
  let location (name, (_, host, port)) =
    [%expr
      {
        Http_backend.name = [%e estring ~loc name];
        host = [%e estring ~loc host];
        port = [%e eint ~loc port];
      }]
  in
  [
    [%stri
      let () =
        Http_backend.init ~self:[%e estring ~loc me]
          [%e elist ~loc (List.map location locations)]];
  ]

let send (_me : string) (payload : expression) (dest : string) =
  [%expr Http_backend.send [%e estring ~loc dest] [%e payload]]

(* `Http_backend.recv` returns any type, so we annotate the one expected *)
let recv (_me : string) (ty : core_type) (src : string) =
  [%expr (Http_backend.recv [%e estring ~loc src] : [%t ty])]

let choose (_me : string) (dest : string) (label : string) =
  [%expr Http_backend.choose [%e estring ~loc dest] [%e estring ~loc label]]

let recv_label (_me : string) (src : string) =
  [%expr Http_backend.recv_label [%e estring ~loc src]]
