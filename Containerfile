# Containerfile — isolated environment for building and testing pirc in
# CI (used by `compose.yaml`)
#
# ### Reproducibility
#
# To maintain reproducibility, the base image is pinned by digest (sha256 hash below).
# We never run `opam update`, so dependencies always resolve against that snapshot.
# 
# Currently, we use OCaml 5.2.1 (same as .github/workflows/check-code.yml). To upgrade, change the sha256
# hash below to the latest version. You can obtain the latest version through:
# ```bash
#   podman pull docker.io/ocaml/opam:debian-12-ocaml-5.2
#   podman image inspect docker.io/ocaml/opam:debian-12-ocaml-5.2 \
#     --format '{{json .RepoDigests}}'
# ```
#
# ### Architectures
#
# The base image supports multiple architectures (amd64, arm64, etc.).
#
# ### Ports
#
# To test the HTTP backend, test/http_runtime asks the kernel for free ports
# on localhost. Each container has its own loopback interface, so the tests
# can access the whole port range and nothing interacts with the host's network.
# That includes `--network none`.
FROM docker.io/ocaml/opam:debian-12-ocaml-5.2@sha256:0343825a9ce0d3db5037b08475c3c9c57652df725bfdc76e81ce8befdfd9e275

# System dependencies:
# - graphviz for test/dottests (`dot`)
# - libgmp-dev for conf-gmp (cohttp-lwt-unix -> conduit -> ... -> zarith)
RUN sudo apt-get update \
 && sudo apt-get install -y --no-install-recommends graphviz libgmp-dev \
 && sudo rm -rf /var/lib/apt/lists/*

WORKDIR /home/opam/pirc

# Install OCaml deps in their own layer, keyed only on dune-project, so source
# changes don't reinstall them. pirc.opam is generated from dune-project (and
# gitignored), so we generate it here.
#
# `--chown` changes the owner of the copied files from the default `root` to
# `opam` (the base image's default user). We need this because dune runs as
# `opam` and must write into this directory (`pirc.opam`, `_build/`).
#
# `opam clean` then deletes install leftovers to shrink the layer: per-switch
# build dirs, backups and sources (`--switch-cleanup`, in all switches via
# `--all-switches`), downloaded archives (`--download-cache`) and logs (`--logs`).
COPY --chown=opam:opam dune-project ./
RUN opam install -y dune \
 && opam exec -- dune build pirc.opam \
 && opam install -y ./pirc.opam --deps-only --with-test \
 && opam clean --all-switches --switch-cleanup --download-cache --logs

# Copy the rest of the project
#
# This COPY is separate to allow podman to cache dependencies
# and only rebuild the project (if dependencies remain unchanged).
COPY --chown=opam:opam . ./

ENTRYPOINT ["opam", "exec", "--"]
CMD ["sh", "-c", "dune build && dune test"]
