(* http_backend.ml — code generation for the HTTP backend

   Generated programs call into the `Http_runtime` runtime library, which
   sends values between participants over HTTP. *)

(* The HTTP backend sends requests to the host and port it's given *)
module Address : Ast.Address with type 'm t = 'm * string * int = struct
  type 'm t = 'm * string * int

  (* `http://<host>:<port>` + optional '/' suffix.
     Note that we reject user info, paths, queries and fragments. *)
  let address_re = Str.regexp "^http://\\([A-Za-z0-9.-]+\\):\\([0-9]+\\)/?$"
  let keyword = "http"
  (* i.e., we write `http location Bob "http://localhost:8000"` *)

  let of_literal = function
    | None -> Error "locations need an address of the form http://<host>:<port>"
    | Some (m, address) -> (
        (* Failure helper *)
        let fail reason = Error (Printf.sprintf "'%s' %s" address reason) in
        (* Ensure we match *)
        if not (Str.string_match address_re address 0) then
          fail "must be of the form http://<host>:<port>"
        else
          (* Get host *)
          let host = Str.matched_group 1 address in
          (* Get port
             Note: `int_of_string_opt` gives `None` for ports too big for an `int` *)
          match int_of_string_opt (Str.matched_group 2 address) with
          | Some port when port >= 1 && port <= 65535 -> Ok (m, host, port)
          | _ -> fail "must have a port between 1 and 65535")

  let to_literal (m, host, port) =
    Some (m, Printf.sprintf "http://%s:%d" host port)

  let map f (m, host, port) = (f m, host, port)
end

open Ppxlib
open Ast_builder.Default

let loc = Location.none

(* Locations are values of the generated location variant, like in the dummy
   backend. Since we know [me] at compile time, `am_i` doesn't need the
   runtime either. *)
let location_type = Dummybackend.location_type
let who_i_am = Dummybackend.who_i_am
let am_i = Dummybackend.am_i

(* Generated:
   let () = Http_runtime.init ~self:{ Http_runtime.name = "Alice"; host = "localhost"; port = 8000 }
     [ { Http_runtime.name = "Bob"; host = "localhost"; port = 7000 }; ... ] *)
let init (me : string) (locations : (string * 'm Address.t) list) : structure =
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
