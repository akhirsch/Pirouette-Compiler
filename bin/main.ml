open Lexing
module Prettyprint = Netir.Prettyprint.MkPrettify (Netir.Ast.PosInfo_AST)
module Meta = Metainfo.Meta.PosInfo
module DotAST = Netir.Dot_ast.MkDotAST (Netir.Ast.PosInfo_AST)
module Ocamlgen = Netir.Ocamlgen.MkOcamlGen (Netir.Ast.PosInfo_AST)

let _PLACEHOLDER = fun a -> a

let usage_msg =
  "pirouette <name1> [<name2>] ... [--file <file> | --input <input_string>] \
   [-m | -e | -p | -d] [-o <output>] [--pretty]"

(* Variables for different parts of pirouette *)
(* let verbose = ref false *)
let pretty = ref false
let dot = ref false
let input_filename = ref ""
let input_string = ref ""
let output_file = ref ""
let loc_names = ref []
let dummy = ref false
let eio = ref false
let get_loc_names locations = loc_names := locations :: !loc_names

(* Flags that can be given by user *)
let speclist =
  [
    (* ("-v", Arg.Set verbose, "Output debug information"); *)
    (* ("--verbose", Arg.Set verbose, "Output debug information"); *)
    ("-f", Arg.Set_string input_filename, "Input filename");
    ("--file", Arg.Set_string input_filename, "Input filename");
    ("-i", Arg.Set_string input_string, "Input string of code");
    ("--input", Arg.Set_string input_string, "Input string of code");
    ("-o", Arg.Set_string output_file, "Set output file name");
    ("--output", Arg.Set_string output_file, "Set output file name");
    ("-p", Arg.Set pretty, "Pretty-print output");
    ("--pretty", Arg.Set pretty, "Pretty-print output");
    ("-d", Arg.Set dot, "Output DOT code");
    ("--dot", Arg.Set dot, "Output DOT code");
    ("-m", Arg.Set dummy, "Use the dummy backend");
    ("--dummy", Arg.Set dummy, "Use the dummy backend");
    ("-e", Arg.Set eio, "Use the eio backend");
    ("--eio", Arg.Set eio, "Use the eio backend");
  ]

(* Helper functions for handling asts *)
let parse lexbuf = Netir.Parser.program Netir.Lexer.read lexbuf
let get_decls ast = Netir.Parsed_ast_processing.process_parsed_ast ast
let prettify ast = Prettyprint.prettify_prog (get_decls ast)
let get_dot ast = DotAST.generate_dot_code Meta.string_of_mi (get_decls ast)

(* Run backends *)
let rec run_dummy names ast =
  match names with
  | [] -> []
  | h :: t -> Ocamlgen.program_gen h (get_decls ast) :: run_dummy t ast

let compiler_output ast =
  (* Different outputs are orthogonal, only one can be used at once *)
  if !pretty then prettify ast (* Output pretty printed code *)
  else if !dot then get_dot ast (* Output code as a dot graph *)
  else if
    (* Use backends to output ocaml code *)
    !dummy
  then
    if !eio then failwith "Cannot use multiple backends at once"
    else
      let ocaml_progs = run_dummy !loc_names (get_decls ast) in
      match ocaml_progs with
      | [] -> failwith "Backend requires location names"
      | _ :: _ ->
          (* Combine all outputs into a single string *)
          String.concat ""
            (List.map Ppxlib.Pprintast.string_of_structure ocaml_progs)
  else if !eio then failwith "eio backend not currently implemented"
  else failwith "Backends require location names to be provided"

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

(* Entrance point *)
let () =
  (* Get location names (if they exist) *)
  Arg.parse speclist get_loc_names usage_msg;
  match !input_filename with
  | "" -> (
      (* Attempt to use string given as input *)
      match !input_string with
      | "" -> failwith "missing input file"
      | input -> run_compiler_with_error_messaging (Lexing.from_string input))
  | infile -> (
      (* Use given filename *)
      match !input_string with
      | "" ->
          (* Extract text from file *)
          let content = In_channel.with_open_text infile In_channel.input_all in
          run_compiler_with_error_messaging (Lexing.from_string content)
      | _ ->
          failwith
            "can't take an input file and an input string at the same time")
