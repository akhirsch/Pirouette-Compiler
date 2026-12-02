(* These are helper functions for the eio backend tests (choice, ordering,
   payloads, mismatch).

   NetIR has no let statements or sequencing, so both are made using match statements:
     let_ x e body :  match e with x -> body
     seq a b       :  match a with _ -> b
 *)

module A = Netir.Nometa
module Gen = Netir.Eiogen.MkOcamlGen (A)
open A

(* Function application with several arguments: app f [a; b] = (f a) b *)
let app f args = List.fold_left funapp f args
let call name args = app (var name) args

(* if c then t else e *)
let ifte c t e = mkmatch c [ (truelitpat, t); (falselitpat, e) ]
let seq a b = mkmatch a [ (wildcardpat, b) ]
let let_ x e body = mkmatch e [ (varpat x, body) ]
let concat a b = call "String.cat" [ a; b ]
let print e = call "print_endline" [ e ]
let fail msg = call "failwith" [ stringlit msg ]

(* check name cond: prints "PASS <name>" if cond holds, otherwise fails the
   whole generated program with "FAIL <name>". *)
let check name cond =
  ifte cond (print (stringlit ("PASS " ^ name))) (fail ("FAIL " ^ name))

(* intlist: NetIR has no built-in lists, so participants that exchange lists
   declare  data intlist := | Nil : intlist | Cons : int -> intlist -> intlist *)
let intlist_ty = varty "intlist"

let intlist_decl =
  variantdecl "intlist"
    [ ("Nil", [], intlist_ty); ("Cons", [ intty; intlist_ty ], intlist_ty) ]

let nil = ConstructorLit ((), ((), "Nil"), [])
let cons h t = ConstructorLit ((), ((), "Cons"), [ h; t ])
let int_list ns = List.fold_right (fun n acc -> cons (intlit n) acc) ns nil

(* Generate the full program (runtime + one module per participant + entry
   point) and print it as OCaml source on stdout. *)
let emit (participants : (string * program) list) =
  Ppxlib.Pprintast.structure Format.std_formatter (Gen.program_gen participants);
  Format.pp_print_flush Format.std_formatter ()
