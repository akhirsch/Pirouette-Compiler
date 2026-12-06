type pir_emulated_location =
  | Pir_a 
  | Pir_c 
  | Pir_p 
  | Pir_i 
let pir_me = Pir_p
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[P] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "P waiting on C..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "p: would have received string from c";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "P received from C" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "P sending to I..." "\027[0m"
let sent = Printf.printf "%s\n%!" "p: would have sent \"Hello there!\" to i"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "P send to I sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "p: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[P] Complete!" "\027[0m"