Choose prints to stdin:

  $ dune exec pirc -- "Alice" -f cram_programs/choose.netir -m -o ./choose
  $ cat ./choose
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a = Printf.printf "%s\n%!" "Alice: would have chosen L for Alice"

Multi_loc prints to stdin:

  $ dune exec pirc -- "Alice" -f cram_programs/multi_loc.netir -m -o ./multi_loc
  $ cat ./multi_loc
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
  let a = Printf.printf "%s\n%!" "Alice: would have sent 1 to Alice"
  let b = Printf.printf "%s\n%!" "Alice: would have sent 2 to Bob"

Recv prints to stdin:

  $ dune exec pirc -- "Alice" -f cram_programs/recv.netir -m -o ./recv
  $ cat ./recv
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a =
    Printf.printf "%s\n%!" "Alice: would have received int from Alice";
    Random.int 999

Send prints to stdin:

  $ dune exec pirc -- "Alice" -f cram_programs/send.netir -m -o ./send
  $ cat ./send
  let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
  let a = Printf.printf "%s\n%!" "Alice: would have sent 3 to Alice"

Mergesort prints to stdin:

  $ dune exec pirc -- "Alice" "Bob" "Carol" "Dave" -f cram_programs/mergesort.netir -m -o ./sort
  $ cat ./sort
  let pir_me = Pir_Dave
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
    | Pir_Dave 
  type intlist =
    | Pir_Nil 
    | Pir_Cons of int * 'intlist 
  let length =
    let rec length xs =
      match xs with | Pir_Nil -> 0 | Pir_Cons (_, t) -> 1 + (length t) in
    length
  let take =
    let rec take n =
      let rec take_xs xs =
        match xs with
        | Pir_Nil -> Nil
        | Pir_Cons (h, t) ->
            (match n = 0 with
             | true -> Nil
             | false -> Cons (h, ((take (n - 1)) t : 'intlist))) in
      take_xs in
    take
  let drop =
    let rec drop n =
      let rec drop_xs xs =
        match n = 0 with
        | true -> xs
        | false ->
            (match xs with
             | Pir_Nil -> Nil
             | Pir_Cons (_, t) -> (drop (n - 1)) t) in
      drop_xs in
    drop
  let merge =
    let rec merge xs =
      let rec merge_ys ys =
        match xs with
        | Pir_Nil -> ys
        | Pir_Cons (x, xt) ->
            (match ys with
             | Pir_Nil -> xs
             | Pir_Cons (y, yt) ->
                 (match x <= y with
                  | true -> Cons (x, ((merge xt) ys : 'intlist))
                  | false -> Cons (y, ((merge xs) yt : 'intlist)))) in
      merge_ys in
    merge
  let msort =
    let rec msort xs =
      match (length xs) <= 1 with
      | true -> xs
      | false ->
          (merge (msort ((take ((length xs) / 2)) xs)))
            (msort ((drop ((length xs) / 2)) xs)) in
    msort
  let is_sorted =
    let rec is_sorted xs =
      match xs with
      | Pir_Nil -> true
      | Pir_Cons (x, t) ->
          (match t with
           | Pir_Nil -> true
           | Pir_Cons (y, _) -> (x <= y) && (is_sorted t)) in
    is_sorted
  let tail7 = Cons (15, Nil)
  let tail6 = Cons (10, tail7)
  let tail5 = Cons (82, tail6)
  let tail4 = Cons (9, tail5)
  let tail3 = Cons (3, tail4)
  let tail2 = Cons (43, tail3)
  let tail1 = Cons (27, tail2)
  let numbers =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> Cons (38, tail1)
    | false -> Nil
  let chunk i = (take 2) ((drop (2 * i)) numbers)
  let alice_send_bob =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Dave: would have sent chunk 1 to Bob"
    | false -> ()
  let alice_send_carol =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Dave: would have sent chunk 2 to Carol"
    | false -> ()
  let alice_send_dave =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Dave: would have sent chunk 3 to Dave"
    | false -> ()
  let bob_chunk =
    match match Pir_Bob with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let bob_send_alice =
    match match Pir_Bob with | Pir_Dave -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!" "Dave: would have sent msort bob_chunk to Alice"
    | false -> ()
  let carol_chunk =
    match match Pir_Carol with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_chunk =
    match match Pir_Dave with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_send_carol =
    match match Pir_Dave with | Pir_Dave -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Dave: would have sent msort dave_chunk to Carol"
    | false -> ()
  let carol_from_dave =
    match match Pir_Carol with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Dave";
         Random.int 999)
    | false -> Nil
  let carol_send_alice =
    match match Pir_Carol with | Pir_Dave -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Dave: would have sent (merge (msort carol_chunk)) carol_from_dave to Alice"
    | false -> ()
  let alice_from_bob =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Bob";
         Random.int 999)
    | false -> Nil
  let alice_left =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> (merge (msort (chunk 0))) alice_from_bob
    | false -> Nil
  let alice_from_carol =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Dave: would have received 'intlist from Carol";
         Random.int 999)
    | false -> Nil
  let alice_sorted =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true -> (merge alice_left) alice_from_carol
    | false -> Nil
  let alice_check =
    match match Pir_Alice with | Pir_Dave -> true | _ -> false with
    | true ->
        (match (is_sorted alice_sorted) && ((length alice_sorted) = 8) with
         | true ->
             print_endline
               "Alice: distributed mergesort produced a sorted list"
         | false ->
             failwith "Alice: distributed mergesort produced an unsorted list")
    | false -> ()let pir_me = Pir_Carol
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
    | Pir_Dave 
  type intlist =
    | Pir_Nil 
    | Pir_Cons of int * 'intlist 
  let length =
    let rec length xs =
      match xs with | Pir_Nil -> 0 | Pir_Cons (_, t) -> 1 + (length t) in
    length
  let take =
    let rec take n =
      let rec take_xs xs =
        match xs with
        | Pir_Nil -> Nil
        | Pir_Cons (h, t) ->
            (match n = 0 with
             | true -> Nil
             | false -> Cons (h, ((take (n - 1)) t : 'intlist))) in
      take_xs in
    take
  let drop =
    let rec drop n =
      let rec drop_xs xs =
        match n = 0 with
        | true -> xs
        | false ->
            (match xs with
             | Pir_Nil -> Nil
             | Pir_Cons (_, t) -> (drop (n - 1)) t) in
      drop_xs in
    drop
  let merge =
    let rec merge xs =
      let rec merge_ys ys =
        match xs with
        | Pir_Nil -> ys
        | Pir_Cons (x, xt) ->
            (match ys with
             | Pir_Nil -> xs
             | Pir_Cons (y, yt) ->
                 (match x <= y with
                  | true -> Cons (x, ((merge xt) ys : 'intlist))
                  | false -> Cons (y, ((merge xs) yt : 'intlist)))) in
      merge_ys in
    merge
  let msort =
    let rec msort xs =
      match (length xs) <= 1 with
      | true -> xs
      | false ->
          (merge (msort ((take ((length xs) / 2)) xs)))
            (msort ((drop ((length xs) / 2)) xs)) in
    msort
  let is_sorted =
    let rec is_sorted xs =
      match xs with
      | Pir_Nil -> true
      | Pir_Cons (x, t) ->
          (match t with
           | Pir_Nil -> true
           | Pir_Cons (y, _) -> (x <= y) && (is_sorted t)) in
    is_sorted
  let tail7 = Cons (15, Nil)
  let tail6 = Cons (10, tail7)
  let tail5 = Cons (82, tail6)
  let tail4 = Cons (9, tail5)
  let tail3 = Cons (3, tail4)
  let tail2 = Cons (43, tail3)
  let tail1 = Cons (27, tail2)
  let numbers =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> Cons (38, tail1)
    | false -> Nil
  let chunk i = (take 2) ((drop (2 * i)) numbers)
  let alice_send_bob =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Carol: would have sent chunk 1 to Bob"
    | false -> ()
  let alice_send_carol =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Carol: would have sent chunk 2 to Carol"
    | false -> ()
  let alice_send_dave =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Carol: would have sent chunk 3 to Dave"
    | false -> ()
  let bob_chunk =
    match match Pir_Bob with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Carol: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let bob_send_alice =
    match match Pir_Bob with | Pir_Carol -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Carol: would have sent msort bob_chunk to Alice"
    | false -> ()
  let carol_chunk =
    match match Pir_Carol with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Carol: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_chunk =
    match match Pir_Dave with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Carol: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_send_carol =
    match match Pir_Dave with | Pir_Carol -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Carol: would have sent msort dave_chunk to Carol"
    | false -> ()
  let carol_from_dave =
    match match Pir_Carol with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Carol: would have received 'intlist from Dave";
         Random.int 999)
    | false -> Nil
  let carol_send_alice =
    match match Pir_Carol with | Pir_Carol -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Carol: would have sent (merge (msort carol_chunk)) carol_from_dave to Alice"
    | false -> ()
  let alice_from_bob =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Carol: would have received 'intlist from Bob";
         Random.int 999)
    | false -> Nil
  let alice_left =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> (merge (msort (chunk 0))) alice_from_bob
    | false -> Nil
  let alice_from_carol =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Carol: would have received 'intlist from Carol";
         Random.int 999)
    | false -> Nil
  let alice_sorted =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true -> (merge alice_left) alice_from_carol
    | false -> Nil
  let alice_check =
    match match Pir_Alice with | Pir_Carol -> true | _ -> false with
    | true ->
        (match (is_sorted alice_sorted) && ((length alice_sorted) = 8) with
         | true ->
             print_endline
               "Alice: distributed mergesort produced a sorted list"
         | false ->
             failwith "Alice: distributed mergesort produced an unsorted list")
    | false -> ()let pir_me = Pir_Bob
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
    | Pir_Dave 
  type intlist =
    | Pir_Nil 
    | Pir_Cons of int * 'intlist 
  let length =
    let rec length xs =
      match xs with | Pir_Nil -> 0 | Pir_Cons (_, t) -> 1 + (length t) in
    length
  let take =
    let rec take n =
      let rec take_xs xs =
        match xs with
        | Pir_Nil -> Nil
        | Pir_Cons (h, t) ->
            (match n = 0 with
             | true -> Nil
             | false -> Cons (h, ((take (n - 1)) t : 'intlist))) in
      take_xs in
    take
  let drop =
    let rec drop n =
      let rec drop_xs xs =
        match n = 0 with
        | true -> xs
        | false ->
            (match xs with
             | Pir_Nil -> Nil
             | Pir_Cons (_, t) -> (drop (n - 1)) t) in
      drop_xs in
    drop
  let merge =
    let rec merge xs =
      let rec merge_ys ys =
        match xs with
        | Pir_Nil -> ys
        | Pir_Cons (x, xt) ->
            (match ys with
             | Pir_Nil -> xs
             | Pir_Cons (y, yt) ->
                 (match x <= y with
                  | true -> Cons (x, ((merge xt) ys : 'intlist))
                  | false -> Cons (y, ((merge xs) yt : 'intlist)))) in
      merge_ys in
    merge
  let msort =
    let rec msort xs =
      match (length xs) <= 1 with
      | true -> xs
      | false ->
          (merge (msort ((take ((length xs) / 2)) xs)))
            (msort ((drop ((length xs) / 2)) xs)) in
    msort
  let is_sorted =
    let rec is_sorted xs =
      match xs with
      | Pir_Nil -> true
      | Pir_Cons (x, t) ->
          (match t with
           | Pir_Nil -> true
           | Pir_Cons (y, _) -> (x <= y) && (is_sorted t)) in
    is_sorted
  let tail7 = Cons (15, Nil)
  let tail6 = Cons (10, tail7)
  let tail5 = Cons (82, tail6)
  let tail4 = Cons (9, tail5)
  let tail3 = Cons (3, tail4)
  let tail2 = Cons (43, tail3)
  let tail1 = Cons (27, tail2)
  let numbers =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> Cons (38, tail1)
    | false -> Nil
  let chunk i = (take 2) ((drop (2 * i)) numbers)
  let alice_send_bob =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Bob: would have sent chunk 1 to Bob"
    | false -> ()
  let alice_send_carol =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Bob: would have sent chunk 2 to Carol"
    | false -> ()
  let alice_send_dave =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Bob: would have sent chunk 3 to Dave"
    | false -> ()
  let bob_chunk =
    match match Pir_Bob with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let bob_send_alice =
    match match Pir_Bob with | Pir_Bob -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!" "Bob: would have sent msort bob_chunk to Alice"
    | false -> ()
  let carol_chunk =
    match match Pir_Carol with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_chunk =
    match match Pir_Dave with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_send_carol =
    match match Pir_Dave with | Pir_Bob -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!" "Bob: would have sent msort dave_chunk to Carol"
    | false -> ()
  let carol_from_dave =
    match match Pir_Carol with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Dave";
         Random.int 999)
    | false -> Nil
  let carol_send_alice =
    match match Pir_Carol with | Pir_Bob -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Bob: would have sent (merge (msort carol_chunk)) carol_from_dave to Alice"
    | false -> ()
  let alice_from_bob =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Bob";
         Random.int 999)
    | false -> Nil
  let alice_left =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> (merge (msort (chunk 0))) alice_from_bob
    | false -> Nil
  let alice_from_carol =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Bob: would have received 'intlist from Carol";
         Random.int 999)
    | false -> Nil
  let alice_sorted =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true -> (merge alice_left) alice_from_carol
    | false -> Nil
  let alice_check =
    match match Pir_Alice with | Pir_Bob -> true | _ -> false with
    | true ->
        (match (is_sorted alice_sorted) && ((length alice_sorted) = 8) with
         | true ->
             print_endline
               "Alice: distributed mergesort produced a sorted list"
         | false ->
             failwith "Alice: distributed mergesort produced an unsorted list")
    | false -> ()let pir_me = Pir_Alice
  type pir_emulated_location =
    | Pir_Alice 
    | Pir_Bob 
    | Pir_Carol 
    | Pir_Dave 
  type intlist =
    | Pir_Nil 
    | Pir_Cons of int * 'intlist 
  let length =
    let rec length xs =
      match xs with | Pir_Nil -> 0 | Pir_Cons (_, t) -> 1 + (length t) in
    length
  let take =
    let rec take n =
      let rec take_xs xs =
        match xs with
        | Pir_Nil -> Nil
        | Pir_Cons (h, t) ->
            (match n = 0 with
             | true -> Nil
             | false -> Cons (h, ((take (n - 1)) t : 'intlist))) in
      take_xs in
    take
  let drop =
    let rec drop n =
      let rec drop_xs xs =
        match n = 0 with
        | true -> xs
        | false ->
            (match xs with
             | Pir_Nil -> Nil
             | Pir_Cons (_, t) -> (drop (n - 1)) t) in
      drop_xs in
    drop
  let merge =
    let rec merge xs =
      let rec merge_ys ys =
        match xs with
        | Pir_Nil -> ys
        | Pir_Cons (x, xt) ->
            (match ys with
             | Pir_Nil -> xs
             | Pir_Cons (y, yt) ->
                 (match x <= y with
                  | true -> Cons (x, ((merge xt) ys : 'intlist))
                  | false -> Cons (y, ((merge xs) yt : 'intlist)))) in
      merge_ys in
    merge
  let msort =
    let rec msort xs =
      match (length xs) <= 1 with
      | true -> xs
      | false ->
          (merge (msort ((take ((length xs) / 2)) xs)))
            (msort ((drop ((length xs) / 2)) xs)) in
    msort
  let is_sorted =
    let rec is_sorted xs =
      match xs with
      | Pir_Nil -> true
      | Pir_Cons (x, t) ->
          (match t with
           | Pir_Nil -> true
           | Pir_Cons (y, _) -> (x <= y) && (is_sorted t)) in
    is_sorted
  let tail7 = Cons (15, Nil)
  let tail6 = Cons (10, tail7)
  let tail5 = Cons (82, tail6)
  let tail4 = Cons (9, tail5)
  let tail3 = Cons (3, tail4)
  let tail2 = Cons (43, tail3)
  let tail1 = Cons (27, tail2)
  let numbers =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> Cons (38, tail1)
    | false -> Nil
  let chunk i = (take 2) ((drop (2 * i)) numbers)
  let alice_send_bob =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Alice: would have sent chunk 1 to Bob"
    | false -> ()
  let alice_send_carol =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Alice: would have sent chunk 2 to Carol"
    | false -> ()
  let alice_send_dave =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> Printf.printf "%s\n%!" "Alice: would have sent chunk 3 to Dave"
    | false -> ()
  let bob_chunk =
    match match Pir_Bob with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Alice: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let bob_send_alice =
    match match Pir_Bob with | Pir_Alice -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Alice: would have sent msort bob_chunk to Alice"
    | false -> ()
  let carol_chunk =
    match match Pir_Carol with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Alice: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_chunk =
    match match Pir_Dave with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Alice: would have received 'intlist from Alice";
         Random.int 999)
    | false -> Nil
  let dave_send_carol =
    match match Pir_Dave with | Pir_Alice -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Alice: would have sent msort dave_chunk to Carol"
    | false -> ()
  let carol_from_dave =
    match match Pir_Carol with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Alice: would have received 'intlist from Dave";
         Random.int 999)
    | false -> Nil
  let carol_send_alice =
    match match Pir_Carol with | Pir_Alice -> true | _ -> false with
    | true ->
        Printf.printf "%s\n%!"
          "Alice: would have sent (merge (msort carol_chunk)) carol_from_dave to Alice"
    | false -> ()
  let alice_from_bob =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!" "Alice: would have received 'intlist from Bob";
         Random.int 999)
    | false -> Nil
  let alice_left =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> (merge (msort (chunk 0))) alice_from_bob
    | false -> Nil
  let alice_from_carol =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true ->
        (Printf.printf "%s\n%!"
           "Alice: would have received 'intlist from Carol";
         Random.int 999)
    | false -> Nil
  let alice_sorted =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true -> (merge alice_left) alice_from_carol
    | false -> Nil
  let alice_check =
    match match Pir_Alice with | Pir_Alice -> true | _ -> false with
    | true ->
        (match (is_sorted alice_sorted) && ((length alice_sorted) = 8) with
         | true ->
             print_endline
               "Alice: distributed mergesort produced a sorted list"
         | false ->
             failwith "Alice: distributed mergesort produced an unsorted list")
    | false -> ()
