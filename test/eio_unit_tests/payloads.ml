(* Payload type test.

   The runtime stores every value as Obj.t (for the time being, this should 
   later be changed to be an explicit variant like Int of int | String of string | ... ) 
   and Pir_runtime.recv casts it back with Obj.obj, so nothing checks the 
   type at runtime. This test sends a value of every NetIR type from A to B 
   and checks that each one arrives unchanged:

     unit, int (including negative and max_int), float (boxed), char
     (including '\n'), string (including the empty string and escapes),
     bool, user variants (including a multi-argument constructor), and
     closures (one that captures a local variable, and a recursive one).

   Finally B sends a list back to A with an element prepended, so the
   variant is also tested in the other direction.

   How to compile and execute the code:
   dune build
   dune exec ./test/eio_unit_tests/payloads.exe > ./test/eio_unit_tests/generated_payloads.ml

  NEXT BOTH of these lines as one command:
   ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
  ./test/eio_unit_tests/generated_payloads.ml -o ./test/eio_unit_tests/generated_payloads.exe

  Continue with:
  ./test/eio_unit_tests/generated_payloads.exe
  Expected output: one "PASS payload: ..." line per case (20 lines),
  ending with
    PASS payload: intlist round trip B -> A

  CLEAN UP:
  rm -f test/eio_unit_tests/generated_payloads.{ml,cmi,cmx,o,exe}
  *)

open Eio_test_helpers
open A

let participants = [ "A"; "B" ]
let loc_decls = List.map emlocdecl participants

(* data shape := | Circle : float -> shape | Rect : float -> float -> shape *)
let shape_ty = varty "shape"

let shape_decl =
  variantdecl "shape"
    [
      ("Circle", [ floatty ], shape_ty); ("Rect", [ floatty; floatty ], shape_ty);
    ]

let circle r = ConstructorLit ((), ((), "Circle"), [ floatlit r ])
let rect w h = ConstructorLit ((), ((), "Rect"), [ floatlit w; floatlit h ])

(* (label, type, value A sends) for each value that B compares with = *)
let simple_cases =
  [
    ("unit", unitty, unitlit);
    ("int", intty, intlit 42);
    ("negative int", intty, mkneg (intlit 7));
    ("max_int", intty, intlit max_int);
    ("float", floatty, floatlit 3.14);
    ("large float", floatty, floatlit 1e10);
    ("char", charty, charlit 'z');
    ("newline char", charty, charlit '\n');
    ("string", stringty, stringlit "hello");
    ("empty string", stringty, stringlit "");
    ("string with escapes", stringty, stringlit "tab\there \"quoted\"\n");
    ("true", boolty, truelit);
    ("false", boolty, falselit);
    ("intlist", intlist_ty, int_list [ 3; 1; 2 ]);
    ("empty intlist", intlist_ty, nil);
    ("single-arg constructor", shape_ty, circle 1.5);
    ("multi-arg constructor", shape_ty, rect 2.0 3.0);
  ]

(* B's variable name for case i *)
let v i = Printf.sprintf "v%d" i

(* add_k x = x + k, a closure capturing A's local k *)
let k_defn = defndecl "k" [] (intlit 10)

let add_k_defn =
  defndecl "add_k" [] (recabs "add_k" "x" (mkplus (var "x") (var "k")))

(* fact n: a recursive closure *)
let fact_defn =
  defndecl "fact" []
    (recabs "fact" "n"
       (ifte
          (mkleq (var "n") (intlit 1))
          (intlit 1)
          (mktimes (var "n") (call "fact" [ mkminus (var "n") (intlit 1) ]))))

let int_to_int = funty intty intty

let a_prog =
  loc_decls
  @ [ intlist_decl; shape_decl; k_defn; add_k_defn; fact_defn ]
  @ List.mapi
      (fun i (_, _, value) -> defndecl ("_" ^ v i) [] (send value "B"))
      simple_cases
  @ [
      defndecl "_send_add_k" [] (send (var "add_k") "B");
      defndecl "_send_fact" [] (send (var "fact") "B");
      defndecl "echo" [] (recv intlist_ty "B");
      defndecl "_check_echo" []
        (check "payload: intlist round trip B -> A"
           (mkeq (var "echo") (int_list [ 0; 3; 1; 2 ])));
    ]

let b_prog =
  loc_decls
  @ [ intlist_decl; shape_decl ]
  @ List.concat
      (List.mapi
         (fun i (label, ty, value) ->
           [
             defndecl (v i) [] (recv ty "A");
             defndecl
               ("_check_" ^ v i)
               []
               (check ("payload: " ^ label) (mkeq (var (v i)) value));
           ])
         simple_cases)
  @ [
      defndecl "add_k" [] (recv int_to_int "A");
      defndecl "_check_add_k" []
        (check "payload: closure capturing a variable"
           (mkeq (call "add_k" [ intlit 5 ]) (intlit 15)));
      defndecl "fact" [] (recv int_to_int "A");
      defndecl "_check_fact" []
        (check "payload: recursive closure"
           (mkeq (call "fact" [ intlit 5 ]) (intlit 120)));
      (* the intlist case is index 13 in simple_cases *)
      defndecl "_echo" [] (send (cons (intlit 0) (var (v 13))) "A");
    ]

let () = emit [ ("A", a_prog); ("B", b_prog) ]
