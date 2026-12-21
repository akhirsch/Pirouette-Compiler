(* http_backend.mli — code generation for the HTTP backend *)

include Codegen.S with type 'm Address.t = 'm * string * int
