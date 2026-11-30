module Response = Types.NavigationResponse;

type page = {
  href: string,
  origin: string,
  pathname: string,
  search: string,
};

let underBasePath = (~basePath, pathname) =>
  String.equal(basePath, "/")
  || String.equal(pathname, basePath)
  || String.starts_with(~prefix=basePath ++ "/", pathname);

let parse = (~base, url) =>
  try(Some(Webapi.Url.makeWith(url, ~base))) {
  | _ => None
  };

let routerUrl = (~basePath, ~page, url) =>
  switch (parse(~base=page.href, url)) {
  | Some(parsed)
      when
        String.equal(Webapi.Url.origin(parsed), page.origin)
        && underBasePath(~basePath, Webapi.Url.pathname(parsed)) =>
    Some(
      Webapi.Url.pathname(parsed)
      ++ Webapi.Url.search(parsed)
      ++ Webapi.Url.hash(parsed),
    )
  | Some(_)
  | None => None
  };

let maxRedirects = 5;

type redirect =
  | FollowRedirect(string)
  | LoadDocument(string)
  | RefuseRedirect(string);

let documentUrl = (~page, location) =>
  switch (parse(~base=page.href, location)) {
  | Some(parsed)
      when
        String.equal(Webapi.Url.protocol(parsed), "http:")
        || String.equal(Webapi.Url.protocol(parsed), "https:") =>
    LoadDocument(Webapi.Url.href(parsed))
  | Some(_)
  | None => RefuseRedirect(location)
  };

let redirect = (~basePath, ~page, ~followed, location) =>
  switch (routerUrl(~basePath, ~page, location)) {
  | Some(url) when followed < maxRedirects => FollowRedirect(url)
  | Some(_)
  | None => documentUrl(~page, location)
  };

let routed = (~basePath, ~patterns, url) =>
  switch (patterns) {
  | [] => true
  | patterns =>
    let pathname = fst(SearchKey.splitHref(url));
    List.exists(
      pattern => Pattern.matchesPath(~basePath, pattern, pathname),
      patterns,
    );
  };

let actionRedirect = (~basePath, ~patterns, ~page, href) =>
  switch (routerUrl(~basePath, ~page, href)) {
  | Some(url) when routed(~basePath, ~patterns, url) => FollowRedirect(url)
  | Some(_)
  | None => documentUrl(~page, href)
  };

let isCurrent = (~location: Types.Navigation.location, href) =>
  SearchKey.isCurrent(
    ~pathname=location.pathname,
    ~search=location.search,
    href,
  );

let popKind = (~search, kind) =>
  switch (kind) {
  | Types.Navigation.SearchOnly when !Search.valid(search) => Types.Navigation.Content
  | kind => kind
  };

let historyPopKind =
    (
      ~committed: Types.Navigation.committed,
      ~currentIdentity,
      ~historyState,
      target: Types.Navigation.location,
    ) =>
  popKind(~search=target.search) @@
  (
    switch (historyState) {
    | None
        when
          String.equal(target.pathname, committed.location.pathname)
          && String.equal(target.search, committed.location.search) => Types.Navigation.HashOnly
    | Some(_)
    | None =>
      Types.Navigation.classifyPopByContentIdentity(
        committed,
        ~target,
        ~currentIdentity,
        ~targetIdentity=Option.bind(historyState, History.contentIdentity),
      )
    }
  );

type outcome =
  | Ignore
  | DocumentLoad(string)
  | Fail(string);

let validationOutcome = error =>
  switch (error) {
  | Response.CanceledResponse => Ignore
  | Response.ProtocolVersionMismatch =>
    DocumentLoad("navigation protocol version does not match")
  | Response.RevisionMismatch =>
    DocumentLoad("server revision does not match")
  | Response.InvalidHttpStatus(_) =>
    Fail("navigation response has an invalid HTTP status")
  | Response.InvalidContentType(_) =>
    Fail("navigation response has an invalid content type")
  | Response.ResponseKindMismatch =>
    Fail("navigation response kind does not match its envelope")
  | Response.CanonicalUrlRejected(_) =>
    Fail("navigation response has an invalid canonical URL")
  };

let hashOf = href =>
  switch (String.index_opt(href, '#')) {
  | Some(index) => String.sub(href, index, String.length(href) - index)
  | None => ""
  };

let hashOnlyTarget =
    (~location: Types.Navigation.location, ~action, ~revalidate, href) =>
  switch (action) {
  | Types.Navigation.Pop => None
  | Types.Navigation.Push
  | Types.Navigation.Replace =>
    let hash = hashOf(href);
    !revalidate && hash != "" && isCurrent(~location, href)
      ? Some(hash) : None;
  };

let unchangedTarget =
    (
      ~location: Types.Navigation.location,
      ~status: Types.Navigation.status,
      ~action,
      ~revalidate,
      href,
    ) =>
  switch (action, status) {
  | (Types.Navigation.Pop, _)
  | (_, Types.Navigation.Loading(_)) => false
  | (
      Types.Navigation.Push | Types.Navigation.Replace,
      Types.Navigation.Idle | Types.Navigation.Failed(_),
    ) =>
    !revalidate
    && String.equal(hashOf(href), location.hash)
    && isCurrent(~location, href)
  };

let changedSearchKeys = (~current, ~next) => {
  let values = (search, key) =>
    Option.value(List.assoc_opt(key, search), ~default=[]);
  List.map(fst, current @ next)
  |> List.sort_uniq(String.compare)
  |> List.filter(key => values(current, key) != values(next, key));
};

let shallowSearchTarget =
    (
      ~location: Types.Navigation.location,
      ~action,
      ~revalidate,
      ~shallowKeys,
      href,
    ) =>
  switch (action, shallowKeys) {
  | (Types.Navigation.Pop, _)
  | (_, []) => None
  | (Types.Navigation.Push | Types.Navigation.Replace, _) =>
    let (_, search) = SearchKey.splitHref(href);
    let next = Search.valuesFromString(search);
    let changed =
      changedSearchKeys(
        ~current=Search.valuesFromString(location.search),
        ~next,
      );
    !revalidate
    && changed != []
    && List.for_all(key => List.mem(key, shallowKeys), changed)
    && SearchKey.isActive(~prefix=false, ~pathname=location.pathname, href)
      ? Some((Search.toString(next), hashOf(href))) : None;
  };

type searchUpdate =
  | SearchUnchanged
  | SearchPending
  | SearchCancel
  | SearchShallow(Types.Navigation.historyAction)
  | SearchServer(Types.Navigation.historyAction);

let searchUpdate =
    (
      ~committed,
      ~pending,
      ~pushedThisTick,
      ~shallowKeys,
      ~history: Types.Navigation.historyAction,
      next,
    ) => {
  let action =
    switch (pending, history) {
    | (Some((_, Types.Navigation.Push)), _) => Types.Navigation.Push
    | (_, Types.Navigation.Push) when pushedThisTick => Types.Navigation.Replace
    | _ => history
    };
  switch (pending) {
  | Some((search, _)) when Search.unchanged(~current=search, ~next) =>
    SearchPending
  | _ when Search.unchanged(~current=committed, ~next) =>
    Option.is_some(pending) ? SearchCancel : SearchUnchanged
  | _ =>
    changedSearchKeys(~current=Search.valuesFromString(committed), ~next)
    |> List.for_all(key => List.mem(key, shallowKeys))
      ? SearchShallow(action) : SearchServer(action)
  };
};
