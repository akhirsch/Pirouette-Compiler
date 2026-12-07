DELAY="${DELAY:-6}"

while true; do
  dune exec pirc -- demo.nir -o test/demo/demo.ml \
    && dune exec _build/default/test/demo/demo.exe
  sleep "$DELAY"
done