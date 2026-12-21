(* codegen.ml — the requirements for each backend's code-generation implementation *)

module type S = sig
  module Address : Ast.Address
  (** The address a location is declared with, carrying metadata of
      type ['m] *)

  val location_type : string list -> Ppxlib.core_type
  (** The type of locations *)

  val who_i_am : string -> Ppxlib.structure_item
  (** Binds the participant whose code is being generated *)

  val init : string -> (string * 'm Address.t) list -> Ppxlib.structure
  (** Sets up participant [me] given every declared location and its address.
      Placed after the location declarations, before the program. *)

  val send : string -> Ppxlib.expression -> string -> Ppxlib.expression
  val recv : string -> Ppxlib.core_type -> string -> Ppxlib.expression
  val choose : string -> string -> string -> Ppxlib.expression
  val recv_label : string -> string -> Ppxlib.expression
  val am_i : string -> Ppxlib.expression -> Ppxlib.expression
end
