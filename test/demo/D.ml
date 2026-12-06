type pir_emulated_location =
  | Pir_a 
  | Pir_m 
  | Pir_d 
  | Pir_j 
let pir_me = Pir_d
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[D] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "D waiting on M..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "d: would have received string from m";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "D received from M" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "D sending to J..." "\027[0m"
let sent = Printf.printf "%s\n%!" "d: would have sent \"Hello there!\" to j"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "D send to J sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "d: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" " [D] Complete!" "\027[0m"