(* dummybackend.ml — code generation for the dummy backend

   Generated files call into this when they run
   nothing actually gets sent or recieved we just log it *)

(* The dummy backend doesn't send anything, so a location has no address *)
module Address : Ast.Address with type 'm t = unit = struct
  type 'm t = unit

  let keyword = "emulated" (* i.e., we write `emulated location Bob` *)
  let of_literal _ = Ok () (* the parser ensures we don't get a literal. *)
  let to_literal () = None
  let map _ () = ()
end

open Ppxlib
open Ast_builder.Default

let loc = Location.none

(* ---- setup ---- *)
(* Locations take no address and nothing gets sent, so there's nothing to set
   up *)
let init _me _locations = []

(* ---- log helper ---- *)
(* print to stdout instead of a file
   cram captures this directly so no log files to clean up *)
let log (me : string) (msg : string) : Ppxlib.expression =
  [%expr Printf.printf "%s\n%!" [%e estring ~loc (me ^ ": " ^ msg)]]

(* ---- outgoing ----
   what is the code text of the payload so the log shows whats being sent *)
let send (me : string) (payload : expression) (dest : string) =
  let what = Pprintast.string_of_expression payload in
  log me ("would have sent " ^ what ^ " to " ^ dest)

(* ---- incoming ----
   ty:  is the type we expected to get so the log shows that
   still no real value to give back so Random.int for now *)
let recv (me : string) (ty : core_type) (src : string) : expression =
  let ty_text = Format.asprintf "%a" Pprintast.core_type ty in
  let log_expr = log me ("would have received " ^ ty_text ^ " from " ^ src) in
  [%expr
    [%e log_expr];
    Random.int 999]
(* using random.int because we are not actually logging any of the communications
    being sent back and fourth, we are generating a placeholder value without actually 
    transferring data *)

(* logs which label got picked for dest *)
let choose (me : string) (dest : string) (label : string) =
  log me ("would have chosen " ^ label ^ " for " ^ dest)

let recv_label (me : string) (src : string) =
  let log_expr = log me ("would have received a label from " ^ src) in
  [%expr
    [%e log_expr];
    Random.int 999]
