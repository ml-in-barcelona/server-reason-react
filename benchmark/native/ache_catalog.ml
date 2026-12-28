open Ache
open Lwt.Syntax
module Catalog = Benchmark_scenarios.Ecommerce.Products100

let catalog () = Catalog.make (Catalog.makeProps ())
let html () = ReactDOM.renderToStaticMarkup (catalog ())
let snapshot = html ()
let page = Response.create ~headers:(Headers.of_list [ ("content-type", "text/html; charset=utf-8") ]) `OK
let flight = Response.create ~headers:(Headers.of_list [ ("content-type", "text/x-component") ]) `OK

let render reqd response run =
  Lwt.dont_wait
    (fun () ->
      let body = Buffer.create 4096 in
      let append chunk =
        Buffer.add_string body chunk;
        Lwt.return_unit
      in
      let* () = run append in
      Request_descriptor.respond_with_string reqd response (Buffer.contents body);
      Lwt.return_unit)
    (Request_descriptor.report_exn reqd)

let request_handler _ reqd =
  let request = Request_descriptor.request reqd in
  Body.Reader.close (Request_descriptor.request_body reqd);
  let send = Request_descriptor.respond_with_string reqd in
  match (request.meth, request.target) with
  | `GET, "/static" -> send page snapshot
  | `GET, "/html" -> send page (html ())
  | `GET, (("/flight/prod" | "/flight/dev") as path) ->
      let env = if path = "/flight/prod" then `Prod else `Dev in
      render reqd flight (fun subscribe -> ReactServerDOM.render_model ~env ~subscribe (catalog ()))
  | `GET, (("/rsc/prod" | "/rsc/dev") as path) ->
      let env = if path = "/rsc/prod" then `Prod else `Dev in
      render reqd page (fun append ->
          let* shell, subscribe = ReactServerDOM.render_html ~env (catalog ()) in
          let* () = append shell in
          subscribe append)
  | `GET, _ -> send (Response.create `Not_found) "Unknown benchmark"
  | _ -> send (Response.create ~headers:(Headers.of_list [ ("allow", "GET") ]) `Method_not_allowed) "GET only"

let error_handler _ ?request:_ error start_response =
  let body = start_response Headers.empty in
  Body.Writer.write_string body (Status.to_string (Server_connection.error_status error));
  Body.Writer.close body

let () =
  Sys.set_signal Sys.sigpipe Sys.Signal_ignore;
  let port = Option.fold ~none:3007 ~some:int_of_string (Sys.getenv_opt "PORT") in
  let on_error exn = prerr_endline (Printexc.to_string exn) in
  Lwt_main.run
    (Ache_lwt.Server.run ~on_error ~request_handler ~error_handler Unix.(ADDR_INET (inet_addr_loopback, port)))
