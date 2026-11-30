type navigate =
  ?history:RouterRuntime.Navigation.historyAction ->
  ?revalidate:bool ->
  ?resetScroll:bool ->
  RouterRuntime.destination ->
  RouterRuntime.Navigation.Result.t Js.Promise.t
type updateHash =
  hash:string ->
  ?history:RouterRuntime.Navigation.historyAction ->
  unit ->
  RouterRuntime.Navigation.Result.t

type blocker = Unblocked
type invalidation = All

module Link = struct
  type attributes = unit

  let createElement ~destination:_ ?attributes:_ ?className:_ ?target:_ ?download:_ ?isActive:_ ?history:_
      ?revalidate:_ ?resetScroll:_ ~children:_ () =
    ()
end
let navigate ?history:_ ?revalidate:_ ?resetScroll:_ _destination = failwith "not used"
let updateHash ~hash:_ ?history:_ () = failwith "not used"
type route = {
  location : RouterRuntime.Navigation.location;
  matches : RouterRuntime.Navigation.matched list;
  status : RouterRuntime.Navigation.status;
  pending : RouterRuntime.Navigation.location option;
  search : (string * string list) list;
  navigate : navigate;
  updateSearchWith :
    owned:string list ->
    ?shallow:string list ->
    ?history:RouterRuntime.Navigation.historyAction ->
    ((string * string list) list -> (string * string list) list) ->
    RouterRuntime.Navigation.Result.t Js.Promise.t;
  updateHash : updateHash;
}

let useRoute () =
  {
    location = { pathname = "/"; search = ""; hash = ""; key = "" };
    matches = [];
    status = RouterRuntime.Navigation.Idle;
    pending = None;
    search = [];
    navigate;
    updateSearchWith = (fun ~owned:_ ?shallow:_ ?history:_ _update -> failwith "not used");
    updateHash;
  }

let useBlocker _shouldBlock = Unblocked
let useInvalidate () _invalidation = ()
