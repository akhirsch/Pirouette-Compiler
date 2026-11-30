(* Where a participant sits in the test ring.

   Both participant executables pass a value once around a ring, so they share
   the same notion of who comes before and after them. *)

type position = {
  me : string;  (** Our own location name *)
  index : int;  (** Our position in the ring *)
  count : int;  (** Number of participants *)
  prev : string;  (** Location we receive from *)
  next : string;  (** Location we send to *)
}

(** Parses a runner argument of the form `<name>=http://<host>:<port>` *)
let parse_location (arg : string) : Http_runtime.location =
  let i = String.index arg '=' in
  let uri =
    Uri.of_string (String.sub arg (i + 1) (String.length arg - i - 1))
  in
  {
    name = String.sub arg 0 i;
    host = Option.get (Uri.host uri);
    port = Option.get (Uri.port uri);
  }

(** Starts the backend with the locations the runner gave us, and locates us in
    the ring.

    The runner passes our own location first, then everyone else's. The ring is
    the location names sorted lexicographically, so every participant agrees on
    the order without being told it.

    Raises if the arguments are malformed. *)
let locate () : position =
  let locations =
    Sys.argv |> Array.to_list |> List.tl |> List.map parse_location
  in
  (* Our name is first; the ring is everyone sorted *)
  let me = List.hd locations in
  Http_runtime.init ~self:me locations;
  let ring =
    locations
    (* |> List.map (fun (l : Http_runtime.location) -> l.name) *)
    |> List.sort
         (fun
           (location_a : Http_runtime.location)
           (location_b : Http_runtime.location)
         -> compare location_a.name location_b.name)
  in
  let count = List.length ring in
  let index = ring |> List.find_index (( = ) me) |> Option.get in
  let prev, next =
    ( List.nth ring ((index - 1 + count) mod count),
      List.nth ring ((index + 1) mod count) )
  in
  (* Create record, keeping only location names *)
  { me = me.name; index; count; prev = prev.name; next = next.name }
