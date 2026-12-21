(* The addresses of locations. *)

(* The dummy backend doesn't send anything, so a location has no address *)
module Dummy : Ast.Address with type 'm t = unit = struct
  type 'm t = unit

  let keyword = "emulated" (* i.e., we write `emulated location Bob` *)
  let of_literal _ = Ok () (* the parser ensures we don't get a literal. *)
  let to_literal () = None
  let map _ () = ()
end

(* The HTTP backend sends requests to the host and port it's given *)
module Http : Ast.Address with type 'm t = 'm * string * int = struct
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
