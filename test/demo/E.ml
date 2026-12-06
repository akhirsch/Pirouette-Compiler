type pir_emulated_location =
  | Pir_a 
  | Pir_n 
  | Pir_e 
  | Pir_l 
let pir_me = Pir_e
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[E] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "E waiting on N..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "e: would have received string from n";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "E received from n" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "E sending to L..." "\027[0m"
let sent = Printf.printf "%s\n%!" "e: would have sent \"Hello there!\" to l"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "E send to L sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "e: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[E] Complete!" "\027[0m"