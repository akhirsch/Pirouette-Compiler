type pir_emulated_location =
  | Pir_a 
  | Pir_e 
  | Pir_l 
  | Pir_h 
let pir_me = Pir_l
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[L] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "L waiting on E..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "l: would have received string from e";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "L received from E" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "L sending to H..." "\027[0m"
let sent = Printf.printf "%s\n%!" "l: would have sent \"Hello there!\" to h"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "L send to H sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "l: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[L] Complete!" "\027[0m"