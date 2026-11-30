open Ppxlib

(*
   Unexpected Label Error Reporting Test

   Purpose:
   This test verifies that the Eio backend correctly reports an error
   when a participant receives an unexpected label.

   Alice sends the label "stop" to Bob, but Bob is expecting the label
   "continue".

   Unlike labeltest.ml, this is a negative test. We are intentionally
   creating invalid communication to see how the generated program
   handles and reports the error.

   Verifies: that the fallback case generated for allowchoice is
   executed when an unexpected label is received.

   How to run this test:

   1. Inspect the generated OCaml AST:
      dune exec ./test/domaintests/labelerrortest.exe

   2. Generate the OCaml program:
      dune exec ./test/domaintests/labelerrortest.exe \
        > ./test/domaintests/generated_label_error.ml

   3. Compile the generated program:
      ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
        -I test/domaintests \
        -w +a -warn-error -a \
        ./test/domaintests/generated_label_error.ml \
        -o ./test/domaintests/generated_label_error.exe

      Note:
      We are not suppressing compiler warnings, we are allowing
      compilation without treating warnings as errors.

      Warning 70 (missing-mli) is expected because we are compiling
      without an explicit interface file.

   4. Execute the generated program:
      ./test/domaintests/generated_label_error.exe

   5. Check the exit status:
      echo $?

   Expected Results:
   - OCaml code generation succeeds.
   - Compilation succeeds.
   - Alice sends the label "stop".
   - Bob receives an unexpected label.
   - The program reports an error containing:
       "unexpected label stop from Alice"
   - The program returns a nonzero exit status.

   The test is successful if the program fails for the expected reason.
   A compilation error or an unrelated runtime error does not mean
   this test has passed.

   Cleanup:
   Remove the extra files created by the previous commands:
      rm -f test/domaintests/generated_label_error.{ml,mli,cmi,cmx,o,exe}

   Related Test:
   labeltest.ml verifies successful label communication between
   two participants.
*)

module A = Netir.Nometa
module Gen = Netir.Eiogen.MkOcamlGen (A)

open A

(* Alice intentionally sends an unexpected label to Bob. *)
let alice_prog =
  [
    emlocdecl "Alice";
    emlocdecl "Bob";
    defndecl "_send_label" []
      (choosefor "Bob" (mklab "stop"));
  ]

(* Bob only expects the label "continue", receiving "stop"
   should trigger the generated error handling. *)
let bob_prog =
  [
    emlocdecl "Alice";
    emlocdecl "Bob";
    defndecl "_receive_label" []
      (allowchoice "Alice"
         [
           (mklab "continue", unitlit);
         ]);
  ]

(* Generate the complete program with both participants. *)
let generated =
  Gen.choreography_gen
    [
      ("Alice", alice_prog);
      ("Bob", bob_prog);
    ]

(* Print the generated OCaml code to the terminal. *)
let () =
  Pprintast.structure Format.std_formatter generated;
  Format.pp_print_flush Format.std_formatter ()