let process_cache_does_not_share_the_request () =
  let session = React.Cache.make ~name:"session" ~scope:Process () in
  let lookup = function
    | "whoami" ->
        Some
          (ReactServerDOM.Body
             (fun _args ->
               Lwt.map
                 (fun name -> React.Model.Element (React.string name))
                 (React.Cache.run session ~key:"whoami" (fun () ->
                      Lwt.return
                        (match DreamRouter.get_cookie "session" with
                        | Some name -> name
                        | None -> "no cookie"
                        | exception Failure _ -> "no request")))))
    | _ -> None
  in
  let call name =
    let request =
      Dream.request ~method_:`POST ~target:"/app"
        ~headers:[ ("ACTION_ID", "whoami"); ("Content-Type", "application/json"); ("Cookie", "session=" ^ name) ]
        "[]"
    in
    Lwt_main.run (Dream.body (Dream.test (DreamRouter.streamFunctionResponse ~timeout:0.1 ~lookup) request))
  in
  ignore (call "alice");
  Alcotest.(check bool) "bob never sees alice" false (String.equal (call "bob") "0:\"alice\"\n")

let () =
  Alcotest.run "dream router known leaks"
    [
      ( "process cache",
        [ Alcotest.test_case "does not share the request" `Quick process_cache_does_not_share_the_request ] );
    ]
