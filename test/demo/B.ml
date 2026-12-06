type pir_emulated_location =
  | Pir_a 
  | Pir_j 
  | Pir_b 
  | Pir_o 
let pir_me = Pir_b
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[B] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "B waiting on J..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "b: would have received string from j";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "B received from J" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "B sending to O..." "\027[0m"
let sent = Printf.printf "%s\n%!" "b: would have sent \"Hello there!\" to o"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "B send to O sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "b: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[B] Complete!" "\027[0m"