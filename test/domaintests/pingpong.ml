(* 
to run this test:
1. dune exec ./test/domaintests/pingpong.exe
2. dune exec ./test/domaintests/pingpong.exe > ./test/domaintests/generated_pingpong.ml
3. ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg ./test/domaintests/generated_pingpong.ml -o ./test/domaintests/generated_pingpong.exe
4. ./test/domaintests/generated_pingpong.exe

the expected output:
Alice: sending 42 to Bob
Alice: waiting for Bob
Bob: waiting for Alice
Bob: received message from Alice
42
Bob: sending response to Alice
Alice: received response from Bob
43

This test verifies: Eio backend can take actual NetIR files, generate a complete OCaml program, 
and execute multiple communicating participants in separate domains
*)
open Ppxlib
module A = Netir.Ast.PosInfo_AST
module Gen = Netir.Eiogen.MkOcamlGen (A)

(* Read a NetIR file and process the parsed AST *)
let get_decls filename =
  let channel = open_in filename in
  (* makes sure that the file is closed even if the parsing fails *)
  Fun.protect
    ~finally:(fun () -> close_in channel)
    (fun () ->
      (* creates a lexer buffer from the input file *)
      let lexbuf = Lexing.from_channel channel in
      (* uses the netIR lexer and parser to construct the parsed AST *)
      let returned = Netir.Parser.program Netir.Lexer.read lexbuf in
      (* processes the parsed AST into declarations fro code gen *)
      Netir.Parsed_ast_processing.process_parsed_ast returned)

(* Generate the NetIR program for each participant. *)
let alice_prog = get_decls "test/domaintests/alice.netir"
let bob_prog = get_decls "test/domaintests/bob.netir"

(* Associate each participant with their NetIR program. *)
let participants = [ ("Alice", alice_prog); ("Bob", bob_prog) ]

(* Generate the complete OCaml program, participants is the association list 
that has the me and the participants program  *)
let generated = Gen.program_gen participants

let () =
  Pprintast.structure Format.std_formatter generated;
  Format.pp_print_flush Format.std_formatter ()
