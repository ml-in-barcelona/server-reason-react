let expect = (label, expected, actual) =>
  if (expected != actual) {
    failwith(label ++ ": expected " ++ expected ++ ", got " ++ actual);
  };

expect("optional catch-all absent", "/site/docs", Routes_gen.Docs.href());
expect(
  "optional catch-all present",
  "/site/docs/guide/caf%C3%A9/a%20b",
  Routes_gen.Docs.href(
    ~rest=["guide", "caf" ++ Js.String.fromCharCode(233), "a b"],
    (),
  ),
);
expect("optional segment absent", "/site/help", Routes_gen.Help.href());
expect(
  "optional segment present",
  "/site/help/de%20ch/topics/3",
  Routes_gen.HelpTopic.href(~lang="de ch", ~topic=3, ()),
);
expect(
  "hash after search",
  "/site/notes/1?tab=a%20b#top",
  Routes_gen.Note.href(
    ~id=1,
    ~search={ tab: Some("a b") },
    ~hash="top",
    (),
  ),
);
expect(
  "encoded hash",
  "/site/notes/1#a%20b%23%C3%A9",
  Routes_gen.Note.href(
    ~id=1,
    ~hash="a b#" ++ Js.String.fromCharCode(233),
    (),
  ),
);
expect(
  "lone surrogate hash",
  "/site/notes/1#%EF%BF%BD",
  Routes_gen.Note.href(~id=1, ~hash=Js.String.fromCharCode(0xd800), ()),
);
expect(
  "empty hash",
  "/site/notes/1",
  Routes_gen.Note.href(~id=1, ~hash="", ()),
);
expect(
  "search record",
  "/site/inspector?error=e&hash=a&target=x",
  SearchJsx.recordHref,
);
expect(
  "search constructor",
  "/site/inspector?input=x&target=a%20b",
  SearchJsx.constructorHref,
);
expect("search rsc round trip", "true", string_of_bool(SearchJsx.roundTrip));
expect(
  "search elements",
  "2",
  string_of_int(List.length(SearchJsx.elements)),
);

Router.React.searchValues :=
  [
    ("info-page", ["x"]),
    ("infoPage", ["label"]),
    ("resources-projectId", ["7"]),
    ("a-zone", ["w"]),
  ];
let supportSearch = ref(None);
SearchJsx.renderSupportSearch((search, update) =>
  supportSearch := Some((search, update))
)
|> ignore;
switch (supportSearch^) {
| None => failwith("Support.useSearch did not render")
| Some((search, update)) =>
  expect(
    "useSearch reads key",
    "x",
    Option.value(search.infoPage, ~default="-"),
  );
  expect(
    "useSearch reads default key",
    "7",
    string_of_int(search.resourcesProjectId),
  );
  expect("useSearch reads many key", "w", String.concat(",", search.zone));
  update(_ =>
    {
      ...search,
      infoPage: Some("y"),
      alpha: Some("q"),
    }
  )
  |> ignore;
  let describe = values =>
    values
    |> List.map(((name, values)) =>
         name ++ "=" ++ String.concat(",", values)
       )
    |> String.concat("&");
  switch (Router.React.searchUpdates^) {
  | [(owned, values)] =>
    expect(
      "useSearch owns keys",
      "info-page resources-projectId z a-zone",
      String.concat(" ", owned),
    );
    expect(
      "useSearch writes keys",
      "info-page=y&resources-projectId=7&z=q&a-zone=w",
      describe(values),
    );
  | _ => failwith("expected one search update")
  };
  expect(
    "useSearch passes the shallow keys",
    "z",
    switch (Router.React.searchShallow^) {
    | [shallow] => String.concat(",", shallow)
    | _ => "expected one search update"
    },
  );
};

Router.React.searchValues := [("info-page", ["x"]), ("other", ["kept"])];
Router.React.searchUpdates := [];
Router.React.searchShallow := [];
let supportUpdate = ref(None);
SearchJsx.renderSupportSearch((_, update) => supportUpdate := Some(update))
|> ignore;
switch (supportUpdate^) {
| None => failwith("Support.useSearch did not render")
| Some(update) =>
  update(search =>
    {
      ...search,
      infoPage: Some(Option.value(search.infoPage, ~default="") ++ "1"),
    }
  )
  |> ignore;
  update(search =>
    {
      ...search,
      infoPage: Some(Option.value(search.infoPage, ~default="") ++ "2"),
      alpha: Some("a"),
    }
  )
  |> ignore;
  expect(
    "useSearch update composes updates from the latest value",
    "info-page=x12&other=kept&z=a",
    Router.React.searchValues^
    |> List.sort(((left, _), (right, _)) => String.compare(left, right))
    |> List.map(((name, values)) =>
         name ++ "=" ++ String.concat(",", values)
       )
    |> String.concat("&"),
  );
  expect(
    "useSearch update owns the route keys",
    "info-page resources-projectId z a-zone",
    switch (Router.React.searchUpdates^) {
    | [(owned, _), _] => String.concat(" ", owned)
    | _ => "expected two updates"
    },
  );
  expect(
    "useSearch update passes the shallow keys",
    "z z",
    String.concat(" ", List.concat(Router.React.searchShallow^)),
  );
};

expect(
  "shallow search keys",
  "z",
  String.concat(
    ",",
    Router.Generated.shallowSearch(Routes_gen.Support.destination()),
  ),
);
expect(
  "no shallow search keys",
  "",
  String.concat(
    ",",
    Router.Generated.shallowSearch(
      Routes_gen.Inspector.destination(
        ~search=Routes_gen.Inspector.search(~target="t", ()),
        (),
      ),
    ),
  ),
);

let level = destination =>
  Router.PrefetchLevel.toString(Router.prefetchLevel(destination));
expect(
  "prefetch default",
  "intent",
  level(Routes_gen.Note.destination(~id=1, ())),
);
expect(
  "prefetch group",
  "viewport",
  level(Routes_gen.Settings.destination()),
);
expect(
  "prefetch override",
  "off",
  level(Routes_gen.SettingsBilling.destination()),
);
expect(
  "prefetch hash",
  "viewport",
  level(Routes_gen.Settings.destination(~hash="top", ())),
);

let matches = (path, pathname) =>
  switch (Router.Pattern.parse(path)) {
  | Ok(pattern) => Router.Pattern.matchesPath(pattern, pathname)
  | Error(_) => failwith("invalid pattern " ++ path)
  };
let expectMatch = (path, pathname, expected) =>
  if (matches(path, pathname) != expected) {
    failwith(
      "matchesPath "
      ++ path
      ++ " "
      ++ pathname
      ++ " should be "
      ++ string_of_bool(expected),
    );
  };
expectMatch("/", "/", true);
expectMatch("/app/notes", "/app/notes", true);
expectMatch("/app/notes", "/app/notes/", false);
expectMatch("/app/notes", "/app/%6Eotes", true);
expectMatch("/app/notes/:id<int>", "/app/notes/abc", true);
expectMatch("/app/notes/:id<int>", "/app/notes", false);
expectMatch("/assets/:parts<string...>", "/assets/a/b", true);
expectMatch("/assets/:parts<string...>", "/assets", false);
let unicode = Js.String.fromCharCode(233);
expectMatch("/caf" ++ unicode, "/caf%C3%A9", true);
expectMatch("/caf" ++ unicode, "/caf%c3%a9", true);
expectMatch("/caf" ++ unicode, "/caf%E9", false);
expectMatch("/" ++ Js.String.fromCharCode(0x20ac), "/%E2%82%AC", true);
expectMatch(
  "/" ++ Js.String.fromCharCodeMany([|0xd83d, 0xde00|]),
  "/%F0%9F%98%80",
  true,
);

let within = (basePath, path, pathname, expected) =>
  switch (Router.Pattern.parse(path)) {
  | Ok(pattern) =>
    if (Router.Pattern.matchesPath(~basePath, pattern, pathname) != expected) {
      failwith("matchesPath ~basePath:" ++ basePath ++ " " ++ pathname);
    }
  | Error(_) => failwith("invalid pattern " ++ path)
  };
within("/a%20b", "/notes/:id<int>", "/a%20b/notes/1", true);
within("/a%20b", "/", "/a%20b", true);
within("/a%20b", "/notes/:id<int>", "/a%20bc/notes/1", false);
within("/m%C3%BCnchen", "/docs", "/m%c3%bcnchen/docs", true);
