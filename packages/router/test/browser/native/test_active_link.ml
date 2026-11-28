let committed pathname search : RouterRuntime.Navigation.committed =
  { location = { pathname; search; hash = ""; key = "server" }; matches = []; layouts = []; revision = "r1" }

let render ~pathname ?(search = "") element =
  ReactDOM.renderToString (RouterReact.locationScope ~committed:(committed pathname search) ~children:element ())

let contains text needle =
  let length = String.length needle in
  let rec loop index =
    index + length <= String.length text && (String.sub text index length = needle || loop (index + 1))
  in
  loop 0

let link ?isActive path =
  RouterReact.Link.make
    (RouterReact.Link.makeProps ~destination:(RouterRuntime.destination ~path) ?isActive
       ~children:(React.string "Notes") ())

let routed path =
  let probe () =
    let { RouterReact.location; _ } = RouterReact.useRoute () in
    let destination = RouterRuntime.destination ~path in
    RouterReact.Link.make
      (RouterReact.Link.makeProps ~destination
         ~isActive:(RouterReact.sameUrl location destination)
         ~children:(React.string "Notes") ())
  in
  React.Upper_case_component ("Probe", probe)

let pending path =
  let probe () =
    let { RouterReact.pending; _ } = RouterReact.useRoute () in
    let destination = RouterRuntime.destination ~path in
    React.string
      (if Option.fold ~none:false ~some:(fun location -> RouterReact.sameUrl location destination) pending then "yes"
       else "no")
  in
  React.Upper_case_component ("Probe", probe)

let at ?(search = "") pathname : RouterRuntime.Navigation.location = { pathname; search; hash = ""; key = "k" }
let to_ path = RouterRuntime.destination ~path
let failures = ref []
let expect name condition = if not condition then failures := name :: !failures
let current html = contains html "aria-current=\"page\""

let () =
  expect "a link on its own location is not marked" (not (current (render ~pathname:"/app/notes" (link "/app/notes"))));
  expect "isActive=true renders aria-current" (current (render ~pathname:"/" (link ~isActive:true "/app/notes")));
  expect "isActive=false renders no aria-current"
    (not (current (render ~pathname:"/app/notes" (link ~isActive:false "/app/notes"))));
  expect "a link renders no router attribute" (not (contains (render ~pathname:"/" (link "/app")) "data-router"));
  expect "a link from useRoute and sameUrl is current" (current (render ~pathname:"/app/notes" (routed "/app/notes")));
  expect "a link from useRoute and sameUrl elsewhere is not current"
    (not (current (render ~pathname:"/app/teams" (routed "/app/notes"))));
  expect "sameUrl with another search is false" (not (RouterReact.sameUrl (at ~search:"?page=2" "/app") (to_ "/app")));
  expect "sameUrl matches the search in any order"
    (RouterReact.sameUrl (at ~search:"?b=1&q=a+b" "/app") (to_ "/app?q=a%20b&b=1"));
  expect "sameUrl ignores the hash" (RouterReact.sameUrl (at "/app") (to_ "/app#top"));
  expect "samePath ignores the search" (RouterReact.samePath (at ~search:"?q=1" "/app") (to_ "/app"));
  expect "samePath is false below the path" (not (RouterReact.samePath (at "/app/notes/1") (to_ "/app/notes")));
  expect "underPath matches below" (RouterReact.underPath (at "/app/a/b") (to_ "/app/a"));
  expect "underPath matches the path with a search" (RouterReact.underPath (at "/app/notes") (to_ "/app/notes?x=1"));
  expect "underPath does not match above" (not (RouterReact.underPath (at "/app") (to_ "/app/a")));
  expect "underPath compares whole segments" (not (RouterReact.underPath (at "/app/notes-archive") (to_ "/app/notes")));
  expect "underPath compares decoded segments" (RouterReact.underPath (at "/app/caf%c3%a9/1") (to_ "/app/caf%C3%A9"));
  expect "useRoute has no pending location on the server" (contains (render ~pathname:"/app" (pending "/app")) "no");
  match !failures with [] -> () | names -> failwith (String.concat ", " (List.rev names))
