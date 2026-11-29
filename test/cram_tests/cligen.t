Choose prints to stdin:

  $ dune exec pirc -- cram_programs/choose.pir -o ./choose
  $ cat ./choose
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a = Printf.printf "%s\n%!" "Alice: would have chosen L for Alice"

Multi_loc prints to stdin:

  $ dune exec pirc -- cram_programs/multi_loc.pir -o ./multi_loc
  $ cat ./multi_loc
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
  let a = Printf.printf "%s\n%!" "Alice: would have sent 1 to Alice"
  let b = Printf.printf "%s\n%!" "Alice: would have sent 2 to Bob"

Recv prints to stdin:

  $ dune exec pirc -- cram_programs/recv.pir -o ./recv
  $ cat ./recv
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a =
    Printf.printf "%s\n%!" "Alice: would have received int from Alice";
    Random.int 999

Send prints to stdin:

  $ dune exec pirc -- cram_programs/send.pir -o ./send
  $ cat ./send
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a = Printf.printf "%s\n%!" "Alice: would have sent 3 to Alice"
