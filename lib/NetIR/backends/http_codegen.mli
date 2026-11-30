(* http_codegen.mli — code generation for the HTTP backend *)

include Codegen.S with type 'm address = 'm * string * int
