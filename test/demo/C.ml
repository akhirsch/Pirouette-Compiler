type pir_emulated_location =
  | Pir_a 
  | Pir_k 
  | Pir_c 
  | Pir_p 
let pir_me = Pir_c
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[C] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "C waiting on K..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "c: would have received string from k";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "C received from K" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "C sending to P..." "\027[0m"
let sent = Printf.printf "%s\n%!" "c: would have sent \"Hello there!\" to p"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "C send to P sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "c: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[C] Complete!" "\027[0m"