let committed : RouterRuntime.Navigation.committed =
  {
    location = { pathname = "/app/notes"; search = ""; hash = ""; key = "server" };
    matches = [];
    layouts = [];
    revision = "r1";
  }

let destination = RouterRuntime.destination ~path:"/app/notes"
let link () = RouterReact.Link.make (RouterReact.Link.makeProps ~destination ~children:(React.string "Notes") ())

let routed () =
  React.Upper_case_component
    ( "Routed",
      fun () ->
        let { RouterReact.location; _ } = RouterReact.useRoute () in
        RouterReact.Link.make
          (RouterReact.Link.makeProps ~destination
             ~isActive:(RouterReact.sameUrl location destination)
             ~children:(React.string "Notes") ()) )

let model element =
  let rows = Buffer.create 256 in
  Lwt_main.run
    (ReactServerDOM.render_model
       ~subscribe:(fun row ->
         Buffer.add_string rows row;
         Lwt.return ())
       element);
  Buffer.contents rows

let contains text needle =
  let length = String.length needle in
  let rec loop index =
    index + length <= String.length text && (String.sub text index length = needle || loop (index + 1))
  in
  loop 0

let () =
  let scoped = RouterReact.locationScope ~committed ~children:(routed ()) () in
  if not (contains (model scoped) "aria-current") then
    failwith "a server Link from useRoute had no aria-current in the Flight payload";
  if not (contains (ReactDOM.renderToString scoped) "aria-current=\"page\"") then
    failwith "a server Link from useRoute had no aria-current in the HTML";
  if contains (model (RouterReact.locationScope ~committed ~children:(link ()) ())) "aria-current" then
    failwith "a Link without isActive claimed to be current"
