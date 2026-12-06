type pir_emulated_location =
  | Pir_a 
  | Pir_p 
  | Pir_i 
  | Pir_n 
let pir_me = Pir_i
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[I] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "I waiting on P..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "i: would have received string from p";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "I received from P" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "I sending to N..." "\027[0m"
let sent = Printf.printf "%s\n%!" "i: would have sent \"Hello there!\" to n"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "I send to N sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "i: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[I] Complete!" "\027[0m"