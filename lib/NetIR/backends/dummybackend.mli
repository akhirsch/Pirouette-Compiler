(* dummybackend.mli — code generation for the dummy backend

   Only exposes functions used in generation (e.g., we exclude `log`) *)

(* ---- addresses ---- *)
(* Locations take no address, since nothing gets sent *)
module Address : Ast.Address with type 'm t = unit

(* No setup needed, so this generates nothing *)
val init : string -> (string * 'm Address.t) list -> Ppxlib.structure

(* ---- outgoing ---- *)
val send : string -> Ppxlib.expression -> string -> Ppxlib.expression

(* ---- incoming ---- *)
val recv : string -> Ppxlib.core_type -> string -> Ppxlib.expression

(* choose dest label  logs which label got picked for dest *)
val choose : string -> string -> string -> Ppxlib.expression
val recv_label : string -> string -> Ppxlib.expression
