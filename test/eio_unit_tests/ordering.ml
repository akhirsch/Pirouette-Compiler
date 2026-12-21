(* Channel ordering test.

   Values and labels from one location to another share a single
   Eio.Stream, so the backend needs to deliver them in exactly the order they
   were sent. messages from different senders shouldn't ever appear in the same stream.

   A sends to B, in order:
     100, label "middle", "after label", 1 2 3 4 5 (sent by a recursive
     function), label "end", true

   C sends "from C" to B.

   B receives C's message FIRST, even though A has probably already sent
   everything. If channels were shared between senders, B would get A's 100
   here instead. B then receives A's messages in order and checks each one.

   For the failure cases (receiving a value when a label was sent, and so
   on) see mismatch.ml.

   How to compile and execute the code:
   dune build
   dune exec ./test/eio_unit_tests/ordering.exe > ./test/eio_unit_tests/generated_ordering.ml

  NEXT BOTH of these lines as one command:
   ocamlfind ocamlopt -thread -package eio,eio_main -linkpkg \
  ./test/eio_unit_tests/generated_ordering.ml -o ./test/eio_unit_tests/generated_ordering.exe

  Continue with:
  ./test/eio_unit_tests/generated_ordering.exe
  Expected output:
    PASS ordering: per-sender channels (C before A)
    PASS ordering: first value
    PASS ordering: label between values
    PASS ordering: value after label
    PASS ordering: recursive burst 1..5 in order
    PASS ordering: final label
    PASS ordering: value after final label

  CLEAN UP:
  rm -f test/eio_unit_tests/generated_ordering.{ml,cmi,cmx,o,exe}
  *)

open Eio_test_helpers
open A

let participants = [ "A"; "B"; "C" ]
let loc_decls = List.map emlocdecl participants
let burst_last = 5

(* send_range i: sends i, i+1, ..., burst_last to B *)
let send_range_defn =
  defndecl "send_range" []
    (recabs "send_range" "i"
       (ifte
          (mkgt (var "i") (intlit burst_last))
          unitlit
          (seq
             (send (var "i") "B")
             (call "send_range" [ mkplus (var "i") (intlit 1) ]))))

(* recv_range i: receives burst_last - i + 1 ints from A and returns true
   only if they arrive as i, i+1, ..., burst_last *)
let recv_range_defn =
  defndecl "recv_range" []
    (recabs "recv_range" "i"
       (ifte
          (mkgt (var "i") (intlit burst_last))
          truelit
          (let_ "got" (recv intty "A")
             (mkand
                (mkeq (var "got") (var "i"))
                (call "recv_range" [ mkplus (var "i") (intlit 1) ])))))

let a_prog =
  loc_decls
  @ [
      send_range_defn;
      defndecl "_m1" [] (send (intlit 100) "B");
      defndecl "_m2" [] (choosefor "B" (mklab "middle"));
      defndecl "_m3" [] (send (stringlit "after label") "B");
      defndecl "_m4" [] (call "send_range" [ intlit 1 ]);
      defndecl "_m5" [] (choosefor "B" (mklab "end"));
      defndecl "_m6" [] (send truelit "B");
    ]

let c_prog = loc_decls @ [ defndecl "_m1" [] (send (stringlit "from C") "B") ]

let b_prog =
  loc_decls
  @ [
      recv_range_defn;
      defndecl "from_c" [] (recv stringty "C");
      defndecl "_check_c" []
        (check "ordering: per-sender channels (C before A)"
           (mkeq (var "from_c") (stringlit "from C")));
      defndecl "m1" [] (recv intty "A");
      defndecl "_check_m1" []
        (check "ordering: first value" (mkeq (var "m1") (intlit 100)));
      defndecl "_m2" []
        (allowchoice "A"
           [
             ( mklab "middle",
               print (stringlit "PASS ordering: label between values") );
           ]);
      defndecl "m3" [] (recv stringty "A");
      defndecl "_check_m3" []
        (check "ordering: value after label"
           (mkeq (var "m3") (stringlit "after label")));
      defndecl "_check_m4" []
        (check "ordering: recursive burst 1..5 in order"
           (call "recv_range" [ intlit 1 ]));
      defndecl "_m5" []
        (allowchoice "A"
           [ (mklab "end", print (stringlit "PASS ordering: final label")) ]);
      defndecl "m6" [] (recv boolty "A");
      defndecl "_check_m6" []
        (check "ordering: value after final label" (var "m6"));
    ]

let () = emit [ ("A", a_prog); ("B", b_prog); ("C", c_prog) ]
