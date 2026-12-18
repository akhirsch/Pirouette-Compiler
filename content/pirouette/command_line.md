+++
title = "Command Line"
weight = 1
+++

# Interface

The command line interface (CLI) allows the use of the Pirouette compiler directly from the command line with a varied number of flags.

A typical usage of Pirouette may look like `dune exec pirc -- "Alice" -f examplein.pirc -m -o exampleout.ml`. This example takes a file named `examplein.pirc` as input, a location name `Alice` to be used with the dummy backend, and a file named `exampleout.ml` as output.

# Flags

The CLI comes with various flags that can be used to change how input is taken, change what is output, or both. Backend flags (`-p`, `-d`, `-m`, `-e`) cannot be used together, you must use one at a time.

- `--output`: Allows compiler to output into a file, otherwise `stdout` will be used. Can also be set with `-o`.
- `--verbose`: NOT CURRENTLY IMPLEMENTED. Outputs debug information along with standard output. Can also be set with `-v`.
- `--file`: Used to provide a Pirouette file to be used as input. Can also be set with `-f`.
- `--input`: Allows taking a string of Pirouette code instead of a file. An example is `dune exec pirc -- --input "type foo := int" -o output.ml`. Can also be set with `-i`.
- `--pretty`: Displays the input as a pretty-printed AST. Note that if this flag is set, an ocaml file will not be created. Can also be set with `-p`.
- `--dot`: Creates DOT code representing the input as an AST that can be visualized as a graph. Note that if this flag is set, an ocaml file will not be created. Can also be set with `-d`.
- `--dummy`: Uses the dummy backend to create Ocaml code from the input. Requires giving a location name (multiple names can be given). Can also be set with `-m`.
- `--eio`: Works the same as `--dummy`, but uses the eio backend instead. Can also be set with `-e`.
