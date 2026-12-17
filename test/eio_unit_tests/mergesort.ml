open Ppxlib

(* This test generates a complete OCaml program (as an AST) that performs a distributed
   mergesort across four processes: P0, P1, P2 and P3. It follows 4 main steps:

   1. P0 owns an unsorted list of 8 integers. It splits the list into four
      chunks of 2, keeps the first chunk and sends one chunk to each of
      P1, P2 and P3.
   2. Every process sorts its own chunk of the list locally with mergesort.
   3. The sorted chunks are merged back together as a tree:
        P3 -> P2        P2 merges its chunk with P3's
        P1 -> P0        P0 merges its chunk with P1's
        P2 -> P0        P0 merges both halves into the final list
   4. P0 checks that the final list is correctly sorted and prints it.

   NetIR has no built-in lists, tuples or anonymous functions, so:
   - lists are a declared variant: data intlist := | Nil | Cons (int, intlist),
   - multi-argument functions are curried with nested RecAbs nodes.

   The generated OCaml code must be compiled and executed
   separately in order to verify that it actually runs correctly.

   How to compile and execute the code:
   dune build
   dune exec ./test/eio_unit_tests/mergesort.exe
   dune exec ./test/eio_unit_tests/mergesort.exe > ./test/eio_unit_tests/generated_mergesort.ml

  NEXT BOTH of these lines as one command:
   ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
  ./test/eio_unit_tests/generated_mergesort.ml -o ./test/eio_unit_tests/generated_mergesort.exe

  Continue with:
  ./test/eio_unit_tests/generated_mergesort.exe
  Expected output: 
  Starting with unsorted list: 38 27 43 3 9 82 10 15 
  ...
  P0 sorted list: 3 9 10 15 27 38 43 82

  CLEAN UP:
  rm -f test/eio_unit_tests/generated_mergesort.{ml,cmi,cmx,o,exe}
  *)

module A = Netir.Nometa
module Gen = Netir.Eiogen.MkOcamlGen (A)
open A

(* ---------------- helpers for NetIR expressions ---------------- *)

(* these helpers build NetIR expressions to make AST "programming" easier and less bloated *)
let participants = [ "P0"; "P1"; "P2"; "P3" ]
let loc_decls = List.map emlocdecl participants

(* Function application with several arguments: app f [a; b] = (f a) b *)
let app f args = List.fold_left funapp f args
let call name args = app (var name) args

(* intlist: NetIR doesn't have built-in lists, so here each process builds them using variants:
     data intlist := | Nil : intlist | Cons : int -> intlist -> intlist
   this generates: type intlist = Pir_Nil | Pir_Cons of int * intlist *)
let intlist_ty = varty "intlist"

let intlist_decl =
  variantdecl "intlist"
    [ ("Nil", [], intlist_ty); ("Cons", [ intty; intlist_ty ], intlist_ty) ]

let nil = ConstructorLit ((), ((), "Nil"), [])
let cons h t = ConstructorLit ((), ((), "Cons"), [ h; t ])
let int_list ns = List.fold_right (fun n acc -> cons (intlit n) acc) ns nil
let nilpat = constructorpat "Nil" []
let conspat h t = constructorpat "Cons" [ h; t ]

(* if c then t else e *)
let ifte c t e = mkmatch c [ (truelitpat, t); (falselitpat, e) ]

(* ---------------- local mergesort (shared by every process) ---------------- *)

(* length xs: the number of elements in xs *)
let length_defn =
  defndecl "length" []
    (recabs "length" "xs"
       (mkmatch (var "xs")
          [
            (nilpat, intlit 0);
            ( conspat wildcardpat (varpat "t"),
              mkplus (intlit 1) (call "length" [ var "t" ]) );
          ]))

(* take n xs: the first n elements of xs *)
let take_defn =
  defndecl "take" []
    (recabs "take" "n"
       (recabs "take_xs" "xs"
          (mkmatch (var "xs")
             [
               (nilpat, nil);
               ( conspat (varpat "h") (varpat "t"),
                 ifte
                   (mkeq (var "n") (intlit 0))
                   nil
                   (cons (var "h")
                      (call "take" [ mkminus (var "n") (intlit 1); var "t" ]))
               );
             ])))

(* drop n xs: xs without its first n elements *)
let drop_defn =
  defndecl "drop" []
    (recabs "drop" "n"
       (recabs "drop_xs" "xs"
          (ifte
             (mkeq (var "n") (intlit 0))
             (var "xs")
             (mkmatch (var "xs")
                [
                  (nilpat, nil);
                  ( conspat wildcardpat (varpat "t"),
                    call "drop" [ mkminus (var "n") (intlit 1); var "t" ] );
                ]))))

(* merge xs ys: merges two sorted lists into one sorted list *)
let merge_defn =
  defndecl "merge" []
    (recabs "merge" "xs"
       (recabs "merge_ys" "ys"
          (mkmatch (var "xs")
             [
               (nilpat, var "ys");
               ( conspat (varpat "x") (varpat "xt"),
                 mkmatch (var "ys")
                   [
                     (nilpat, var "xs");
                     ( conspat (varpat "y") (varpat "yt"),
                       ifte
                         (mkleq (var "x") (var "y"))
                         (cons (var "x") (call "merge" [ var "xt"; var "ys" ]))
                         (cons (var "y") (call "merge" [ var "xs"; var "yt" ]))
                     );
                   ] );
             ])))

(* msort xs: sorts xs by splitting it in half, sorting each half and merging *)
let msort_defn =
  let half = mkdiv (call "length" [ var "xs" ]) (intlit 2) in
  defndecl "msort" []
    (recabs "msort" "xs"
       (ifte
          (mkleq (call "length" [ var "xs" ]) (intlit 1))
          (var "xs")
          (call "merge"
             [
               call "msort" [ call "take" [ half; var "xs" ] ];
               call "msort" [ call "drop" [ half; var "xs" ] ];
             ])))

(* show xs: the elements of xs as a string, each followed by a space *)
let show_defn =
  defndecl "show" []
    (recabs "show" "xs"
       (mkmatch (var "xs")
          [
            (nilpat, stringlit "");
            ( conspat (varpat "x") (varpat "t"),
              call "String.cat"
                [
                  call "String.cat"
                    [ call "string_of_int" [ var "x" ]; stringlit " " ];
                  call "show" [ var "t" ];
                ] );
          ]))

let sort_defns =
  [ intlist_decl; length_defn; take_defn; drop_defn; merge_defn; msort_defn ]

(* ---------------- participant programs ---------------- *)

(* chunk i data: the i-th chunk of 2 elements of data *)
let chunk i data =
  call "take" [ intlit 2; call "drop" [ intlit (2 * i); data ] ]

(* P0 has the most work to do out of any other process. 
  It initializes an unsorted array, distributes the chunks, 
  sorts its own, and then performs the final merges. It also
  prints out the array before and after sorting. *)
let p0_prog =
  loc_decls @ sort_defns @ [ show_defn ]
  @ [
      defndecl "data" [] (int_list [ 38; 27; 43; 3; 9; 82; 10; 15 ]);
      defndecl "_print_unsorted" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "Starting with unsorted list: ";
                 call "show" [ var "data" ];
               ];
           ]);
      (*P0 sends chunks*)
      defndecl "_send_P1" [] (send (chunk 1 (var "data")) "P1");
      defndecl "_send_P2" [] (send (chunk 2 (var "data")) "P2");
      defndecl "_send_P3" [] (send (chunk 3 (var "data")) "P3");
      (*P0 sorts its own chunk*)
      defndecl "_p0_sorting" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "\nP0 sorting chunk: ";
                 call "show" [ chunk 0 (var "data") ];
               ];
           ]);
      defndecl "sorted_mine" [] (call "msort" [ chunk 0 (var "data") ]);
      (*P0 collects and sorts each other piece*)
      defndecl "sorted_p1" [] (recv intlist_ty "P1");
      defndecl "left_half" []
        (call "merge" [ var "sorted_mine"; var "sorted_p1" ]);
      defndecl "_p0_sorting_left" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "\nP0 merging and sorting: ";
                 call "show" [ var "left_half" ];
               ];
           ]);
      defndecl "right_half" [] (recv intlist_ty "P2");
      defndecl "_p0_sorting_right" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "\nP0 recieved chunk from P2: ";
                 call "show" [ var "left_half" ];
               ];
           ]);
      defndecl "sorted" [] (call "merge" [ var "left_half"; var "right_half" ]);
      defndecl "_check_sorted" []
        (ifte
           (mkeq (var "sorted") (int_list [ 3; 9; 10; 15; 27; 38; 43; 82 ]))
           unitlit
           (funapp (var "failwith")
              (stringlit "P0 produced an incorrectly sorted list")));
      defndecl "_print_sorted" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "P0 merged and sorted entire list: ";
                 call "show" [ var "sorted" ];
               ];
           ]);
    ]

(* P1: sorts its chunk and returns it to P0 *)
let p1_prog =
  loc_decls @ sort_defns @ [ show_defn ]
  @ [
      defndecl "chunk" [] (recv intlist_ty "P0");
      defndecl "_p1_sorting" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "P1 sorting chunk and sending to P0: ";
                 call "show" [ var "chunk" ];
               ];
           ]);
      defndecl "_send_P0" [] (send (call "msort" [ var "chunk" ]) "P0");
    ]

(* P2: sorts its chunk, merges it with P3's sorted chunk, and returns it to P0 *)
let p2_prog =
  loc_decls @ sort_defns @ [ show_defn ]
  @ [
      defndecl "chunk" [] (recv intlist_ty "P0");
      defndecl "_p2_sorting" []
        (call "print_endline"
           [
             call "String.cat"
               [ stringlit "P2 sorting chunk: "; call "show" [ var "chunk" ] ];
           ]);
      defndecl "sorted_mine" [] (call "msort" [ var "chunk" ]);
      defndecl "sorted_p3" [] (recv intlist_ty "P3");
      defndecl "sorted_chunk" []
        (call "merge" [ var "sorted_mine"; var "sorted_p3" ]);
      defndecl "_p2_sorting" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "\nP2 sending sorted half to P0: ";
                 call "show" [ var "sorted_chunk" ];
               ];
           ]);
      defndecl "_send_P0" [] (send (var "sorted_chunk") "P0");
    ]

(* P3: sorts its chunk and sends it to P2 *)
let p3_prog =
  loc_decls @ sort_defns @ [ show_defn ]
  @ [
      defndecl "chunk" [] (recv intlist_ty "P0");
      defndecl "_p3_sorting" []
        (call "print_endline"
           [
             call "String.cat"
               [
                 stringlit "P3 sorting chunk and sending to P2: ";
                 call "show" [ var "chunk" ];
               ];
           ]);
      defndecl "_send_P2" [] (send (call "msort" [ var "chunk" ]) "P2");
    ]

let generated =
  Eio_domains_backend.runtime
  @ Gen.participant_gen "P0" p0_prog
  @ Gen.participant_gen "P1" p1_prog
  @ Gen.participant_gen "P2" p2_prog
  @ Gen.participant_gen "P3" p3_prog
  @ Eio_domains_backend.entry_point participants

let () =
  Pprintast.structure Format.std_formatter generated;
  Format.pp_print_flush Format.std_formatter ()
