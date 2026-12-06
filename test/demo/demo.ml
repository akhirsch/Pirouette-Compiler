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
module Loc_Alan =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Bakr 
      | Pir_Carrillo 
      | Pir_Dickson 
      | Pir_Eric 
      | Pir_Filip 
      | Pir_Gaygen 
      | Pir_Hirsch 
      | Pir_Imran 
      | Pir_Jackie 
      | Pir_Kyle 
      | Pir_Luke 
      | Pir_Mikida 
      | Pir_Nasrin 
      | Pir_Owen 
      | Pir_Pierre 
    let pir_me = Pir_Alan
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Alan] idle" "\027[0m" in
      let start = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Alan sending to Gaygen..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Gaygen" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Alan send to Gaygen sucessful!" "\027[0m" in
      let nap = Unix.sleep 1 in
      let waiting =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Alan waiting on Hirsch..."
          "\027[0m" in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Alan" ~src:"Hirsch" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Alan received from Hirsch"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let endb =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Bakr"
          "[Alan] Complete! Message passed through all nodes!" in
      let endc =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Carrillo"
          "[Alan] Complete! Message passed through all nodes!" in
      let endd =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Dickson"
          "[Alan] Complete! Message passed through all nodes!" in
      let ende =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Eric"
          "[Alan] Complete! Message passed through all nodes!" in
      let endf =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Filip"
          "[Alan] Complete! Message passed through all nodes!" in
      let endg =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Gaygen"
          "[Alan] Complete! Message passed through all nodes!" in
      let endh =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Hirsch"
          "[Alan] Complete! Message passed through all nodes!" in
      let endi =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Imran"
          "[Alan] Complete! Message passed through all nodes!" in
      let endj =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Jackie"
          "[Alan] Complete! Message passed through all nodes!" in
      let endk =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Kyle"
          "[Alan] Complete! Message passed through all nodes!" in
      let endl =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Luke"
          "[Alan] Complete! Message passed through all nodes!" in
      let endm =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Mikida"
          "[Alan] Complete! Message passed through all nodes!" in
      let endn =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Nasrin"
          "[Alan] Complete! Message passed through all nodes!" in
      let endo =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Owen"
          "[Alan] Complete! Message passed through all nodes!" in
      let endp =
        Pir_runtime.send pir_chans ~me:"Alan" ~dest:"Pierre"
          "[Alan] Complete! Message passed through all nodes!" in
      ()
  end
module Loc_Bakr =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Jackie 
      | Pir_Bakr 
      | Pir_Owen 
    let pir_me = Pir_Bakr
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Bakr] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Bakr waiting on Jackie..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Bakr" ~src:"Jackie" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Bakr received from Jackie"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Bakr sending to Owen..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Bakr" ~dest:"Owen" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Bakr send to Owen sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Bakr" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Bakr] Complete!" "\027[0m" in
      ()
  end
module Loc_Carrillo =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Kyle 
      | Pir_Carrillo 
      | Pir_Pierre 
    let pir_me = Pir_Carrillo
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Carrillo] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Carrillo waiting on Kyle..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Carrillo" ~src:"Kyle" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Carrillo received from Kyle"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Carrillo sending to Pierre..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Carrillo" ~dest:"Pierre"
          "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Carrillo send to Pierre sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Carrillo" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Carrillo] Complete!"
          "\027[0m" in
      ()
  end
module Loc_Dickson =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Mikida 
      | Pir_Dickson 
      | Pir_Jackie 
    let pir_me = Pir_Dickson
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Dickson] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Dickson waiting on Mikida..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Dickson" ~src:"Mikida" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Dickson received from Mikida"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Dickson sending to Jackie..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Dickson" ~dest:"Jackie"
          "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Dickson send to Jackie sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Dickson" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Dickson] Complete!" "\027[0m" in
      ()
  end
module Loc_Eric =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Nasrin 
      | Pir_Eric 
      | Pir_Luke 
    let pir_me = Pir_Eric
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Eric] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Eric waiting on Nasrin..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Eric" ~src:"Nasrin" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Eric received from Nasrin"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Eric sending to Luke..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Eric" ~dest:"Luke" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Eric send to Luke sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Eric" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Eric] Complete!" "\027[0m" in
      ()
  end
module Loc_Filip =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Owen 
      | Pir_Filip 
      | Pir_Kyle 
    let pir_me = Pir_Filip
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Filip] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Filip waiting on Owen..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Filip" ~src:"Owen" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Filip received from Owen"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Filip sending to Kyle..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Filip" ~dest:"Kyle" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Filip send to Kyle sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Filip" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Filip] Complete!" "\027[0m" in
      ()
  end
module Loc_Gaygen =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Gaygen 
      | Pir_Mikida 
    let pir_me = Pir_Gaygen
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle = Printf.printf "%s%s%s\n%!" "\027[90m" "[Gaygen]" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Gaygen waiting on Alan..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Gaygen" ~src:"Alan" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Gaygen received from Alan"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Gaygen sending to Mikida..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Gaygen" ~dest:"Mikida" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Gaygen send to Mikida sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Gaygen" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Gaygen] Complete!" "\027[0m" in
      ()
  end
module Loc_Hirsch =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Luke 
      | Pir_Hirsch 
    let pir_me = Pir_Hirsch
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Hirsch] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Hirsch waiting on Luke..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Hirsch" ~src:"Luke" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Hirsch received from Luke"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Hirsch sending to Alan..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Hirsch" ~dest:"Alan" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Hirsch send to Alan sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Hirsch" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Hirsch] Complete!" "\027[0m" in
      ()
  end
module Loc_Imran =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Pierre 
      | Pir_Imran 
      | Pir_Nasrin 
    let pir_me = Pir_Imran
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Imran] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Imran waiting on Pierre..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Imran" ~src:"Pierre" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Imran received from Pierre"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Imran sending to Nasrin..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Imran" ~dest:"Nasrin" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Imran send to Nasrin sucessful!" "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Imran" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Imran] Complete!" "\027[0m" in
      ()
  end
module Loc_Jackie =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Dickson 
      | Pir_Jackie 
      | Pir_Bakr 
    let pir_me = Pir_Jackie
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Jackie] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Jackie waiting on Dickson..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Jackie" ~src:"Dickson" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Jackie received from Dickson"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Jackie sending to Bakr..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Jackie" ~dest:"Bakr" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Jackie send to Bakr sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Jackie" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Jackie] Complete!" "\027[0m" in
      ()
  end
module Loc_Kyle =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Filip 
      | Pir_Kyle 
      | Pir_Carrillo 
    let pir_me = Pir_Kyle
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Kyle] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Kyle waiting on Filip..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Kyle" ~src:"Filip" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Kyle received from Filip"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Kyle sending to Carrillo..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Kyle" ~dest:"Carrillo" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Kyle send to Carrillo sucessful!" "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Kyle" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Kyle] Complete!" "\027[0m" in
      ()
  end
module Loc_Luke =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Eric 
      | Pir_Luke 
      | Pir_Hirsch 
    let pir_me = Pir_Luke
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Luke] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Luke waiting on Eric..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Luke" ~src:"Eric" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Luke received from Eric"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Luke sending to Hirsch..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Luke" ~dest:"Hirsch" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Luke send to Hirsch sucessful!" "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Luke" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Luke] Complete!" "\027[0m" in
      ()
  end
module Loc_Mikida =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Gaygen 
      | Pir_Mikida 
      | Pir_Dickson 
    let pir_me = Pir_Mikida
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Mikida] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Mikida waiting on Gaygen..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Mikida" ~src:"Gaygen" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Mikida received from Gaygen"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Mikida sending to Dickson..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Mikida" ~dest:"Dickson"
          "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Mikida send to Dickson sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Mikida" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Mikida] Complete!" "\027[0m" in
      ()
  end
module Loc_Nasrin =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Imran 
      | Pir_Nasrin 
      | Pir_Eric 
    let pir_me = Pir_Nasrin
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Nasrin] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Nasrin waiting on Imran..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Nasrin" ~src:"Imran" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Nasrin received from Imran"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Imran sending to Eric..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Nasrin" ~dest:"Eric" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Nasrin send to Eric sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Nasrin" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Nasrin] Complete!" "\027[0m" in
      ()
  end
module Loc_Owen =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Bakr 
      | Pir_Owen 
      | Pir_Filip 
    let pir_me = Pir_Owen
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Owen] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Owen waiting on Bakr..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Owen" ~src:"Bakr" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Owen received from Bakr"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Owen sending to Filip..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Owen" ~dest:"Filip" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Owen send to Filip sucessful!"
          "\027[0m" in
      let fin = (Pir_runtime.recv pir_chans ~me:"Owen" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Owen] Complete!" "\027[0m" in
      ()
  end
module Loc_Pierre =
  struct
    type pir_emulated_location =
      | Pir_Alan 
      | Pir_Carrillo 
      | Pir_Pierre 
      | Pir_Imran 
    let pir_me = Pir_Pierre
    let pir_am_i l = l = pir_me
    let run pir_chans =
      let idle =
        Printf.printf "%s%s%s\n%!" "\027[90m" "[Pierre] idle" "\027[0m" in
      let wait =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Pierre waiting on Carrillo..."
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let inbox =
        (Pir_runtime.recv pir_chans ~me:"Pierre" ~src:"Carrillo" : string) in
      let nap = Unix.sleep 1 in
      let received =
        Printf.printf "%s%s%s\n%!" "\027[33m" "Pierre received from Carrillo"
          "\027[0m" in
      let nap = Unix.sleep 1 in
      let sending =
        Printf.printf "%s%s%s\n%!" "\027[96m" "Pierre sending to Imran..."
          "\027[0m" in
      let sent =
        Pir_runtime.send pir_chans ~me:"Pierre" ~dest:"Imran" "Hello there!" in
      let nap = Unix.sleep 1 in
      let succ =
        Printf.printf "%s%s%s\n%!" "\027[96m"
          "Pierre send to Imran sucessful!" "\027[0m" in
      let fin =
        (Pir_runtime.recv pir_chans ~me:"Pierre" ~src:"Alan" : string) in
      let fin2 =
        Printf.printf "%s%s%s\n%!" "\027[32m" "[Pierre] Complete!" "\027[0m" in
      ()
  end
let () =
  Pir_runtime.run
    [("Alan", Loc_Alan.run);
    ("Bakr", Loc_Bakr.run);
    ("Carrillo", Loc_Carrillo.run);
    ("Dickson", Loc_Dickson.run);
    ("Eric", Loc_Eric.run);
    ("Filip", Loc_Filip.run);
    ("Gaygen", Loc_Gaygen.run);
    ("Hirsch", Loc_Hirsch.run);
    ("Imran", Loc_Imran.run);
    ("Jackie", Loc_Jackie.run);
    ("Kyle", Loc_Kyle.run);
    ("Luke", Loc_Luke.run);
    ("Mikida", Loc_Mikida.run);
    ("Nasrin", Loc_Nasrin.run);
    ("Owen", Loc_Owen.run);
    ("Pierre", Loc_Pierre.run)]