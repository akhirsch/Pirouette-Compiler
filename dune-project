(lang dune 3.14)

(using menhir 3.0)

(using mdx 0.4)

(name pirc)

(generate_opam_files true)

(source
 (github akhirsch/Pirouette-Compiler))

(authors "Andrew K. Hirsch" "Foundations of Decentralization Group")

(maintainers "Andrew K. Hirsch")

(license "Apache-2.0")

(package
 (name pirc)
 (synopsis "Pirouette Compiler")
 (description "A compiler for a typed functional choreographic language.")
 (depends
  (dune :build)
  (menhir :build)
  (ocaml
   (>= 5.0.0))
  (ppxlib
   (and
    (= 0.35.0)
    :build))
  (cohttp
   (>= 6.0.0))
  (cohttp-lwt-unix
   (>= 6.0.0))
  (http
   (>= 6.0.0))
  lwt
  stdio
  uri
  (bisect_ppx :with-test)
  (ounit2 :with-test)
  (ocamlformat
   (and
    (>= 0.29.0)
    :dev))
  (mdx :with-test)))
