(*
   Sequential Communication Test

   Purpose:
   Verify that sequential execution can be accomplished using
   FunApp and RecAbs without introducing Let expressions into NetIR.

   Alice sends an integer to Bob. Bob receives the integer
   and sends another integer back to Alice.

   Print statements are used to observe the execution order.

   How to run this test:

   1. dune exec ./test/domaintests/sequencetest.exe
   2. dune exec ./test/domaintests/sequencetest.exe > ./test/domaintests/generated_sequence.ml
   3. ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg ./test/domaintests/generated_sequence.ml -o ./test/domaintests/generated_sequence.exe
   there will be warnings here for unused variables this is fine
   4. ./test/domaintests/generated_sequence.exe

   Verified output:Alice: sending 42 to Bob
Alice: waiting for Bob
Bob: waiting for Alice
Bob: correctly received 42 from Alice
Bob: sending 100 to Alice
Alice: correctly received 100 from Bob
*)

open Ppxlib

module A = Netir.Nometa
module Gen = Netir.Eiogen.MkOcamlGen (A)

open A

let m = ()
let name s = (m, s)

(* Construct a print statement using function application *)
let print message =
  FunApp
    (m, Var (m, name "print_endline"), StringLit (m, message))

(* Simulate a let binding using RecAbs and FunApp *)
let bind id x e1 e2 =
  FunApp
    (m, RecAbs (m, name ("seq_" ^ id), name x, e2), e1)

(* Evaluate e1 before e2 without using the result of e1 *)
let seq id e1 e2 =
  bind id ("unused_" ^ id) e1 e2

(* Verify that the received value matches the expected value *)
let check_received variable expected success failure =
  Match
    (m, Var (m, name variable),
     [
       (IntLitPat (m, expected), print success);
       (WildcardPat m, print failure);
     ])


(* Alice's expressions *)
let alice =
  seq "a1"
    (print "Alice: sending 42 to Bob")
    (seq "a2"
       (Send (m, IntLit (m, 42), name "Bob"))
       (seq "a3"
          (print "Alice: waiting for Bob")
          (bind "a4" "response"
             (Recv (m, IntTy m, name "Bob"))
             (check_received "response" 100
                "Alice: correctly received 100 from Bob"
                "Alice: ERROR - received incorrect value"))))


(* Bob's expressions *)
let bob =
  seq "b1"
    (print "Bob: waiting for Alice")
    (bind "b2" "received"
       (Recv (m, IntTy m, name "Alice"))
       (seq "b3"
          (check_received "received" 42
             "Bob: correctly received 42 from Alice"
             "Bob: ERROR - received incorrect value")
          (seq "b4"
             (print "Bob: sending 100 to Alice")
             (Send (m, IntLit (m, 100), name "Alice")))))


(* Construct the NetIR program for each participant *)
let alice_prog =
  [
    EmulatedLocDecl (m, name "Alice");
    EmulatedLocDecl (m, name "Bob");
    DefnDecl (m, name "main", [], alice);
  ]

let bob_prog =
  [
    EmulatedLocDecl (m, name "Alice");
    EmulatedLocDecl (m, name "Bob");
    DefnDecl (m, name "main", [], bob);
  ]


(* Associate each participant with their NetIR program *)
let participants = [ ("Alice", alice_prog); ("Bob", bob_prog) ]

(* Generate the complete OCaml program *)
let generated = Gen.program_gen participants

let () =
  Pprintast.structure Format.std_formatter generated;
  Format.pp_print_flush Format.std_formatter ()