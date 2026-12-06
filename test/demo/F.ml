type pir_emulated_location =
  | Pir_a 
  | Pir_o 
  | Pir_f 
  | Pir_k 
let pir_me = Pir_f
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[F] idle" "\027[0m"
let wait = Printf.printf "%s%s%s\n" "\027[33m" "F waiting on O..." "\027[0m"
let nap = Unix.sleep 1
let inbox =
  Printf.printf "%s\n%!" "f: would have received string from o";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "f received from o" "\027[0m"
let nap = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "F sending to K..." "\027[0m"
let sent = Printf.printf "%s\n%!" "f: would have sent \"Hello there!\" to k"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "F send to K sucessful!" "\027[0m"
let fin =
  Printf.printf "%s\n%!" "f: would have received string from a";
  Random.int 999
let fin2 = Printf.printf "%s%s%s\n" "\027[32m" "[F] Complete!" "\027[0m"