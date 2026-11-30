(* 
to run this test:
1. dune exec ./test/domaintests/pingpong.exe
2. dune exec ./test/domaintests/pingpong.exe > ./test/domaintests/generated_pingpong.ml
3. ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg ./test/domaintests/generated_pingpong.ml -o ./test/domaintests/generated_pingpong.exe
4. ./test/domaintests/generated_pingpong.exe

This test verifies: Eio backend can take actual NetIR files, generate a complete OCaml program, 
and execute multiple communicating participants in separate domains
*)
open Ppxlib

module A = Netir.Ast.PosInfo_AST
module Gen = Netir.Eiogen.MkOcamlGen (A)

(* Read a NetIR file and process the parsed AST *)
let get_decls filename =
  let channel = open_in filename in
  Fun.protect
    ~finally:(fun () -> close_in channel)
    (fun () ->
      let lexbuf = Lexing.from_channel channel in
      let returned = Netir.Parser.program Netir.Lexer.read lexbuf in
      Netir.Parsed_ast_processing.process_parsed_ast returned)

(* Generate the NetIR program for each participant. *)
let alice_prog =
  get_decls "test/domaintests/alice.netir"

let bob_prog =
  get_decls "test/domaintests/bob.netir"

(* Associate each participant with their NetIR program. *)
let participants =
  [
    ("Alice", alice_prog);
    ("Bob", bob_prog);
  ]

(* Generate the complete OCaml program. *)
let generated = Gen.program_gen participants

let () =
  Pprintast.structure Format.std_formatter generated;
  Format.pp_print_flush Format.std_formatter ()