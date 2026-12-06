type pir_emulated_location =
  | Pir_a 
  | Pir_g 
  | Pir_m 
let pir_me = Pir_g
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[G]" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "G waiting on A..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "g: would have received string from a";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "G received from A" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "G sending to M..." "\027[0m"
let sent = Printf.printf "%s\n%!" "g: would have sent \"Hello there!\" to m"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "G send to M sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "g: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[G] Complete!" "\027[0m"