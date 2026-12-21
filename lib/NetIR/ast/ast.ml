(** The address of a location, which differs across backends. For instance, the
    dummy backend needs none, while the HTTP backend needs a host and port. *)
module type Address = sig
  type 'm t
  (** An address, with metadata of type ['m] *)

  val keyword : string
  (** The keyword before `location` in a declaration. For instance, `emulated`
      for a dummy address' `emulated location Bob` declaration. *)

  val of_literal : ('m * string) option -> ('m t, string) result
  (** Builds an address from the string literal that may follow the location's
      name (e.g., `"http://localhost:8000"`), or returns an error *)

  val to_literal : 'm t -> ('m * string) option
  (** The string literal the address was built from, if any *)
  (* TODO: Examine how useful this is *)

  val map : ('a -> 'b) -> 'a t -> 'b t
  (** Changes the address's metadata *)
end

module type AST = sig
  type m
  type name = m * string

  module Address : Address

  type address = m Address.t
  (** The backend-specific address of a location *)

  type typ =
    | VarTy of m * name
    | UnitTy of m
    | IntTy of m
    | FloatTy of m
    | CharTy of m
    | StringTy of m
    | BoolTy of m
    | FunTy of m * typ * typ
    | LocTy of m * name list (* [LocTy l] is the type of locations named in l *)

  type pattern =
    | WildcardPat of m
    | VarPat of m * name
    | UnitLitPat of m
    | IntLitPat of m * int
    | FloatLitPat of m * float
    | CharLitPat of m * char
    | StringLitPat of m * string
    | TrueLitPat of m
    | FalseLitPat of m
    | LocLitPat of m * name
    | ConstructorPat of m * name * pattern list
    | LocNamePat of m * name

  type unop = Neg of m | Not of m

  type binop =
    | Plus of m
    | Minus of m
    | Times of m
    | Div of m
    | And of m
    | Or of m
    | Eq of m
    | Neq of m
    | Lt of m
    | Leq of m
    | Gt of m
    | Geq of m

  type lab = Label of name

  type expr =
    | Var of m * name
    | UnitLit of m
    | IntLit of m * int
    | FloatLit of m * float
    | CharLit of m * char
    | StringLit of m * string
    | TrueLit of m
    | FalseLit of m
    | ConstructorLit of m * name * expr list
    | LocLit of m * name
    | Match of m * expr * (pattern * expr) list
    | RecAbs of m * name * name * expr
    | FunApp of m * expr * expr
    | TypeConstr of m * expr * typ
    | Unop of m * unop * expr
    | Binop of m * binop * expr * expr
    (* Communication Primitives *)
    | Send of m * expr * name (* Send e to n *)
    | Recv of m * typ * name (* Recv t from n *)
    | ChooseFor of m * name * lab
    | AllowChoice of m * name * (lab * expr) list
    (* Location-Checking Primitive *)
    | AmI of m * expr

  type decl =
    | LocationDecl of m * name * address
      (* A location with the given name and address *)
    | TypeDecl of m * name * typ (* Declares the type of a program binding *)
    | TypeAliasDecl of m * name * typ
    | DefnDecl of m * name * pattern list * expr
    | ImportDecl of m * name
    | VariantDecl of m * name * (name * typ list * typ) list

  type program = decl list
end

module MkAST (M : Metainfo.Meta.Metainfo) (A : Address) = struct
  type m = M.t
  type name = M.t * string

  module Address = A

  type address = m A.t

  type typ =
    | VarTy of M.t * name
    | UnitTy of M.t
    | IntTy of M.t
    | FloatTy of M.t
    | CharTy of M.t
    | StringTy of M.t
    | BoolTy of M.t
    | FunTy of M.t * typ * typ
    | LocTy of m * name list (* [LocTy l] is the type of locations named in l *)

  type pattern =
    | WildcardPat of M.t
    | VarPat of M.t * name
    | UnitLitPat of M.t
    | IntLitPat of M.t * int
    | FloatLitPat of M.t * float
    | CharLitPat of M.t * char
    | StringLitPat of M.t * string
    | TrueLitPat of M.t
    | FalseLitPat of M.t
    | LocLitPat of M.t * name
    | ConstructorPat of M.t * name * pattern list
    | LocNamePat of m * name

  type unop = Neg of M.t | Not of M.t

  type binop =
    | Plus of M.t
    | Minus of M.t
    | Times of M.t
    | Div of M.t
    | And of M.t
    | Or of M.t
    | Eq of M.t
    | Neq of M.t
    | Lt of M.t
    | Leq of M.t
    | Gt of M.t
    | Geq of M.t

  type lab = Label of name

  type expr =
    | Var of M.t * name
    | UnitLit of M.t
    | IntLit of M.t * int
    | FloatLit of M.t * float
    | CharLit of M.t * char
    | StringLit of M.t * string
    | TrueLit of M.t
    | FalseLit of M.t
    | ConstructorLit of M.t * name * expr list
    | LocLit of M.t * name
    | Match of M.t * expr * (pattern * expr) list
    | RecAbs of M.t * name * name * expr
    | FunApp of M.t * expr * expr
    | TypeConstr of M.t * expr * typ
    | Unop of M.t * unop * expr
    | Binop of M.t * binop * expr * expr
    (* Communication Primitives *)
    | Send of m * expr * name (* Send e to n *)
    | Recv of m * typ * name (* Recv t from n *)
    | ChooseFor of m * name * lab
    | AllowChoice of m * name * (lab * expr) list
    (* Location-Checking Primitive *)
    | AmI of m * expr

  type decl =
    | LocationDecl of m * name * address
    | TypeDecl of M.t * name * typ
    | TypeAliasDecl of M.t * name * typ
    | DefnDecl of M.t * name * pattern list * expr
    | ImportDecl of M.t * name
    | VariantDecl of M.t * name * (name * typ list * typ) list

  type program = decl list
end
