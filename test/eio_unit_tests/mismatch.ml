(* Negative tests: the runtime fails when the receiver expects
   something different from what was sent.

   Each scenario is a two-party program (A sends, B receives) that should
   CRASH with a specific Failure:

     label-for-value  A chooses a label, B does a value recv
                      -> Failure("B: expected a value from A, got a label")
     value-for-label  A sends a value, B does an AllowChoice
                      -> Failure("B: expected a label from A, got a value")
     unknown-label    A chooses "maybe", B only allows "yes" / "no"
                      -> Failure("unexpected label maybe from A")

   A crash would stop any program that comes after it, so all three
   scenarios go into ONE generated file, each wrapped like this:

     let () =
       match
         let module Scenario = struct
           module Loc_A = ...  module Loc_B = ...
           let () = Pir_runtime.run [ ("A", Loc_A.run); ("B", Loc_B.run) ]
         end in ()
       with
       | () -> failwith "FAIL ...: program did not crash"
       | exception Failure msg -> (PASS if msg is the expected message)

   The participant modules and the entry point are the backend's normal
   output. Only the try/catch wrapper around them is test code.

   How to compile and execute the code:
   dune build
   dune exec ./test/eio_unit_tests/mismatch.exe > ./test/eio_unit_tests/generated_mismatch.ml

  NEXT BOTH of these lines as one command:
   ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
  ./test/eio_unit_tests/generated_mismatch.ml -o ./test/eio_unit_tests/generated_mismatch.exe

  Continue with:
  ./test/eio_unit_tests/generated_mismatch.exe
  Expected output:
    PASS mismatch: label-for-value
    PASS mismatch: value-for-label
    PASS mismatch: unknown-label

  CLEAN UP:
  rm -f test/eio_unit_tests/generated_mismatch.{ml,cmi,cmx,o,exe}
  *)

open Ppxlib
open Ast_builder.Default

(* ---------------- scenario wrapper (OCaml AST) ---------------- *)

let loc = Location.none

(* scenario name expected items: runs [items] (participant modules + entry
   point) inside a local module and checks that it fails with [expected]. *)
let scenario name expected (items : structure) : structure_item =
  let pass = "PASS mismatch: " ^ name in
  let no_crash = "FAIL mismatch " ^ name ^ ": program did not crash" in
  let wrong = "FAIL mismatch " ^ name ^ ": got " in
  [%stri
    let () =
      match
        let module Scenario = [%m pmod_structure ~loc items] in
        ()
      with
      | () -> failwith [%e estring ~loc no_crash]
      | exception Failure msg ->
          if msg = [%e estring ~loc expected] then
            print_endline [%e estring ~loc pass]
          else failwith ([%e estring ~loc wrong] ^ msg)]

(* ---------------- NetIR programs for each scenario ---------------- *)

open Eio_test_helpers
open A

let participants = [ "A"; "B" ]
let loc_decls = List.map emlocdecl participants

let yes_no_choice =
  allowchoice "A" [ (mklab "yes", unitlit); (mklab "no", unitlit) ]

(* (name, expected Failure message, A's program, B's program) *)
let scenarios =
  [
    ( "label-for-value",
      "B: expected a value from A, got a label",
      [ defndecl "_m" [] (choosefor "B" (mklab "oops")) ],
      [ defndecl "_m" [] (recv intty "A") ] );
    ( "value-for-label",
      "B: expected a label from A, got a value",
      [ defndecl "_m" [] (send (intlit 42) "B") ],
      [ defndecl "_m" [] yes_no_choice ] );
    ( "unknown-label",
      "unexpected label maybe from A",
      [ defndecl "_m" [] (choosefor "B" (mklab "maybe")) ],
      [ defndecl "_m" [] yes_no_choice ] );
  ]

let scenario_item (name, expected, a, b) =
  scenario name expected
    (Gen.participant_gen "A" (loc_decls @ a)
    @ Gen.participant_gen "B" (loc_decls @ b)
    @ Eio_domains_backend.entry_point participants)

let () =
  Pprintast.structure Format.std_formatter
    (Eio_domains_backend.runtime @ List.map scenario_item scenarios);
  Format.pp_print_flush Format.std_formatter ()
