(* http_backend.ml — code generation for the HTTP backend

   Generated programs call into the `Http_runtime` runtime library, which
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
   let () = Http_runtime.init ~self:{ Http_runtime.name = "Alice"; host = "localhost"; port = 8000 }
     [ { Http_runtime.name = "Bob"; host = "localhost"; port = 7000 }; ... ] *)
let init (me : string) (locations : (string * 'm address) list) : structure =
  let location (name, (_, host, port)) =
    [%expr
      {
        Http_runtime.name = [%e estring ~loc name];
        host = [%e estring ~loc host];
        port = [%e eint ~loc port];
      }]
  in
  let self_and_peers =
    locations |> List.partition (fun (name, _) -> name = me)
  in
  let self, peers =
    match self_and_peers with
    | [ self ], peers -> (self, peers)
    | _ ->
        failwith
          (Printf.sprintf
             "HTTP codegen internal failure: Expected exactly one participant \
              named '%s'"
             me)
  in
  [
    [%stri
      let () =
        Http_runtime.init ~self:[%e location self]
          [%e elist ~loc (peers |> List.map location)]];
  ]

let send (_me : string) (payload : expression) (dest : string) =
  [%expr Http_runtime.send [%e estring ~loc dest] [%e payload]]

(* `Http_runtime.recv` returns any type, so we annotate the one expected *)
let recv (_me : string) (ty : core_type) (src : string) =
  [%expr (Http_runtime.recv [%e estring ~loc src] : [%t ty])]

let choose (_me : string) (dest : string) (label : string) =
  [%expr Http_runtime.choose [%e estring ~loc dest] [%e estring ~loc label]]

let recv_label (_me : string) (src : string) =
  [%expr Http_runtime.recv_label [%e estring ~loc src]]
