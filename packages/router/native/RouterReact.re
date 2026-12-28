type navigationResult = Types.Navigation.Result.t;
type navigate =
  (
    ~history: Types.Navigation.historyAction=?,
    ~revalidate: bool=?,
    ~resetScroll: bool=?,
    RouterRuntime.destination
  ) =>
  Js.Promise.t(navigationResult);
type updateSearch =
  (
    ~owned: list(string),
    ~values: list((string, list(string))),
    ~shallow: list(string)=?,
    ~history: Types.Navigation.historyAction=?,
    unit
  ) =>
  Js.Promise.t(navigationResult);
type updateSearchWith =
  (
    ~owned: list(string),
    ~shallow: list(string)=?,
    ~history: Types.Navigation.historyAction=?,
    list((string, list(string))) => list((string, list(string)))
  ) =>
  Js.Promise.t(navigationResult);
type updateHash =
  (~hash: string, ~history: Types.Navigation.historyAction=?, unit) =>
  navigationResult;

type navigationErrorRecovery =
  | StayOnPage
  | DocumentLoad;

type navigationError = {
  target: string,
  message: string,
  recovery: navigationErrorRecovery,
};

type blocker =
  | Unblocked
  | Blocked({
      target: string,
      action: Types.Navigation.historyAction,
      proceed: unit => unit,
      cancel: unit => unit,
    });

type invalidation =
  | All
  | Prefix(RouterRuntime.destination);

type route = {
  location: Types.Navigation.location,
  matches: list(Types.Navigation.matched),
  status: Types.Navigation.status,
  pending: option(Types.Navigation.location),
  search: list((string, list(string))),
  navigate,
  updateSearch,
  updateSearchWith,
  updateHash,
};

type contextValue = {
  committed: Types.Navigation.committed,
  search: list((string, list(string))),
};

let parseSearch = search =>
  switch (Query.parse(search)) {
  | Ok(values) => values
  | Error(_) => []
  };

let context: React.Context.t(option(contextValue)) =
  React.createContext(None);
let provider = React.Context.provider(context);

module Provider = {
  [@react.component]
  let make =
      (~onNavigationError as _: option(navigationError => unit)=?, ~children) => children;
};

module Root = {
  [@react.component]
  let make =
      (
        ~initial,
        ~protocolVersion as _=2,
        ~registryFingerprint as _,
        ~basePath as _,
        ~pageCacheCapacity as _=30,
        ~pageCacheMaxAge as _=0.0,
        ~routes as _: array(string)=[||],
        ~interceptLinks as _=true,
        ~viewTransitions as _=false,
        ~metadata as _,
        ~children,
      ) =>
    provider(
      React.Context.makeProps(
        ~value=
          Some({
            committed: initial,
            search: parseSearch(initial.location.search),
          }),
        ~children=React.array([|React.null, children|]),
        (),
      ),
    );
};

let unavailable = () =>
  invalid_arg("router commands are unavailable during server rendering");
let navigate: navigate =
    (~history as _=?, ~revalidate as _=?, ~resetScroll as _=?, _destination) =>
  unavailable();
let updateSearch: updateSearch =
    (~owned as _, ~values as _, ~shallow as _=?, ~history as _=?, ()) =>
  unavailable();
let updateSearchWith: updateSearchWith =
    (~owned as _, ~shallow as _=?, ~history as _=?, _update) =>
  unavailable();
let updateHash: updateHash = (~hash as _, ~history as _=?, ()) =>
  unavailable();

let useContextValue = () =>
  switch (React.useContext(context)) {
  | Some(value) => value
  | None =>
    invalid_arg("router hooks must render inside a page of the router")
  };

let useRoute = () => {
  let { committed, search } = useContextValue();
  {
    location: committed.location,
    matches: committed.matches,
    status: Types.Navigation.Idle,
    pending: None,
    search,
    navigate,
    updateSearch,
    updateSearchWith,
    updateHash,
  };
};
let locationScope = (~committed: Types.Navigation.committed, ~children, ()) =>
  provider(
    React.Context.makeProps(
      ~value=
        Some({
          committed,
          search: parseSearch(committed.location.search),
        }),
      ~children,
      (),
    ),
  );

let useInvalidate = ((), _invalidation) => ();

let sameUrl = (location: Types.Navigation.location, destination) =>
  SearchKey.isCurrent(
    ~pathname=location.pathname,
    ~search=location.search,
    RouterRuntime.href(destination),
  );

let samePath = (location: Types.Navigation.location, destination) =>
  SearchKey.isActive(
    ~prefix=false,
    ~pathname=location.pathname,
    RouterRuntime.href(destination),
  );

let underPath = (location: Types.Navigation.location, destination) =>
  SearchKey.isActive(
    ~prefix=true,
    ~pathname=location.pathname,
    RouterRuntime.href(destination),
  );

let useBlocker = _shouldBlock => Unblocked;

let outlet = (~id, ~children, ()) =>
  HtmlOnly.enabled()
    ? children : Outlet.make(~key=id, Outlet.makeProps(~id, ~children, ()));

let suspense = (~fallback, ~children, ()) =>
  HtmlOnly.enabled()
    ? children : <React.Suspense fallback> children </React.Suspense>;

let errorBoundary = (~fallback, ~children, ()) =>
  HtmlOnly.enabled()
    ? children
    : ErrorBoundary.make(ErrorBoundary.makeProps(~fallback, ~children, ()));

module Link = {
  type attributes = {
    id: option(string),
    title: option(string),
    rel: option(string),
    ariaLabel: option(string),
    style: option(ReactDOM.Style.t),
    data: list((string, string)),
  };

  let attributes =
      (
        ~id=?,
        ~title=?,
        ~rel=?,
        ~ariaLabel=?,
        ~style=?,
        ~data=[],
        ~anchorRef as _: option(ReactDOM.domRef)=?,
        ~onClick as _: option(React.Event.Mouse.t => unit)=?,
        ~onMouseEnter as _: option(React.Event.Mouse.t => unit)=?,
        (),
      ) => {
    id,
    title,
    rel,
    ariaLabel,
    style,
    data,
  };

  let noAttributes = attributes();

  [@react.component]
  let make =
      (
        ~destination,
        ~className=?,
        ~target=?,
        ~download=?,
        ~isActive=false,
        ~id=?,
        ~title=?,
        ~rel=?,
        ~ariaLabel=?,
        ~style=?,
        ~data=[],
        ~anchorRef as _: option(ReactDOM.domRef)=?,
        ~attributes=noAttributes,
        ~onClick as _=?,
        ~onMouseEnter as _=?,
        ~history as _=?,
        ~revalidate as _=?,
        ~resetScroll as _=?,
        ~children,
      ) => {
    let either = (flat, fromAttributes) =>
      switch (flat) {
      | Some(_) => flat
      | None => fromAttributes
      };
    let id = either(id, attributes.id);
    let title = either(title, attributes.title);
    let rel = either(rel, attributes.rel);
    let ariaLabel = either(ariaLabel, attributes.ariaLabel);
    let style = either(style, attributes.style);
    let href = RouterRuntime.href(destination);
    let dataRouterPrefetch =
      switch (RouterRuntime.prefetchLevel(destination)) {
      | RouterRuntime.PrefetchLevel.Intent => None
      | level => Some(RouterRuntime.PrefetchLevel.toString(level))
      };
    let ariaCurrent = isActive ? Some("page") : None;
    let link =
      <a
        href
        ?className
        ?target
        ?download
        ?ariaCurrent
        ?id
        ?title
        ?rel
        ?ariaLabel
        ?style
        ?dataRouterPrefetch>
        children
      </a>;
    switch (
      List.filter(
        ((name, _)) => Types.validAttributeName(name),
        attributes.data @ data,
      )
    ) {
    | [] => link
    | data =>
      React.cloneElement(
        link,
        List.map(
          ((name, value)) => {
            let name = "data-" ++ name;
            React.JSX.String((name, name, value));
          },
          data,
        ),
      )
    };
  };
};
