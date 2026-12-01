let testGeneratedHref = () => {
  let href =
    Routes.Note.href(
      ~workspaceId=WorkspaceId.make(7),
      ~id=NoteId.make(42),
      ~search=Routes.Note.search(~filter=Filter.make("active/ü"), ()),
      (),
    );
  Alcotest.check(
    Alcotest.string,
    "typed href",
    "/fixture/workspaces/7/notes/42?filter=active%2F%C3%BC",
    href,
  );
};

let testCanonicalSearch = () => {
  let href =
    Routes.Note.href(
      ~workspaceId=WorkspaceId.make(7),
      ~id=NoteId.make(42),
      ~search=
        Routes.Note.search(~page=2, ~filter=Filter.make("active/ü"), ()),
      (),
    );
  Alcotest.check(
    Alcotest.string,
    "canonical search",
    "/fixture/workspaces/7/notes/42?filter=active%2F%C3%BC&page=2",
    href,
  );
};

let testEncodeURIComponentParity = () => {
  let href =
    Routes.Note.href(
      ~workspaceId=WorkspaceId.make(7),
      ~id=NoteId.make(42),
      ~search=Routes.Note.search(~filter=Filter.make("it's"), ()),
      (),
    );
  Alcotest.check(
    Alcotest.string,
    "encodeURIComponent",
    "/fixture/workspaces/7/notes/42?filter=it's",
    href,
  );
};

let testCatchAllHref = () => {
  let href = Routes.Asset.href(~parts=["img", "café", "a+b"], ());
  Alcotest.check(
    Alcotest.string,
    "catch-all href",
    "/fixture/assets/img/caf%C3%A9/a%2Bb",
    href,
  );
};

let testCatchAllActiveRoute = () => {
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/assets/a/b",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Error(_) => Alcotest.fail("expected catch-all decode")
    | Ok(prepared) =>
      Alcotest.check(
        Alcotest.list(
          Alcotest.pair(
            Alcotest.string,
            Alcotest.list(Alcotest.pair(Alcotest.string, Alcotest.string)),
          ),
        ),
        "catch-all active route",
        [("Asset", [("parts", "a/b")])],
        Router.Server.EndpointRegistry.matches(matched, prepared)
        |> List.map(({ Router.Navigation.routeId, parameters }) =>
             (routeId, parameters)
           ),
      )
    }
  | _ => Alcotest.fail("expected catch-all match")
  };
};

let testCustomScalarHref = () => {
  let value = ScalarId.make("café+@");
  let href = Routes.Scalar.href(~scalarId=value, ());
  Alcotest.check(
    Alcotest.string,
    "custom scalar href",
    "/fixture/scalar/caf%C3%A9%2B%40",
    href,
  );
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  ScalarId.reset();
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/scalar/caf%C3%A9%2B%40",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Error(_) => Alcotest.fail("expected custom scalar decode")
    | Ok(_) =>
      Alcotest.check(
        Alcotest.option(Alcotest.string),
        "decoded custom scalar",
        Some("café+@"),
        ScalarId.parsed(),
      )
    }
  | _ => Alcotest.fail("expected custom scalar match")
  };
};

let testCustomScalarEncodesSlash = () =>
  Alcotest.check(
    Alcotest.string,
    "slash",
    "/fixture/scalar/a%2Fb",
    Routes.Scalar.href(~scalarId=ScalarId.make("a/b"), ()),
  );

let testRouteSearch = () => {
  let committed: Router.Navigation.committed = {
    location: {
      pathname: "/fixture/workspaces/7/search",
      search: "?page=two&view=4&filter=open&searchText=a%20b&other=1",
      hash: "",
      key: "search",
    },
    matches: [],
    layouts: [],
    revision: "r",
  };
  Alcotest.check(
    Alcotest.string,
    "root and route fields, bad page falls back",
    "1|a b|open|4",
    ReactDOM.renderToStaticMarkup(
      Router.React.locationScope(
        ~committed,
        ~children=
          Attachments.SearchProbe.make(Attachments.SearchProbe.makeProps()),
        (),
      ),
    ),
  );
};

let testGeneratedLink = () => {
  let link =
    <Routes.Note
      workspaceId={WorkspaceId.make(7)}
      id={NoteId.make(42)}
      className="note-link"
      target="_blank"
      download="note.txt"
      isActive=true>
      {React.string("Open")}
    </Routes.Note>;
  let html = ReactDOM.renderToStaticMarkup(link);
  Alcotest.check(
    Alcotest.string,
    "progressive link",
    {js|<a class="note-link" href="/fixture/workspaces/7/notes/42" target="_blank" download="note.txt" aria-current="page">Open</a>|js},
    html,
  );
};

let testGeneratedEndpoint = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/workspaces/7/notes/42",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Error(_) => Alcotest.fail("expected decoded endpoint")
    | Ok(prepared) =>
      switch (
        Lwt_main.run(
          Router.Server.Execution.run(
            Router.Server.Endpoint.execution(prepared, ~context=()),
          ),
        )
      ) {
      | Router.Loader.Data(plan) =>
        let result =
          Lwt_main.run(
            Router.Server.Plan.resolve(plan, ~applicationStatus=_ =>
              Router.Status.InternalServerError
            ),
          );
        Alcotest.check(
          Alcotest.bool,
          "page result",
          true,
          Option.is_some(result.element),
        );
        Alcotest.check(
          Alcotest.list(Alcotest.string),
          "loader order",
          ["workspace", "note:7:1"],
          WorkspaceLoader.events(),
        );
        Alcotest.check(
          Alcotest.option(Alcotest.string),
          "metadata title",
          Some("Note"),
          result.metadata.title,
        );
        Alcotest.check(
          Alcotest.option(Alcotest.string),
          "metadata description",
          Some("Workspace"),
          result.metadata.description,
        );
        Alcotest.check(
          Alcotest.list(Alcotest.pair(Alcotest.string, Alcotest.string)),
          "headers",
          [
            ("Cache-Control", "private"),
            ("X-Route", "note"),
            ("Vary", "Accept"),
          ],
          Router.Headers.toList(result.headers),
        );
        Alcotest.check(
          Alcotest.list(Alcotest.string),
          "attachment order",
          [
            "root-metadata",
            "root-headers",
            "workspace-metadata",
            "workspace-headers",
            "note-metadata",
            "note-headers",
          ],
          Attachments.events(),
        );
      | _ => Alcotest.fail("expected loader data")
      }
    }
  | _ => Alcotest.fail("expected generated endpoint")
  };
};

let testGeneratedDecodeIsLazy = () => {
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  NotePage.fail();
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/workspaces/7/notes/42",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Ok(prepared) =>
      let _branch = Router.Server.Endpoint.branch(prepared);
      NotePage.reset();
    | Error(_) => Alcotest.fail("expected decoded endpoint")
    }
  | _ => Alcotest.fail("expected generated endpoint")
  };
};

let testGeneratedDecodeError = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/workspaces/7/notes/nope",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Error(_) => Alcotest.fail("expected recoverable typed path error")
    | Ok(prepared) =>
      switch (
        Lwt_main.run(
          Router.Server.Execution.run(
            Router.Server.Endpoint.execution(prepared, ~context=()),
          ),
        )
      ) {
      | Router.Loader.Data(plan) =>
        let resolved =
          Lwt_main.run(
            Router.Server.Plan.resolve(plan, ~applicationStatus=_ =>
              Router.Status.InternalServerError
            ),
          );
        switch (resolved.error) {
        | Some(Router.Error.InvalidPathParameter({ name: "id" })) => ()
        | _ => Alcotest.fail("expected typed path error")
        };
        Alcotest.check(
          Alcotest.bool,
          "workspace boundary",
          true,
          List.mem("workspace-error", Attachments.events()),
        );
        Alcotest.check(
          Alcotest.list(Alcotest.string),
          "loaders skipped",
          [],
          WorkspaceLoader.events(),
        );
      | _ => Alcotest.fail("expected decode failure plan")
      }
    }
  | _ => Alcotest.fail("expected structural route match")
  };
};

let testGeneratedLoaderShortCircuit = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  WorkspaceLoader.notFound();
  let search =
    switch (Router.Server.Search.parse("")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected valid search")
    };
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/workspaces/7/notes/42",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Error(_) => Alcotest.fail("expected decoded endpoint")
    | Ok(prepared) =>
      switch (
        Lwt_main.run(
          Router.Server.Execution.run(
            Router.Server.Endpoint.execution(prepared, ~context=()),
          ),
        )
      ) {
      | Router.Loader.Data(plan) =>
        let result =
          Lwt_main.run(
            Router.Server.Plan.resolve(plan, ~applicationStatus=_ =>
              Router.Status.InternalServerError
            ),
          );
        Alcotest.check(
          Alcotest.int,
          "status",
          404,
          Router.Status.toInt(result.status),
        );
        Alcotest.check(
          Alcotest.list(Alcotest.string),
          "child skipped",
          ["workspace"],
          WorkspaceLoader.events(),
        );
        Alcotest.check(
          Alcotest.bool,
          "nearest boundary",
          true,
          Option.is_some(result.element),
        );
        Alcotest.check(
          Alcotest.list(Alcotest.string),
          "failure attachments",
          ["root-metadata", "root-headers"],
          Attachments.events(),
        );
      | _ => Alcotest.fail("expected failure plan")
      }
    }
  | _ => Alcotest.fail("expected generated endpoint")
  };
};

let testGeneratedBadDefaultSearch = () => {
  WorkspaceLoader.reset();
  let search =
    switch (Router.Server.Search.parse("?page=nope")) {
    | Ok(search) => search
    | Error(_) => Alcotest.fail("expected structurally valid search")
    };
  switch (
    Router.Server.EndpointRegistry.find(
      RoutesRegistry.registry,
      ~pathname="/workspaces/7/notes/42",
    )
  ) {
  | Ok(Some(matched)) =>
    switch (Router.Server.EndpointRegistry.decode(matched, ~search)) {
    | Ok(prepared) =>
      ignore(
        Lwt_main.run(
          Router.Server.Execution.run(
            Router.Server.Endpoint.execution(prepared, ~context=()),
          ),
        ),
      );
      Alcotest.check(
        Alcotest.list(Alcotest.string),
        "loaders read the default page",
        ["workspace", "note:7:1"],
        WorkspaceLoader.events(),
      );
    | Error(_) => Alcotest.fail("expected the default for a bad value")
    }
  | _ => Alcotest.fail("expected generated endpoint")
  };
};

let runEngine =
    (
      ~pathname,
      ~search="",
      ~kind=Router.Server.ServerEngine.Navigation,
      ~navigation=None,
      (),
    ) =>
  Lwt_main.run(
    Router.Server.ServerEngine.run(
      ~context=(),
      ~registry=RoutesRegistry.registry,
      ~basePath=RoutesRegistry.basePath,
      ~trailingSlash=Router.Server.TrailingSlash.Redirect,
      ~fallback=RoutesRegistry.fallback,
      ~applicationStatus=RoutesRegistry.applicationStatus,
      ~diagnosticId=_ => "diagnostic-1",
      ~revision=() => "revision-1",
      ~protocolVersion=2,
      {
        Router.Server.ServerEngine.pathname,
        search,
        hash: "",
        kind,
        navigation,
      },
    ),
  );

let testRscFullResponse = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  NotePage.reset();
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/42", ())) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      200,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.string,
      "content type",
      "application/react.component",
      Router.Headers.toList(response.resolved.headers)
      |> List.assoc("Content-Type"),
    );
    Alcotest.check(
      Alcotest.string,
      "response kind",
      "full",
      Router.Headers.toList(response.resolved.headers)
      |> List.assoc("Router-Response"),
    );
    Alcotest.check(
      Alcotest.string,
      "cache",
      "private, no-store",
      Router.Headers.toList(response.resolved.headers)
      |> List.assoc("Cache-Control"),
    );
    Alcotest.check(
      Alcotest.string,
      "revision",
      "revision-1",
      response.revision,
    );
    Alcotest.check(
      Alcotest.int,
      "matches",
      1,
      List.length(response.matches),
    );
  };
};

let testDocumentNotFoundResponse = () => {
  Attachments.reset();
  switch (
    runEngine(
      ~pathname="/fixture/missing",
      ~kind=Router.Server.ServerEngine.Document,
      (),
    )
  ) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      404,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.bool,
      "boundary",
      true,
      Option.is_some(response.resolved.element),
    );
    Alcotest.check(
      Alcotest.string,
      "content type",
      "text/html; charset=utf-8",
      Router.Headers.toList(response.resolved.headers)
      |> List.assoc("Content-Type"),
    );
    Alcotest.check(
      Alcotest.option(Alcotest.string),
      "root metadata",
      Some("Root"),
      response.resolved.metadata.title,
    );
  };
  switch (runEngine(~pathname="/fixture/missing", ())) {
  | Full(response) =>
    Alcotest.check(
      Alcotest.option(Alcotest.string),
      "root metadata on navigation",
      Some("Root"),
      response.resolved.metadata.title,
    );
    Alcotest.check(
      Alcotest.int,
      "no matches",
      0,
      List.length(response.matches),
    );
  | _ => Alcotest.fail("expected full navigation response")
  };
};

let testInternalResponseIsSafe = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  NoteLoader.fail();
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/42", ())) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    NoteLoader.reset();
    Alcotest.check(
      Alcotest.int,
      "status",
      500,
      Router.Status.toInt(response.resolved.status),
    );
    switch (response.resolved.error) {
    | Some(Router.Error.Internal({ diagnosticId: "diagnostic-1" })) => ()
    | _ => Alcotest.fail("expected safe diagnostic id")
    };
    Alcotest.check(
      Alcotest.bool,
      "error boundary",
      true,
      Option.is_some(response.resolved.element),
    );
  };
};

let testEngineDecodeError = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/nope", ())) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      400,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.bool,
      "boundary",
      true,
      Option.is_some(response.resolved.element),
    );
    Alcotest.check(
      Alcotest.bool,
      "workspace boundary",
      true,
      List.mem("workspace-error", Attachments.events()),
    );
    Alcotest.check(
      Alcotest.bool,
      "root boundary skipped",
      false,
      List.mem("root-error", Attachments.events()),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "loaders skipped",
      [],
      WorkspaceLoader.events(),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "no active routes",
      [],
      response.matches
      |> List.map(({ Router.Navigation.routeId, _ }) => routeId),
    );
    let initial =
      Router.Navigation.{
        location: {
          pathname: "/fixture/workspaces/7/notes/nope",
          search: "",
          hash: "",
          key: "decode-error",
        },
        matches: response.matches,
        layouts: response.layouts,
        revision: response.revision,
      };
    let probe =
      Attachments.ActiveRouteProbe.make(
        Attachments.ActiveRouteProbe.makeProps(),
      );
    let provider =
      Router.React.Provider.make(
        Router.React.Provider.makeProps(
          ~initial,
          ~registryFingerprint=response.registry_fingerprint,
          ~basePath=RoutesRegistry.basePath,
          ~metadata=React.null,
          ~children=probe,
          (),
        ),
      );
    Alcotest.check(
      Alcotest.string,
      "no active route",
      "none",
      ReactDOM.renderToStaticMarkup(provider),
    );
  };
};

let testNestedSearchDecodeError = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/search",
      ~search="?view=nope",
      (),
    )
  ) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      400,
      Router.Status.toInt(response.resolved.status),
    );
    switch (response.resolved.error) {
    | Some(Router.Error.InvalidSearchParameter({ name: "view" })) => ()
    | _ => Alcotest.fail("expected nested search error")
    };
    Alcotest.check(
      Alcotest.bool,
      "workspace boundary",
      true,
      List.mem("workspace-error", Attachments.events()),
    );
    Alcotest.check(
      Alcotest.bool,
      "root boundary skipped",
      false,
      List.mem("root-error", Attachments.events()),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "loaders skipped",
      [],
      WorkspaceLoader.events(),
    );
  };
};

let testBadRootSearchRendersPage = () => {
  WorkspaceLoader.reset();
  Attachments.reset();
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/notes/42",
      ~search="?page=nope&searchText=%FF&filter=open",
      (),
    )
  ) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      200,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.bool,
      "root invalid-search fallback skipped",
      false,
      List.mem("invalid-search", Attachments.events()),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "loaders read the default page",
      ["workspace", "note:7:1"],
      WorkspaceLoader.events(),
    );
  };
};

let testEngineRedirect = () => {
  WorkspaceLoader.reset();
  WorkspaceLoader.redirect();
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/42", ())) {
  | Full(_) => Alcotest.fail("expected redirect")
  | Patch(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Redirect(destination) =>
    Alcotest.check(
      Alcotest.string,
      "destination",
      "/login",
      Router.href(destination),
    )
  };
};

let testDeclaredRedirect = () => {
  WorkspaceLoader.reset();
  switch (
    runEngine(
      ~pathname="/fixture/legacy/7/notes/42",
      ~search="?page=2&searchText=legacy",
      (),
    )
  ) {
  | Full(_)
  | Patch(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_)
  | ReloadRequired => Alcotest.fail("expected redirect")
  | Redirect(destination) =>
    Alcotest.check(
      Alcotest.string,
      "destination",
      "/fixture/workspaces/7/notes/42?page=2&searchText=legacy",
      Router.href(destination),
    )
  };
  Alcotest.check(
    Alcotest.list(Alcotest.string),
    "no loaders",
    [],
    WorkspaceLoader.events(),
  );
};

let testApplicationErrorPolicy = () => {
  WorkspaceLoader.reset();
  WorkspaceLoader.error();
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/42", ())) {
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  | Patch(_)
  | ReloadRequired => Alcotest.fail("unexpected navigation response")
  | Full(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      403,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.bool,
      "boundary",
      true,
      Option.is_some(response.resolved.element),
    );
  };
};

let registryFingerprint = () =>
  "2." ++ Router.Server.EndpointRegistry.fingerprint(RoutesRegistry.registry);

let navigationFacts = (~from, ~registry, ~baseRevision) =>
  Some({
    Router.Server.ServerEngine.from: Some(from),
    registry: Some(registry),
    base_revision: Some(baseRevision),
  });

let navigateFrom = from =>
  navigationFacts(
    ~from,
    ~registry=registryFingerprint(),
    ~baseRevision="base-1",
  );

let revalidate =
  Some({
    Router.Server.ServerEngine.from: None,
    registry: Some(registryFingerprint()),
    base_revision: Some("base-1"),
  });

let testPatchResponse = () => {
  WorkspaceLoader.reset();
  let navigation = navigateFrom("/fixture/workspaces/7/notes/42");
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/notes/42/edit",
      ~navigation,
      (),
    )
  ) {
  | Patch(response) =>
    Alcotest.check(
      Alcotest.string,
      "base revision",
      "base-1",
      response.base_revision,
    );
    Alcotest.check(
      Alcotest.string,
      "graft",
      "7:group:111:workspaceId1:7",
      response.outlet,
    );
    Alcotest.check(
      Alcotest.string,
      "cache",
      "private, no-store",
      Router.Headers.toList(response.resolved.headers)
      |> List.assoc("Cache-Control"),
    );
  | Full(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected patch")
  };
};

let frame = value => string_of_int(String.length(value)) ++ ":" ++ value;
let rootGraft = frame("root");
let workspaceGraft = workspaceId =>
  frame("group:1") ++ frame("workspaceId") ++ frame(workspaceId);
let teamGraft = teamId =>
  frame("group:2") ++ frame("teamId") ++ frame(teamId);

let resetFixture = () => {
  WorkspaceLoader.reset();
  NoteLoader.reset();
  MemberLoader.reset();
  NotePage.reset();
  Attachments.reset();
};

let expectPatch = (~to_, ~navigation) =>
  switch (runEngine(~pathname=to_, ~navigation, ())) {
  | Patch(response) => response
  | Full(_) => Alcotest.fail("expected patch, got full")
  | ReloadRequired => Alcotest.fail("expected patch, got reload")
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected patch, got redirect")
  };

let expectFull = (~to_, ~navigation) =>
  switch (runEngine(~pathname=to_, ~navigation, ())) {
  | Full(response) => response
  | Patch(_) => Alcotest.fail("expected full, got patch")
  | ReloadRequired => Alcotest.fail("expected full, got reload")
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full, got redirect")
  };

let checkLayouts = expected =>
  Alcotest.check(
    Alcotest.list(Alcotest.string),
    "rendered layouts",
    expected,
    Attachments.layouts(),
  );

let checkPatchGraft = (~from, ~to_, ~graft, ~layouts) => {
  let response = expectPatch(~to_, ~navigation=navigateFrom(from));
  Alcotest.check(Alcotest.string, "graft", graft, response.outlet);
  Alcotest.check(
    Alcotest.int,
    "status",
    200,
    Router.Status.toInt(response.resolved.status),
  );
  checkLayouts(layouts);
};

let checkFullResponse = (~to_, ~navigation, ~layouts) => {
  let response = expectFull(~to_, ~navigation);
  Alcotest.check(
    Alcotest.int,
    "status",
    200,
    Router.Status.toInt(response.resolved.status),
  );
  checkLayouts(layouts);
};

let checkPatchMatchesFull = (~from, ~to_, ~arrange, ~graft, ~above) => {
  resetFixture();
  arrange();
  let response = expectPatch(~to_, ~navigation=navigateFrom(from));
  Alcotest.check(Alcotest.string, "graft", graft, response.outlet);
  let patchLayouts = Attachments.layouts();
  resetFixture();
  arrange();
  ignore(expectFull(~to_, ~navigation=None));
  Alcotest.check(
    Alcotest.list(Alcotest.string),
    "patch omits only the layouts above the graft",
    Attachments.layouts(),
    above @ patchLayouts,
  );
};

let searchNavigation = (~from, ~search) =>
  runEngine(
    ~pathname="/fixture/workspaces/7/notes/42",
    ~search,
    ~navigation=navigateFrom(from),
    (),
  );

let testPatchRouteSearchChange = () => {
  resetFixture();
  switch (
    searchNavigation(
      ~from="/fixture/workspaces/7/notes/42?filter=open",
      ~search="?filter=closed",
    )
  ) {
  | Patch(response) =>
    Alcotest.check(
      Alcotest.string,
      "graft",
      workspaceGraft("7"),
      response.outlet,
    );
    checkLayouts([]);
  | Full(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) =>
    Alcotest.fail("a route search change did not answer a patch")
  };
};

let testFullRootSearchChange = () => {
  resetFixture();
  switch (
    searchNavigation(
      ~from="/fixture/workspaces/7/notes/42?filter=open",
      ~search="?filter=open&page=2",
    )
  ) {
  | Full(_) => checkLayouts(["root-layout", "workspace-layout"])
  | Patch(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) =>
    Alcotest.fail("a root search change did not answer a full response")
  };
};

let testPatchLoaderGroupRegularNavigation = () => {
  resetFixture();
  checkPatchGraft(
    ~from="/fixture/workspaces/7/notes/42",
    ~to_="/fixture/workspaces/7/notes/42/edit",
    ~graft=workspaceGraft("7"),
    ~layouts=[],
  );
};

let testPatchLoaderGroupRevalidate = () => {
  resetFixture();
  checkFullResponse(
    ~to_="/fixture/workspaces/7/notes/42/edit",
    ~navigation=revalidate,
    ~layouts=["root-layout", "workspace-layout"],
  );
};

let testPatchLoaderGroupCrossInstance = () => {
  resetFixture();
  checkPatchGraft(
    ~from="/fixture/workspaces/7/notes/42",
    ~to_="/fixture/workspaces/8/notes/42",
    ~graft=rootGraft,
    ~layouts=["workspace-layout"],
  );
};

let testPatchPlainGroupRegularNavigation = () => {
  resetFixture();
  checkPatchGraft(
    ~from="/fixture/teams/9",
    ~to_="/fixture/teams/9/members",
    ~graft=teamGraft("9"),
    ~layouts=[],
  );
};

let testPatchPlainGroupRevalidate = () => {
  resetFixture();
  checkFullResponse(
    ~to_="/fixture/teams/9/members",
    ~navigation=revalidate,
    ~layouts=["root-layout", "team-layout"],
  );
};

let testPatchPlainGroupCrossInstance = () => {
  resetFixture();
  checkPatchGraft(
    ~from="/fixture/teams/9",
    ~to_="/fixture/teams/10/members",
    ~graft=rootGraft,
    ~layouts=["team-layout"],
  );
};

let testPatchGroupLoaderFailureClampsGraft = () =>
  checkPatchMatchesFull(
    ~from="/fixture/workspaces/7/notes/42",
    ~to_="/fixture/workspaces/7/notes/42/edit",
    ~arrange=WorkspaceLoader.error,
    ~graft=rootGraft,
    ~above=["root-layout"],
  );

let testPatchGroupLoaderNotFoundClampsGraft = () =>
  checkPatchMatchesFull(
    ~from="/fixture/workspaces/7/notes/42",
    ~to_="/fixture/workspaces/7/notes/42/edit",
    ~arrange=WorkspaceLoader.notFound,
    ~graft=rootGraft,
    ~above=["root-layout"],
  );

let testPatchRouteLoaderFailureKeepsGroupGraft = () =>
  checkPatchMatchesFull(
    ~from="/fixture/workspaces/7/notes/42",
    ~to_="/fixture/workspaces/7/notes/42/edit",
    ~arrange=NoteLoader.notFound,
    ~graft=workspaceGraft("7"),
    ~above=["root-layout", "workspace-layout"],
  );

let testPatchPlainGroupRouteLoaderFailureKeepsGraft = () => {
  checkPatchMatchesFull(
    ~from="/fixture/teams/9",
    ~to_="/fixture/teams/9/members",
    ~arrange=MemberLoader.notFound,
    ~graft=teamGraft("9"),
    ~above=["root-layout", "team-layout"],
  );
  resetFixture();
  MemberLoader.notFound();
  let response =
    expectFull(~to_="/fixture/teams/9/members", ~navigation=None);
  Alcotest.check(
    Alcotest.list(Alcotest.string),
    "not-found keeps the matches",
    ["Team", "TeamMember"],
    response.matches
    |> List.map(({ Router.Navigation.routeId, _ }) => routeId),
  );
};

let testPatchGroupLoaderRedirectEscapes = () => {
  resetFixture();
  WorkspaceLoader.redirect();
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/notes/42/edit",
      ~navigation=navigateFrom("/fixture/workspaces/7/notes/42"),
      (),
    )
  ) {
  | Redirect(destination) =>
    Alcotest.check(
      Alcotest.string,
      "destination",
      "/login",
      Router.href(destination),
    )
  | Full(_)
  | Patch(_)
  | ReloadRequired
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected redirect")
  };
};

let testDecodeErrorPatchResponse = () => {
  WorkspaceLoader.reset();
  let navigation = navigateFrom("/fixture/workspaces");
  switch (
    runEngine(~pathname="/fixture/workspaces/7/notes/nope", ~navigation, ())
  ) {
  | Patch(response) =>
    Alcotest.check(
      Alcotest.int,
      "status",
      400,
      Router.Status.toInt(response.resolved.status),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "no active routes",
      [],
      response.matches
      |> List.map(({ Router.Navigation.routeId, _ }) => routeId),
    );
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "loaders skipped",
      [],
      WorkspaceLoader.events(),
    );
  | Full(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected decode-error patch")
  };
};

let testRegistryMismatchReloadsBeforeLoaders = () => {
  WorkspaceLoader.reset();
  let navigation =
    navigationFacts(
      ~from="/fixture/workspaces/7/notes/42",
      ~registry="2.not-the-registry",
      ~baseRevision="base-1",
    );
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/notes/42/edit",
      ~navigation,
      (),
    )
  ) {
  | ReloadRequired =>
    Alcotest.check(
      Alcotest.list(Alcotest.string),
      "loaders skipped",
      [],
      WorkspaceLoader.events(),
    )
  | Full(_)
  | Patch(_)
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected reload-required")
  };
};

let testMissingNavigationFactsDegradeToFull = () => {
  switch (runEngine(~pathname="/fixture/workspaces/7/notes/42/edit", ())) {
  | Full(_) => ()
  | Patch(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  };
};

let testOversizedNavigationFromDegradesToFull = () => {
  let navigation = navigateFrom(String.make(2049, 'x'));
  switch (
    runEngine(
      ~pathname="/fixture/workspaces/7/notes/42/edit",
      ~navigation,
      (),
    )
  ) {
  | Full(_) => ()
  | Patch(_)
  | ReloadRequired
  | Redirect(_)
  | PermanentRedirect(_)
  | PrefetchRefused(_) => Alcotest.fail("expected full response")
  };
};

let () =
  Alcotest.run(
    "router generation cycle",
    [
      (
        "native",
        [
          Alcotest.test_case("generated href", `Quick, testGeneratedHref),
          Alcotest.test_case("canonical search", `Quick, testCanonicalSearch),
          Alcotest.test_case(
            "encodeURIComponent parity",
            `Quick,
            testEncodeURIComponentParity,
          ),
          Alcotest.test_case("catch-all href", `Quick, testCatchAllHref),
          Alcotest.test_case(
            "catch-all active route",
            `Quick,
            testCatchAllActiveRoute,
          ),
          Alcotest.test_case(
            "custom scalar href",
            `Quick,
            testCustomScalarHref,
          ),
          Alcotest.test_case(
            "custom scalar encodes slash",
            `Quick,
            testCustomScalarEncodesSlash,
          ),
          Alcotest.test_case("generated link", `Quick, testGeneratedLink),
          Alcotest.test_case("route search", `Quick, testRouteSearch),
          Alcotest.test_case(
            "generated endpoint",
            `Quick,
            testGeneratedEndpoint,
          ),
          Alcotest.test_case(
            "generated endpoint decode is lazy",
            `Quick,
            testGeneratedDecodeIsLazy,
          ),
          Alcotest.test_case(
            "generated decode error",
            `Quick,
            testGeneratedDecodeError,
          ),
          Alcotest.test_case(
            "generated loader short circuit",
            `Quick,
            testGeneratedLoaderShortCircuit,
          ),
          Alcotest.test_case(
            "generated bad default search",
            `Quick,
            testGeneratedBadDefaultSearch,
          ),
          Alcotest.test_case(
            "RSC full response",
            `Quick,
            testRscFullResponse,
          ),
          Alcotest.test_case(
            "document not-found response",
            `Quick,
            testDocumentNotFoundResponse,
          ),
          Alcotest.test_case(
            "internal response is safe",
            `Quick,
            testInternalResponseIsSafe,
          ),
          Alcotest.test_case(
            "engine decode error",
            `Quick,
            testEngineDecodeError,
          ),
          Alcotest.test_case(
            "nested search decode error",
            `Quick,
            testNestedSearchDecodeError,
          ),
          Alcotest.test_case(
            "bad root search renders the page",
            `Quick,
            testBadRootSearchRendersPage,
          ),
          Alcotest.test_case("engine redirect", `Quick, testEngineRedirect),
          Alcotest.test_case(
            "declared redirect",
            `Quick,
            testDeclaredRedirect,
          ),
          Alcotest.test_case(
            "application error policy",
            `Quick,
            testApplicationErrorPolicy,
          ),
          Alcotest.test_case("patch response", `Quick, testPatchResponse),
          Alcotest.test_case(
            "route search change patch",
            `Quick,
            testPatchRouteSearchChange,
          ),
          Alcotest.test_case(
            "root search change full",
            `Quick,
            testFullRootSearchChange,
          ),
          Alcotest.test_case(
            "loader group patch",
            `Quick,
            testPatchLoaderGroupRegularNavigation,
          ),
          Alcotest.test_case(
            "loader group revalidate",
            `Quick,
            testPatchLoaderGroupRevalidate,
          ),
          Alcotest.test_case(
            "loader group cross instance",
            `Quick,
            testPatchLoaderGroupCrossInstance,
          ),
          Alcotest.test_case(
            "plain group patch",
            `Quick,
            testPatchPlainGroupRegularNavigation,
          ),
          Alcotest.test_case(
            "plain group revalidate",
            `Quick,
            testPatchPlainGroupRevalidate,
          ),
          Alcotest.test_case(
            "plain group cross instance",
            `Quick,
            testPatchPlainGroupCrossInstance,
          ),
          Alcotest.test_case(
            "group loader failure clamps graft",
            `Quick,
            testPatchGroupLoaderFailureClampsGraft,
          ),
          Alcotest.test_case(
            "group loader not-found clamps graft",
            `Quick,
            testPatchGroupLoaderNotFoundClampsGraft,
          ),
          Alcotest.test_case(
            "route loader failure keeps group graft",
            `Quick,
            testPatchRouteLoaderFailureKeepsGroupGraft,
          ),
          Alcotest.test_case(
            "plain group route loader failure keeps graft",
            `Quick,
            testPatchPlainGroupRouteLoaderFailureKeepsGraft,
          ),
          Alcotest.test_case(
            "group loader redirect escapes patch",
            `Quick,
            testPatchGroupLoaderRedirectEscapes,
          ),
          Alcotest.test_case(
            "decode-error patch response",
            `Quick,
            testDecodeErrorPatchResponse,
          ),
          Alcotest.test_case(
            "registry mismatch reloads before loaders",
            `Quick,
            testRegistryMismatchReloadsBeforeLoaders,
          ),
          Alcotest.test_case(
            "missing navigation facts degrade to full",
            `Quick,
            testMissingNavigationFactsDegradeToFull,
          ),
          Alcotest.test_case(
            "oversized navigation-from degrades to full",
            `Quick,
            testOversizedNavigationFromDegradesToFull,
          ),
        ],
      ),
    ],
  );
