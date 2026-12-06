type pir_emulated_location =
  | Pir_a 
  | Pir_g 
  | Pir_m 
  | Pir_d 
let pir_me = Pir_m
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[M] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "M waiting on G..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "m: would have received string from g";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "M received from G" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "M sending to D..." "\027[0m"
let sent = Printf.printf "%s\n%!" "m: would have sent \"Hello there!\" to d"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "M send to D sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "m: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[M] Complete!" "\027[0m"