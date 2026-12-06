type pir_emulated_location =
  | Pir_a 
  | Pir_b 
  | Pir_c 
  | Pir_d 
  | Pir_e 
  | Pir_f 
  | Pir_g 
  | Pir_h 
  | Pir_i 
  | Pir_j 
  | Pir_k 
  | Pir_l 
  | Pir_m 
  | Pir_n 
  | Pir_o 
  | Pir_p 
let pir_me = Pir_a
let idle = Printf.printf "%s%s%s\n" "\027[90m" "[A] idle" "\027[0m"
let start = Unix.sleep 1
let sending =
  Printf.printf "%s%s%s\n" "\027[96m" "A sending to G..." "\027[0m"
let sent = Printf.printf "%s\n%!" "a: would have sent \"Hello there!\" to g"
let nap = Unix.sleep 1
let succ =
  Printf.printf "%s%s%s\n" "\027[96m" "A send to G sucessful!" "\027[0m"
let nap = Unix.sleep 1
let waiting =
  Printf.printf "%s%s%s\n" "\027[33m" "A waiting on H..." "\027[0m"
let inbox =
  Printf.printf "%s\n%!" "a: would have received string from h";
  Random.int 999
let nap = Unix.sleep 1
let received =
  Printf.printf "%s%s%s\n" "\027[33m" "A received from H" "\027[0m"
let nap = Unix.sleep 1
let endb =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to b"
let endc =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to c"
let endd =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to d"
let ende =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to e"
let endf =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to f"
let endg =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to g"
let endh =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to h"
let endi =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to i"
let endj =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to j"
let endk =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to k"
let endl =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to l"
let endm =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to m"
let endn =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to n"
let endo =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to o"
let endp =
  Printf.printf "%s\n%!"
    "a: would have sent \"[A] Complete! Message passed through all nodes!\" to p"