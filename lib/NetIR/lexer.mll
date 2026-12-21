{
open Lexing
open Tokens

exception SyntaxError of string

let next_line lexbuf =
    let pos = lexbuf.lex_curr_p in
    lexbuf.lex_curr_p <- { pos with pos_lnum = pos.pos_lnum + 1; pos_bol = lexbuf.lex_curr_pos }
}

let white = [' ' '\t']+
let digit = ['0'-'9']
let float = (digit)* '.' (digit)+
let newline = '\r' | '\n' | "\r\n"
let int = '-'? digit+
let caps = ['A'-'Z']
let alpha = ['a'-'z' 'A'-'Z']
let location = (caps) (caps | digit)* 
(* We disallow underscores in location literals because otherwise we could not distinguish '_1' as being a
  typical variable, or a location. This distinction is also why locations are forced to be all capitals. *)
let identifier = (alpha | '_') (alpha | digit | '_')*

rule read =
  parse
  | white { read lexbuf }
  | newline { next_line lexbuf; read lexbuf}
  (* Types *)
  | "unit" { UNITTY }
  | "int" { INTTY }
  | "float" { FLOATTY }
  | "char" { CHARTY }
  | "string" { STRINGTY }
  | "bool" { BOOLTY }
  | "location" { LOCTY }
  (* Unops *)
  | "!" { NOT }
  (* Binops *)
  | "+" { PLUS }
  | "-" { MINUS }
  | "*" { TIMES }
  | "/" { DIV }
  | "&&" { AND }
  | "||" { OR }
  | "==" { EQ }
  | "!=" { NEQ }
  | "<" { LT }
  | "<=" { LEQ }
  | ">" { GT }
  | ">=" { GEQ }
  (* Patterns and Expressions *)
  | "()" { UNITLIT }
  | "true" { TRUELIT }
  | "false" { FALSELIT }
  | "->" { ARROW }
  | "=>" { DOUBLEARROW }
  | "_" { WILDCARD }
  | "(" { LPAREN }
  | "[" { LBRACK }
  | "{" { LBRACE }
  | ")" { RPAREN }
  | "]" { RBRACK}
  | "}"  { RBRACE }
  | "|" { BAR }
  (* Lex char/string literals.
     Note: Sub-rules overwrite `lex_start_p`, so we restore it to the opening quote.
     Otherwise, the token would start at the character (for char literals) or
     the closing quote (for string literals). *)
  | "'" { let start = lexbuf.lex_start_p in
          let token = read_char lexbuf in
          lexbuf.lex_start_p <- start;
          token }
  | '"' { let start = lexbuf.lex_start_p in
          let token = read_string (Buffer.create 16) lexbuf in
          lexbuf.lex_start_p <- start;
          token }
  | ":=" { WALRUS }
  | ":" { COLON }
  | ";" { SEMICOLON }
  | "," { COMMA }
  | "match" { MATCH }
  | "with" { WITH }
  | "end" { END }
  | "fun" { FUN }
  | "send" { SEND }
  | "to" { TO }
  | "recv" { RECV }
  | "from" { FROM }
  | "choose" { CHOOSE }
  | "for" { FOR }
  | "allow" { ALLOW }
  | "choice" { CHOICE }
  | "AmI" { AMI }
  (* Declarations *)
  | "emulated location" { EMULATEDLOCDECL }
  | "http location" { HTTPLOCDECL }
  | "type" { TYPEDECL }
  | "import" { IMPORT }
  | "data" { DATA }
  | float as f { FLOATLIT (float_of_string f)}
  | int { INTLIT (int_of_string (Lexing.lexeme lexbuf)) }
  | location as s { LOCLIT s }
  | identifier as s { ID s }
  | eof { EOF }
  | _  { raise (SyntaxError ("Unexpected token: " ^ (Lexing.lexeme lexbuf))) }

and read_char = parse
  | "\\n'"              { CHARLIT ('\n') }
  | "\\t'"              { CHARLIT ('\t') }
  | "\\''"              { CHARLIT ('\'') }
  | "\\\\'"             { CHARLIT ('\\') }
  | eof                 { raise (SyntaxError "Character literal is not terminated") }
  | '\\' _              { raise (SyntaxError ("Unknown escape sequence: " ^ (Lexing.lexeme lexbuf)))}
  | ([^ '\''] as c) "'" { CHARLIT (c) }
  | _                   { raise (SyntaxError ("Invalid character literal: " ^ (Lexing.lexeme lexbuf)))}

and read_string strbuf = parse 
  | "\""            { STRINGLIT (Buffer.contents strbuf) }
  | "\\n"           { Buffer.add_char strbuf '\n'; read_string strbuf lexbuf }
  | "\\t"           { Buffer.add_char strbuf '\t'; read_string strbuf lexbuf }
  | "\\\\"          { Buffer.add_char strbuf '\\'; read_string strbuf lexbuf }
  | "\\\""          { Buffer.add_char strbuf '"';  read_string strbuf lexbuf }
  | "\\" _          { raise (SyntaxError ("Unknown escape sequence: " ^ (Lexing.lexeme lexbuf)))} 
  | [^ '"' '\\']+   { Buffer.add_string strbuf (Lexing.lexeme lexbuf); 
                        read_string strbuf lexbuf }
  | eof             { raise (SyntaxError "String is not terminated") }
