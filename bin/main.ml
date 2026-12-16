open Lexing
module Prettyprint = Netir.Prettyprint.MkPrettify (Netir.Ast.PosInfo_AST)
module Meta = Metainfo.Meta.PosInfo
module DotAST = Netir.Dot_ast.MkDotAST (Netir.Ast.PosInfo_AST)
module Ocamlgen = Netir.Ocamlgen.MkOcamlGen (Netir.Ast.PosInfo_AST)

let _PLACEHOLDER = fun a -> a

let usage_msg =
  "pirouette [<file> | -input <input_string>] [-o <output>] [--pretty]"

(* Variables for different parts of pirouette *)
(* let verbose = ref false *)
let pretty = ref false
let dot = ref false
let input_filename = ref None
let input_string = ref ""
let output_file = ref ""
let dummy_name = ref ""
let eio_name = ref ""

let get_file filename =
  (*we only want to allow for one file*)
  match !input_filename with
  | None -> input_filename := Some filename
  | Some _ -> raise (Arg.Bad "only one input file allowed")

let speclist =
  [
    (* ("-v", Arg.Set verbose, "Output debug information"); *)
    (* ("--verbose", Arg.Set verbose, "Output debug information"); *)
    ("-i", Arg.Set_string input_string, "Input string of code");
    ("--input", Arg.Set_string input_string, "Input string of code");
    ("-o", Arg.Set_string output_file, "Set output file name");
    ("--output", Arg.Set_string output_file, "Set output file name");
    ("-p", Arg.Set pretty, "Pretty-print output");
    ("--pretty", Arg.Set pretty, "Pretty-print output");
    ("-d", Arg.Set dot, "Output DOT code");
    ("--dot", Arg.Set dot, "Output DOT code");
    ("-m", Arg.Set_string dummy_name, "Use the dummy backend");
    ("--dummy", Arg.Set_string dummy_name, "Use the dummy backend");
    ("-e", Arg.Set_string eio_name, "Use the eio backend");
    ("--eio", Arg.Set_string eio_name, "Use the eio backend");
  ]

(* Helper functions for handling asts *) 
let parse lexbuf = Netir.Parser.program Netir.Lexer.read lexbuf
let get_decls ast = Netir.Parsed_ast_processing.process_parsed_ast ast
let prettify ast = Prettyprint.prettify_prog (get_decls ast)
let get_dot ast = DotAST.generate_dot_code Meta.string_of_mi (get_decls ast)

let compiler_output ast =
  (* Different outputs are orthogonal, only one can be used at once *)
  if !pretty then prettify ast (* Output pretty printed code *)
  else if !dot then get_dot ast (* Output code as a dot graph *)
  else
    (* Use backends to output ocaml code *)
    match !dummy_name with
    | "" -> (
        match !eio_name with
        | "" -> failwith "Backends requires location name to be provided"
        | _ -> failwith "eio backend not currently implemented")
    | _ -> (
        match !eio_name with
        | "" ->
            let ocaml_prog = Ocamlgen.program_gen !dummy_name (get_decls ast) in
            Ppxlib.Pprintast.string_of_structure ocaml_prog
        | _ -> failwith "Cannot use multiple backends at once")

let run_compiler ast =
  let output = compiler_output ast in
  match !output_file with
  (* Change output_file to an output stream, stdout for default *)
  | "" -> print_string output
  | f ->
      let output_in_folder = f in
      let oc = open_out output_in_folder in
      output_string oc output;
      close_out oc

let run_compiler_with_error_messaging (lexbuf : lexbuf) =
  (* Test ast for errors, run if none *)
  match parse lexbuf with
  | exception Netir.Parser.Error ->
      let position = lexbuf.Lexing.lex_curr_p in
      Printf.eprintf "Syntax error in %s at line %d, column %d: %s\n"
        position.Lexing.pos_fname position.Lexing.pos_lnum
        (position.Lexing.pos_cnum - position.Lexing.pos_bol)
        (Lexing.lexeme lexbuf);
      exit 1
  | exception Netir.Lexer.SyntaxError msg ->
      let position = lexbuf.Lexing.lex_curr_p in
      Printf.eprintf "Lexer error at %s:%d:%d: %s\n" position.Lexing.pos_fname
        position.Lexing.pos_lnum
        (position.Lexing.pos_cnum - position.Lexing.pos_bol)
        msg
  | ast -> run_compiler ast

(* Main functionality *)
let () =
  (* Get input filename (if it exists) *)
  Arg.parse speclist get_file usage_msg;
  match !input_filename with
  | None -> (
      match !input_string with
      | "" -> failwith "missing input file"
      | input -> run_compiler_with_error_messaging (Lexing.from_string input))
  | Some infile -> (
      match !input_string with
      | "" ->
          (* Extract text from file *)
          let content =
            In_channel.with_open_text infile In_channel.input_all
          in
          run_compiler_with_error_messaging (Lexing.from_string content)
      | _ ->
          failwith
            "can't take an input file and an input string at the same time")
