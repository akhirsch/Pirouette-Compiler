type pir_emulated_location =
  | Pir_a 
  | Pir_l 
  | Pir_h 
let pir_me = Pir_h
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[H] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "H waiting on L..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "h: would have received string from l";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "H received from L" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "H sending to A..." "\027[0m"
let sent = Printf.printf "%s\n%!" "h: would have sent \"Hello there!\" to a"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "H send to A sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "h: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[H] Complete!" "\027[0m"