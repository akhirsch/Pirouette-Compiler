(* Choice / label propagation test (ChooseFor, AllowChoice, send_label,
   recv_label).

   A three-party bookseller choreography, run for three rounds:

   1. Buyer sends a book title to Seller.
   2. Seller replies with the price.
   3. Buyer chooses for Seller:
        "buy"    if the price is within budget, then sends its address
        "cancel" otherwise
   4. Seller propagates the decision to Shipper (a nested choice):
        "buy"    -> Seller chooses "ship" for Shipper and forwards the address
        "cancel" -> Seller chooses "skip" for Shipper
   5. On "ship", Shipper sends a confirmation straight to Buyer.

   Round 1 buys, round 2 cancels, and round 3 buys again, so both branches of
   every AllowChoice run, and we check that the participants carry on correctly
   after a cancelled round.

   How to compile and execute the code:
   dune build
   dune exec ./test/eio_unit_tests/choice.exe > ./test/eio_unit_tests/generated_choice.ml

  NEXT BOTH of these lines as one command:
   ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
  ./test/eio_unit_tests/generated_choice.ml -o ./test/eio_unit_tests/generated_choice.exe

  Continue with:
  ./test/eio_unit_tests/generated_choice.exe
  Expected output:
    PASS choice round 1: shipped to 1 Main St
    PASS choice round 2: cancelled
    PASS choice round 3: shipped to 1 Main St

  CLEAN UP:
  rm -f test/eio_unit_tests/generated_choice.{ml,cmi,cmx,o,exe}
  *)

open Eio_test_helpers
open A

let participants = [ "Buyer"; "Seller"; "Shipper" ]
let loc_decls = List.map emlocdecl participants
let budget = 100

(* (title, outcome Buyer should observe) for each round *)
let rounds =
  [
    ("TAPL", "shipped to 1 Main St");
    ("Expensive Book", "cancelled");
    ("TAPL", "shipped to 1 Main St");
  ]

(* Names are prefixed with the round number so every round has its own
   bindings; names starting with "_" are evaluated only for their effect. *)
let name r s = Printf.sprintf "r%d_%s" r s
let action r s = Printf.sprintf "_r%d_%s" r s

let buyer_round r (title, expected) =
  [
    defndecl (action r "title") [] (send (stringlit title) "Seller");
    defndecl (name r "price") [] (recv intty "Seller");
    defndecl (name r "result") []
      (ifte
         (mkleq (var (name r "price")) (intlit budget))
         (seq
            (choosefor "Seller" (mklab "buy"))
            (seq
               (send (stringlit "1 Main St") "Seller")
               (recv stringty "Shipper")))
         (seq (choosefor "Seller" (mklab "cancel")) (stringlit "cancelled")));
    defndecl (action r "check") []
      (check
         (Printf.sprintf "choice round %d: %s" r expected)
         (mkeq (var (name r "result")) (stringlit expected)));
  ]

(* price_of t: Seller's price list *)
let price_of_defn =
  defndecl "price_of" []
    (recabs "price_of" "t"
       (ifte (mkeq (var "t") (stringlit "TAPL")) (intlit 80) (intlit 500)))

let seller_round r _ =
  [
    defndecl (name r "title") [] (recv stringty "Buyer");
    defndecl (action r "price") []
      (send (call "price_of" [ var (name r "title") ]) "Buyer");
    defndecl (action r "decision") []
      (allowchoice "Buyer"
         [
           ( mklab "buy",
             let_ "addr" (recv stringty "Buyer")
               (seq
                  (choosefor "Shipper" (mklab "ship"))
                  (send (var "addr") "Shipper")) );
           (mklab "cancel", choosefor "Shipper" (mklab "skip"));
         ]);
  ]

let shipper_round r _ =
  [
    defndecl (action r "decision") []
      (allowchoice "Seller"
         [
           ( mklab "ship",
             let_ "addr" (recv stringty "Seller")
               (send (concat (stringlit "shipped to ") (var "addr")) "Buyer") );
           (mklab "skip", unitlit);
         ]);
  ]

let all_rounds f = List.concat (List.mapi (fun i rd -> f (i + 1) rd) rounds)

let () =
  emit
    [
      ("Buyer", loc_decls @ all_rounds buyer_round);
      ("Seller", loc_decls @ [ price_of_defn ] @ all_rounds seller_round);
      ("Shipper", loc_decls @ all_rounds shipper_round);
    ]
