type pir_emulated_location =
  | Pir_a 
  | Pir_f 
  | Pir_k 
  | Pir_c 
let pir_me = Pir_k
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[K] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "K waiting on F..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "k: would have received string from f";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "K received from F" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "K sending to C..." "\027[0m"
let sent = Printf.printf "%s\n%!" "k: would have sent \"Hello there!\" to c"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "K send to C sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "k: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[K] Complete!" "\027[0m"