module Pir_runtime :
  sig
    type channel_table
    val send : channel_table -> me:string -> dest:string -> 'a -> unit
    val send_label :
      channel_table -> me:string -> dest:string -> string -> unit
    val recv : channel_table -> me:string -> src:string -> 'a
    val recv_label : channel_table -> me:string -> src:string -> string
    val run : (string * (channel_table -> unit)) list -> unit
  end =
  struct
    type msg =
      | Value of Obj.t 
      | Label of string 
    type channel_table = ((string * string), msg Eio.Stream.t) Hashtbl.t
    let make_chans (locs : string list) =
      (let channel_hashtable = Hashtbl.create 16 in
       List.iter
         (fun s ->
            List.iter
              (fun d ->
                 if s <> d
                 then
                   Hashtbl.add channel_hashtable (s, d)
                     (Eio.Stream.create max_int)) locs) locs;
       channel_hashtable : channel_table)
    let channel (c : channel_table) src dst =
      match Hashtbl.find_opt c (src, dst) with
      | Some s -> s
      | None -> failwith (Printf.sprintf "no such channel %s -> %s" src dst)
    let send c ~me  ~dest  v =
      Eio.Stream.add (channel c me dest) (Value (Obj.repr v))
    let send_label c ~me  ~dest  l =
      Eio.Stream.add (channel c me dest) (Label l)
    let recv c ~me  ~src  =
      match Eio.Stream.take (channel c src me) with
      | Value v -> Obj.obj v
      | Label _ ->
          failwith
            (me ^ (": expected a value from " ^ (src ^ ", got a label")))
    let recv_label c ~me  ~src  =
      match Eio.Stream.take (channel c src me) with
      | Label l -> l
      | Value _ ->
          failwith
            (me ^ (": expected a label from " ^ (src ^ ", got a value")))
    let run (progs : (string * (channel_table -> unit)) list) =
      Eio_main.run @@
        (fun env ->
           let dm = Eio.Stdenv.domain_mgr env in
           let channels = make_chans (List.map fst progs) in
           Eio.Fiber.all
             (List.map
                (fun (_, prog) ->
                   fun () ->
                     Eio.Domain_manager.run dm (fun () -> prog channels))
                progs))
  end 
module Loc_a =
  struct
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
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[A] idle" "\027[0m" in
      let start = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "A sending to G..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"a" ~dest:"g" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "A send to G sucessful!"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let waiting =
        Printf.printf "%s%s%s\n%!" "\027[33m" "A waiting on H..." "\027[0m" in
      let inbox = (Pir_runtime.recv pir_chans ~me:"a" ~src:"h" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "A received from H" "\027[0m" in
      let nap = Unix.sleep 1 in
      let endb =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"b"
          "[A] Complete! Message passed through all nodes!" in
      let endc =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"c"
          "[A] Complete! Message passed through all nodes!" in
      let endd =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"d"
          "[A] Complete! Message passed through all nodes!" in
      let ende =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"e"
          "[A] Complete! Message passed through all nodes!" in
      let endf =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"f"
          "[A] Complete! Message passed through all nodes!" in
      let endg =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"g"
          "[A] Complete! Message passed through all nodes!" in
      let endh =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"h"
          "[A] Complete! Message passed through all nodes!" in
      let endi =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"i"
          "[A] Complete! Message passed through all nodes!" in
      let endj =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"j"
          "[A] Complete! Message passed through all nodes!" in
      let endk =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"k"
          "[A] Complete! Message passed through all nodes!" in
      let endl =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"l"
          "[A] Complete! Message passed through all nodes!" in
      let endm =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"m"
          "[A] Complete! Message passed through all nodes!" in
      let endn =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"n"
          "[A] Complete! Message passed through all nodes!" in
      let endo =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"o"
          "[A] Complete! Message passed through all nodes!" in
      let endp =
        Pir_runtime.send pir_chans ~me:"a" ~dest:"p"
          "[A] Complete! Message passed through all nodes!" in
      ()
  end
module Loc_b =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_j 
      | Pir_b 
      | Pir_o 
    let pir_me = Pir_b
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[B] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "B waiting on J..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"b" ~src:"j" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "B received from J" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "B sending to O..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"b" ~dest:"o" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "B send to O sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"b" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[B] Complete!" "\027[0m" in
      ()
  end
module Loc_c =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_k 
      | Pir_c 
      | Pir_p 
    let pir_me = Pir_c
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[C] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "C waiting on K..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"c" ~src:"k" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "C received from K" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "C sending to P..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"c" ~dest:"p" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "C send to P sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"c" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[C] Complete!" "\027[0m" in
      ()
  end
module Loc_d =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_m 
      | Pir_d 
      | Pir_j 
    let pir_me = Pir_d
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[D] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "D waiting on M..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"d" ~src:"m" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "D received from M" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "D sending to J..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"d" ~dest:"j" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "D send to J sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"d" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[D] Complete!" "\027[0m" in
      ()
  end
module Loc_e =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_n 
      | Pir_e 
      | Pir_l 
    let pir_me = Pir_e
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[E] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "E waiting on N..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"e" ~src:"n" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "E received from N" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "E sending to L..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"e" ~dest:"l" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "E send to L sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"e" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[E] Complete!" "\027[0m" in
      ()
  end
module Loc_f =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_o 
      | Pir_f 
      | Pir_k 
    let pir_me = Pir_f
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[F] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "F waiting on O..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"f" ~src:"o" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "f received from o" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "F sending to K..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"f" ~dest:"k" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "F send to K sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"f" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[F] Complete!" "\027[0m" in
      ()
  end
module Loc_g =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_g 
      | Pir_m 
    let pir_me = Pir_g
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[G]" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "G waiting on A..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"g" ~src:"a" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "G received from A" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "G sending to M..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"g" ~dest:"m" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "G send to M sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"g" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[G] Complete!" "\027[0m" in
      ()
  end
module Loc_h =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_l 
      | Pir_h 
    let pir_me = Pir_h
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[H] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "H waiting on L..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"h" ~src:"l" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "H received from L" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "H sending to A..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"h" ~dest:"a" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "H send to A sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"h" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[H] Complete!" "\027[0m" in
      ()
  end
module Loc_i =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_p 
      | Pir_i 
      | Pir_n 
    let pir_me = Pir_i
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[I] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "I waiting on P..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"i" ~src:"p" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "I received from P" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "I sending to N..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"i" ~dest:"n" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "I send to N sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"i" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[I] Complete!" "\027[0m" in
      ()
  end
module Loc_j =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_d 
      | Pir_j 
      | Pir_b 
    let pir_me = Pir_j
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[J] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "J waiting on D..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"j" ~src:"d" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "J received from D" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "J sending to B..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"j" ~dest:"b" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "J send to B sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"j" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[J] Complete!" "\027[0m" in
      ()
  end
module Loc_k =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_f 
      | Pir_k 
      | Pir_c 
    let pir_me = Pir_k
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[K] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "K waiting on F..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"k" ~src:"f" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "K received from F" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "K sending to C..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"k" ~dest:"c" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "K send to C sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"k" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[K] Complete!" "\027[0m" in
      ()
  end
module Loc_l =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_e 
      | Pir_l 
      | Pir_h 
    let pir_me = Pir_l
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[L] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "L waiting on E..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"l" ~src:"e" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "L received from E" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "L sending to H..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"l" ~dest:"h" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "L send to H sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"l" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[L] Complete!" "\027[0m" in
      ()
  end
module Loc_m =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_g 
      | Pir_m 
      | Pir_d 
    let pir_me = Pir_m
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[M] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "M waiting on G..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"m" ~src:"g" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "M received from G" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "M sending to D..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"m" ~dest:"d" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "M send to D sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"m" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[M] Complete!" "\027[0m" in
      ()
  end
module Loc_n =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_i 
      | Pir_n 
      | Pir_e 
    let pir_me = Pir_n
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[N] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "N waiting on I..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"n" ~src:"i" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "N received from I" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "N sending to E..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"n" ~dest:"e" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "N send to E sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"n" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[N] Complete!" "\027[0m" in
      ()
  end
module Loc_o =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_b 
      | Pir_o 
      | Pir_f 
    let pir_me = Pir_o
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[O] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "O waiting on B..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"o" ~src:"b" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "O received from B" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "O sending to F..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"o" ~dest:"f" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "O send to F sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"o" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[O] Complete!" "\027[0m" in
      ()
  end
module Loc_p =
  struct
    type pir_emulated_location =
      | Pir_a 
      | Pir_c 
      | Pir_p 
      | Pir_i 
    let pir_me = Pir_p
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[P] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "P waiting on C..." "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox = (Pir_runtime.recv pir_chans ~me:"p" ~src:"c" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "P received from C" "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "P sending to I..." "\027[0m" in
      let sent = Pir_runtime.send pir_chans ~me:"p" ~dest:"i" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "P send to I sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"p" ~src:"a" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[P] Complete!" "\027[0m" in
      ()
  end
let () =
  Pir_runtime.run
    [("a", Loc_a.run);
    ("b", Loc_b.run);
    ("c", Loc_c.run);
    ("d", Loc_d.run);
    ("e", Loc_e.run);
    ("f", Loc_f.run);
    ("g", Loc_g.run);
    ("h", Loc_h.run);
    ("i", Loc_i.run);
    ("j", Loc_j.run);
    ("k", Loc_k.run);
    ("l", Loc_l.run);
    ("m", Loc_m.run);
    ("n", Loc_n.run);
    ("o", Loc_o.run);
    ("p", Loc_p.run)]