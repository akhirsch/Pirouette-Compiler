Multi_loc_error results print:

  $ dune exec pirc -- -p -f cram_programs/multi_loc_error.netir
  Syntax error in  at line 4, column 7: send
  [1]


  $ dune exec pirc -- -d -f cram_programs/multi_loc_error.netir
  Syntax error in  at line 4, column 7: send
  [1]

  $ dune exec pirc -- -p -f cram_programs/multi_loc_error.netir -o ./output
  Syntax error in  at line 4, column 7: send
  [1]
  $ cat ./output
  cat: ./output: No such file or directory
  [1]

Choose_error results print:

  $ dune exec pirc -- -p -f cram_programs/choose_error.netir
  Syntax error in  at line 3, column 8: choose
  [1]

  $ dune exec pirc -- -d -f cram_programs/choose_error.netir
  Syntax error in  at line 3, column 8: choose
  [1]

  $ dune exec pirc -- -p -f cram_programs/choose_error.netir -o ./output
  Syntax error in  at line 3, column 8: choose
  [1]
  $ cat ./output
  cat: ./output: No such file or directory
  [1]

Send_error results print:

  $ dune exec pirc -- -p -f cram_programs/send_error.netir
  Syntax error in  at line 2, column 14: location
  [1]

  $ dune exec pirc -- -d -f cram_programs/send_error.netir
  Syntax error in  at line 2, column 14: location
  [1]

  $ dune exec pirc -- -p -f cram_programs/send_error.netir -o ./output
  Syntax error in  at line 2, column 14: location
  [1]
  $ cat ./output
  cat: ./output: No such file or directory
  [1]
