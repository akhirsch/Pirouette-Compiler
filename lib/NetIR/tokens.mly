(* The tokens shared by the lexer and the parser.
   We declare tokens in their own file so the lexer doesn't depend on which
   address the parser builds. *)

(* Type literals *)
%token UNITTY INTTY FLOATTY CHARTY STRINGTY BOOLTY ARROW LOCTY

(*Unop*)
%token MINUS NOT

(*Binop*)
%token PLUS TIMES DIV AND OR EQ NEQ LT LEQ GT GEQ

(*Expr*)
%token <int> INTLIT
%token <float> FLOATLIT
%token <char> CHARLIT
%token <string> ID
%token <string> STRINGLIT LOCLIT
%token TRUELIT FALSELIT MATCH WITH END UNITLIT
%token SEND RECV CHOOSE CHOICE AMI TO FROM FOR
%token TYPEDECL COLON WALRUS IMPORT BAR
%token EMULATEDLOCDECL HTTPLOCDECL DOUBLEARROW
%token WILDCARD LPAREN RPAREN LBRACK RBRACK 
%token LBRACE RBRACE FUN ALLOW DATA COMMA SEMICOLON
%token EOF

%%
