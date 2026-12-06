type pir_emulated_location =
  | Pir_a 
  | Pir_b 
  | Pir_o 
  | Pir_f 
let pir_me = Pir_o
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[O] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "O waiting on B..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "o: would have received string from b";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "O received from B" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "O sending to F..." "\027[0m"
let sent = Printf.printf "%s\n%!" "o: would have sent \"Hello there!\" to f"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "O send to F sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "o: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[O] Complete!" "\027[0m"