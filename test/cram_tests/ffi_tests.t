Test that a variety of external print functions work in compiled NetIR code
  $ dune exec pirc -- "Alice" -f cram_programs/ffi_print.netir -m -o ./print_test.ml
  $ ocamlopt ./print_test.ml -o print_test.exe
  $ ./print_test.exe
  1
  true
  All good!

Test that a function nested in a module (such as List.forall) functions as expected
  $ dune exec pirc -- "Alice" -f cram_programs/ffi_module.netir -m -o ./module_test.ml
  $ ocamlopt ./module_test.ml -o module_test.exe
  $ ./module_test.exe
  true
  false
