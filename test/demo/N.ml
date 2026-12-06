type pir_emulated_location =
  | Pir_a 
  | Pir_i 
  | Pir_n 
  | Pir_e 
let pir_me = Pir_n
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[N] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "N waiting on I..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "n: would have received string from i";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "N received from I" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "N sending to E..." "\027[0m"
let sent = Printf.printf "%s\n%!" "n: would have sent \"Hello there!\" to e"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "N send to E sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "n: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[N] Complete!" "\027[0m"