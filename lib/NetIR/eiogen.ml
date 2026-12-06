module type NetAST = Ast.AST

open Ppxlib
open Ast_builder.Default

module MkOcamlGen (Net : NetAST) = struct
  (* with this declared now i can write Net.___ avoiding name conflicts *)
  let loc = Location.none
  (* every node in ppxlib AST carries a location *)

  (*------------------- TYPE GENRATION ---------------------------*)
  (* type_gen returns a core_type because a NetIR type becomes an OCaml type node *)
  let rec type_gen (t : Net.typ) : core_type =
    match t with
    | Net.VarTy (_, (_, x)) -> ptyp_constr ~loc (Located.lident ~loc x) []
    (* The parser produces VarTy for named types (ex: the return type in a data
       declaration, or "recv intlist from Alice"), so it becomes a reference to
       that named type rather than a type variable such as 'a *)
    | Net.UnitTy _ -> [%type: unit]
    | Net.IntTy _ -> [%type: int]
    | Net.FloatTy _ -> [%type: float]
    | Net.CharTy _ -> [%type: char]
    | Net.StringTy _ -> [%type: string]
    | Net.BoolTy _ -> [%type: bool]
    | Net.FunTy (_, t1, t2) -> [%type: [%t type_gen t1] -> [%t type_gen t2]]
    | Net.LocTy (_, ids) ->
        Eio_domains_backend.location_type (List.map (fun (_, x) -> x) ids)

  (*TODO*)
  (* the list of locations that the process could be running on the list of names are like variants, 
    and we want to pattern match on that and then if its anything else it will send an error you wont know the list 
    but write the check as a fold at compile time you know what processes will be running determined by the type 
    WHAT PROCESSES is this data allowed to work with in COMING from the user, *)

  (* at some point someone is writing data of this type and then we check it, and your ast should have every type of 
    the ast node, part of the metadata we are taking in type-checked ocaml code *)
  (*------------------- PATTERN GENRATION ---------------------------*)
  (* Convert a NetIR pattern into an OCaml pattern *)
  let rec pattern_gen (p : Net.pattern) : pattern =
    match p with
    | Net.WildcardPat _ -> [%pat? _]
    | Net.VarPat (_, (_, x)) -> pvar ~loc x
    | Net.UnitLitPat _ -> [%pat? ()]
    | Net.IntLitPat (_, n) -> pint ~loc n
    | Net.FloatLitPat (_, f) -> pfloat ~loc (string_of_float f)
    (* ast builder wont take a float it will only take a string so you have to convert
    to get the float pattern *)
    | Net.CharLitPat (_, c) -> pchar ~loc c
    | Net.StringLitPat (_, s) -> pstring ~loc s
    | Net.TrueLitPat _ -> [%pat? true]
    | Net.FalseLitPat _ -> [%pat? false]
    | Net.LocLitPat (_, (_, l)) ->
        ppat_construct ~loc { txt = Lident ("Pir_" ^ l); loc } None
    | Net.ConstructorPat (_, (_, n), ps) ->
        let name = Located.lident ~loc ("Pir_" ^ n) in
        (* Located.lident wraps the string as the identifier that ppat_construct is expecting
      Ppat_construct of Longident.t Asttypes.loc * (string Asttypes.loc list * pattern) option *)
        let converted_ps = List.map pattern_gen ps in
        (* converting each netIR argument pattern to ocaml pattern node *)
        let args =
          match converted_ps with
          | [] -> None
          | [ p ] -> Some p
          | many -> Some (ppat_tuple ~loc many)
          (* ocaml constructors arguments stores arguements as a pattern 
          none, one and tuple *)
        in
        ppat_construct ~loc name args
    | Net.LocNamePat (_, (_, s)) -> pvar ~loc s

  (*------------------- UNOP GENRATION ---------------------------*)
  (* Converts a NetIR unary operator into its OCaml expression *)
  let unop_gen (u : Net.unop) (e : expression) : expression =
    match u with Neg _ -> [%expr ~-[%e e]] | Not _ -> [%expr not [%e e]]

  (*------------------- BINOP GENRATION ---------------------------*)
  (* Convert a NetIR binary operator into its OCaml expression *)
  let binop_gen (b : Net.binop) (e1 : expression) (e2 : expression) : expression
      =
    match b with
    | Net.Plus _ -> [%expr [%e e1] + [%e e2]]
    | Net.Minus _ -> [%expr [%e e1] - [%e e2]]
    | Net.Times _ -> [%expr [%e e1] * [%e e2]]
    | Net.Div _ -> [%expr [%e e1] / [%e e2]]
    | Net.And _ -> [%expr [%e e1] && [%e e2]]
    | Net.Or _ -> [%expr [%e e1] || [%e e2]]
    | Net.Eq _ -> [%expr [%e e1] = [%e e2]]
    | Net.Neq _ -> [%expr [%e e1] <> [%e e2]]
    | Net.Lt _ -> [%expr [%e e1] < [%e e2]]
    | Net.Leq _ -> [%expr [%e e1] <= [%e e2]]
    | Net.Gt _ -> [%expr [%e e1] > [%e e2]]
    | Net.Geq _ -> [%expr [%e e1] >= [%e e2]]

  (*------------------- LABEL GENRATION ---------------------------*)
  (* label_gen extracts the raw string the call sites decide what node to make from it*)
  let label_gen (l : Net.lab) : string =
    (*type lab = Label of name 
    labels are their own type rather than bare strings,*)
    match l with
    | Net.Label (_, n) -> n

  (*------------------- EXPRESSION GENRATION ---------------------------*)
  (* Converts a NetIR expression into an OCaml expression *)
  let rec expr_gen (me : string) (e : Net.expr) : expression =
    let expr_gen = expr_gen me in
    match e with
    | Net.Var (_, (_, n)) -> evar ~loc n
    | Net.UnitLit _ -> [%expr ()]
    | Net.IntLit (_, x) -> eint ~loc x
    | Net.FloatLit (_, f) -> efloat ~loc (string_of_float f)
    | Net.CharLit (_, c) -> echar ~loc c
    | Net.StringLit (_, s) -> estring ~loc s
    | Net.TrueLit _ -> [%expr true]
    | Net.FalseLit _ -> [%expr false]
    | Net.ConstructorLit (_, (_, id), es) ->
        let arg_expr =
          match List.map expr_gen es with
          | [] -> None
          | [ e ] -> Some e
          | many -> Some (pexp_tuple ~loc many)
        in
        (* Constructors are declared with a "Pir_" prefix (see VariantDecl and
           ConstructorPat), so constructor literals must use the same prefix *)
        pexp_construct ~loc { txt = Lident ("Pir_" ^ id); loc } arg_expr
        (* Ppxlib constructor nodes take their arguments as None (no arguments),
            Some e (one argument), or Some tuple (several arguments) *)
    | Net.LocLit (_, (_, n)) ->
        pexp_construct ~loc { txt = Lident ("Pir_" ^ n); loc } None
    | Net.Match (_, e, pes) ->
        (* Turn each NetIR (pattern, body) pair into one OCaml match arm (a [case]).
          ~lhs is the pattern (left of ->), 
          ~rhs the body (right of ->),
          ~guard is the optional [when] clause — NetIR has none, so always None. *)
        let cases =
          List.map
            (fun (pat, body) ->
              case
                ~lhs:(pattern_gen pat) (* NetIR pattern -> OCaml pattern *)
                ~guard:None (* Not implemented in NetIR *)
                ~rhs:(expr_gen body)) (* NetIR body expr -> OCaml expr *)
            pes
        in
        pexp_match ~loc (expr_gen e) cases
        (* pexp_match takes a case list, and case
            case: ~lhs ~guard ~rhs builder just fills in those three fields. 
            So a match node is a subject expression "e" plus a case list 
            That's why in the Match arm you build a list of cases and hand it over where each element is one | p -> e *)
    | Net.RecAbs (_, (_, f), (_, x), e) ->
        [%expr
          let rec [%p pvar ~loc f] = fun [%p pvar ~loc x] -> [%e expr_gen e] in
          [%e evar ~loc f]]
        (* TODO Add "is_free" check for "f", and decide whether or not to add rec depending on the check
            This will cut down on compilation warnings when the compiler is in use.*)
        (*NetIR writes fun f x := e: a function, f, that takes argument x, 
          has body e, and can call itself as f inside the body. 
          "Rec" for recursive, "Abs" for abstraction*)
        (* OCaml's grammar treats "the name being defined" as a pattern -> f and
          "the name being used" as an expression -> e *)
    | Net.FunApp (_, f, a) -> [%expr [%e expr_gen f] [%e expr_gen a]]
    | Net.TypeConstr (_, e, t) -> [%expr ([%e expr_gen e] : [%t type_gen t])]
    | Net.Unop (_, u, e) -> unop_gen u (expr_gen e)
    | Net.Binop (_, b, e1, e2) -> binop_gen b (expr_gen e1) (expr_gen e2)
    (* Communication Primitives *)
    (* Send e to n, e is the payload and n is the name which holds a location
       pass the payload code text AND the value added this so that stdout testing for
       the emulated background log holds more info here that is the payload and what *)
    | Net.Send (_, e, (_, n)) -> Eio_domains_backend.send me (expr_gen e) n
    (* of m * typ * name  Recv t from n
       pass the expected type as text so the log shows it *)
    | Net.Recv (_, t, (_, n)) -> Eio_domains_backend.recv me (type_gen t) n
    | Net.ChooseFor (_, (_, n), l) ->
        Eio_domains_backend.choose me n (label_gen l)
    (* a runtime call with a fixed text l is a Label of name *)
    (* works directly with AllowChoice *)
    | Net.AllowChoice (_, (_, n), bs) ->
        (*  refrence: zola site - Lesson 3 Program *)
        (* receiving from ChooseFor: one side chooses a label, the other allows a set and branches on which arrived *)
        let cases =
          (* cases maps each (label, body) pair in bs into one match branch:
           the label becomes a string-literal pattern on the left, the body becomes the expression on the right*)
          List.map
            (fun (lab, body) ->
              case
                ~lhs:(pstring ~loc (label_gen lab))
                  (* LHS: label being matched  *)
                ~guard:None ~rhs:(expr_gen body)) (* RHS: expression body *)
            bs
        in
        let fallback =
          case
          (*case: ~lhs ~guard ~rhs builder needed to build the ppxlib node through ast_builder *)
            ~lhs:[%pat? other]
            ~guard:None
            ~rhs:
              [%expr
                failwith
                  (Printf.sprintf "unexpected label %s from %s" other
                     [%e estring ~loc n])]
          (* Error Reporting: other is binding a pattern so the error message will icnlude the 
          unexpected label that arrived. *)
        in
        pexp_match ~loc
          (* pexp_match takes a case list, and case
        case: ~lhs ~guard ~rhs *)
          (Eio_domains_backend.recv_label me n)
          (cases @ [ fallback ])
    | Net.AmI (_, e) -> Eio_domains_backend.am_i me (expr_gen e)
    | Net.Print (_, s, s2) -> (
        match s2 with
        | "sending" ->
            [%expr
              Printf.printf "%s%s%s\n%!" "\027[96m" [%e estring ~loc s]
                "\027[0m"]
        | "idle" ->
            [%expr
              Printf.printf "%s%s%s\n%!" "\027[90m" [%e estring ~loc s]
                "\027[0m"]
        | "waiting" ->
            [%expr
              Printf.printf "%s%s%s\n%!" "\027[33m" [%e estring ~loc s]
                "\027[0m"]
        | "done" ->
            [%expr
              Printf.printf "%s%s%s\n%!" "\027[32m" [%e estring ~loc s]
                "\027[0m"]
        | _ -> [%expr Printf.printf "%s\n%!" [%e estring ~loc s]])
    | Net.Sleep (_, x) -> [%expr Unix.sleep [%e eint ~loc x]]

  (*------------------- DECL GENRATION ---------------------------*)
  let decl_gen (me : string) (d : Net.decl) : structure_item =
    let expr_gen = expr_gen me in
    match d with
    | Net.EmulatedLocDecl (_, (_, l)) ->
        [%stri
          let _ =
            let _emulated_location = [%e estring ~loc l] in
            ()]
    | Net.TypeDecl (_, (_, n), t) ->
        Ast_helper.Str.type_ ~loc Recursive
          [ Ast_helper.Type.mk ~loc ~manifest:(type_gen t) { txt = n; loc } ]
    | Net.TypeAliasDecl (_, (_, n), t) ->
        (* n: Name
         t: type  
      To declare an alias, use the type keyword followed by the new name, an equals sign, and the existing type expression)
      ex:
      type user_id = int *)
        let td =
          type_declaration ~loc (* type helper provided by ppx *)
            ~name:(Located.mk ~loc n)
              (* the string n bundled with the source location *)
              (* located.mk: location.make takes the string and does that bundling *)
            ~params:[] (* parameters also none here *)
            ~cstrs:[] (* this is for constraints, which there are none *)
            ~kind:Ptype_abstract
              (* kind is a type_kind which matches either  ptype_abstract ptype_variant or ptype_record 
        ~kind — does this type introduce new structure of its own, NO because its an alias not new
        Ptype_abstract (no, nothing new)
        Ptype_variant [...] (yes, these constructors — A | B of int)
        Ptype_record [...] (yes, these fields — { x : int }). *)
            ~private_:Public
              (* can either be private or public, i chose public *)
            ~manifest:(Some (type_gen t))
          (* manifest: is this equal to some other existing tyoe: YES thats an alias *)
          (* manifest actually gives that = sign *)
        in
        pstr_type ~loc Nonrecursive [ td ]
        (* pstr_type is how we build a a top level type
        the type will not refrence itself type apple = apple is pointless so this is non recursive *)
    | Net.DefnDecl (_, (_, id), ps, e) ->
        let body =
          List.fold_right
            (fun p mkfun -> [%expr fun [%p pattern_gen p] -> [%e mkfun]])
            ps (expr_gen e)
        in
        [%stri let [%p Ast_builder.Default.pvar ~loc id] = [%e body]]
    | Net.ImportDecl (_, (_, n)) ->
        (* TODO: imports are not supported yet; generate no code until they are *)
        Printf.eprintf
          "Warning: import of module %S is not supported yet; skipping it.\n%!"
          n;
        [%stri [@@@ocaml.text "import skipped: not supported yet"]]
        (* the @@@ocaml.txt compiles to nothing, also leaves a note in the generated output 
        showing where the import was*)
    | Net.VariantDecl (_, (_, n), cs) ->
        (* val constructor_declaration :
      loc:location -> 
      name:string loc -> using Located.mk ~loc n (binding the location to the name)
      args:constructor_arguments -> res:core_type option -> constructor_declaration*)
        let constructor_gen ((_, cname), ts, _result) =
          constructor_declaration ~loc
            ~name:(Located.mk ~loc ("Pir_" ^ cname))
              (* constructor names bounded to the location and capatalized *)
            ~args:(Pcstr_tuple (List.map type_gen ts))
              (* will be a tuple the smart constructor looks like this 
        variantDecl "color"[("red", [], varty "color")] *)
            ~res:None
        in
        let td =
          (* val type_declaration :
    loc:location ->
    name:string loc ->
    params:(core_type * (variance * injectivity)) list ->
    cstrs:(core_type * core_type * location) list ->
    kind:type_kind ->
    private_:private_flag -> manifest:core_type option -> type_declaration*)
          type_declaration ~loc ~name:(Located.mk ~loc n) ~params:[] ~cstrs:[]
            ~kind:(Ptype_variant (List.map constructor_gen cs))
            ~private_:Public ~manifest:None
        in
        pstr_type ~loc Recursive [ td ]

  (* pparticipant_gen: generates the OCaml AST for a single participant,
   wrapped in a module containing its identity, type declarations,
   and run function

     [me] is the participant's name (ex "Alice") known at compile time
     [prog] is that participant's NetIR program *)
  let participant_gen (me : string) (prog : Net.program) : structure =
    (* Emulated locations are collected and declared as a single variant, so location
      calls elsewhere in the program can benefit from Ocaml's type checking. This allows
      undeclared emulated locations to be caught as an error.*)
    let emu_loc_delcs, inter_prog =
      List.partition
        (fun x -> match x with Net.EmulatedLocDecl _ -> true | _ -> false)
        prog
    in
    let emu_loc_variant =
      if List.is_empty emu_loc_delcs then
        (* Without this catch, we may create an "empty" variant:
          "type emulated_locations = |", which would cause an error *)
        []
      else
        let emu_loc_variant_cases =
          List.map
            (fun x ->
              match x with
              | Net.EmulatedLocDecl (_, (_, id)) ->
                  constructor_declaration ~loc
                    ~name:(Located.mk ~loc ("Pir_" ^ id))
                    ~args:(Pcstr_tuple [])
                      (* Location constructors have no arguments *)
                    ~res:None
              | _ ->
                  failwith
                    "Partitioning function at the top of program_gen failed")
            emu_loc_delcs
        in
        [
          pstr_type ~loc Recursive
            [
              type_declaration ~loc
                ~name:(Located.mk ~loc "pir_emulated_location")
                ~params:[] ~cstrs:[] ~kind:(Ptype_variant emu_loc_variant_cases)
                ~private_:Public ~manifest:None;
            ];
        ]
    in
    (* Identity header placed at the top of every generated file
       Inside [%e ...] [me] is this function's parameter (the real string)
       Everywhere else inside the quotes [me] is just text in the output *)
    let who_i_am =
      if List.is_empty emu_loc_variant then []
      else
        (* Generated: let pir_me = "Alice"
           Binds [me] so AmI checks like ("A" = me) compile *)
        Eio_domains_backend.who_i_am me
    in
    (* Generate the declarations for this location. *)
    let defn_decls, other_decls =
      List.partition (function Net.DefnDecl _ -> true | _ -> false) inter_prog
    in
    (* Let Header = needs the emu_loc_variant here before who am i, we need this because
    pri_me references a variant constructor that needs to be declared first
    
    example:
    type pir_emulated_location = Pir_Alice | Pir_Bob
    let pir_me = Pir_Alice
    let pir_am_i l = (l = pir_me)  
    
    NOTE: that last line in the example defines a function that takes l
    which is a location and returns a boolean indicating weather that location matches 
    pir_me
    
    so for Alice's module:
    pir_am_i Pir_Alice would be True 
    pir_am_i Pir_Bob would be Flase *)
    let header =
      emu_loc_variant @ who_i_am @ List.map (decl_gen me) other_decls
    in

    let defns = List.map (decl_gen me) defn_decls in

    (* Wrap this location's code in its own module. *)
    Eio_domains_backend.wrap_location me header defns

  (* program_gen: Takes an association list of participant names and their NetIR
   programs, supplied by the upstream compiler.

   Uses a fold to generate and combine the OCaml AST for each
   participant. The shared runtime and entry point are then added
   to produce the complete OCaml program.

   The generated entry point calls Pir_runtime.run, which spawns
   a separate domain for each participant. *)
  let program_gen (participants : (string * Net.program) list) : structure =
    let programs =
      (* The fold is responsible for accumulating all the generated participant modules *)
      List.fold_left
        (fun acc (name, prog) -> acc @ participant_gen name prog)
        [] participants
    in

    let locations = List.map fst participants in

    Eio_domains_backend.runtime @ programs
    @ Eio_domains_backend.entry_point locations
end
