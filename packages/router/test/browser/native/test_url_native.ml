let pattern = Router.Generated.pattern "/s/:v<string>"

let encodeSegment value =
  let href = Router.href (Router.Generated.destinationFromPattern ~pattern ~parameters:[ ("v", value) ] ~search:[]) in
  String.sub href 3 (String.length href - 3)

let platform =
  {
    UrlCases.text = Fun.id;
    encodeSearch = Router.Generated.encodeSearch;
    parseSearch =
      (fun search ->
        match Router.Server.Search.parse search with
        | Ok parsed -> Some (Router.Server.Search.unknown parsed ~owned:[])
        | Error _ -> None);
    encodeSegment;
    decodeSegment =
      (fun segment ->
        match Router.Server.Path.decodePathname ("/" ^ segment) with Ok [ decoded ] -> Some decoded | _ -> None);
  }

let () =
  List.iter
    (fun (name, value, expected) ->
      let printed = Router.Generated.encodeSearch [ ("k", [ value ]) ] in
      if printed <> "k=" ^ expected then failwith ("a search value with " ^ name ^ " was printed as " ^ printed);
      let printed = Router.Generated.encodeSearch [ (value, [ "v" ]) ] in
      if printed <> expected ^ "=v" then failwith ("a search name with " ^ name ^ " was printed as " ^ printed))
    [
      ("a lone byte", "\xff", "%EF%BF%BD");
      ("a truncated sequence", "\xe2\x82", "%EF%BF%BD");
      ("an encoded surrogate", "\xed\xa0\x80", "%EF%BF%BD%EF%BF%BD%EF%BF%BD");
    ];
  UrlCases.run platform print_endline
