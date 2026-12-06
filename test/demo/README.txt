The run the demo, run these commands:

dune exec pirc -- demo.nir -o test/demo/demo.ml
dune build
dune exec _build/default/test/demo/demo.exe

demo.nir doesn't exist, but this is fine. For this demo, I hard coded the location names and file locations into the cli entrypoint. So no matter what you put
the input file as, it will always compile with the locations and get the correct locations. NO OTHER EIO PROGRAM WORKS RIGHT NOW!