type navigationResult = RouterTypes.Navigation.Result.t;
type navigate =
  (
    ~history: RouterTypes.Navigation.historyAction=?,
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
    ~history: RouterTypes.Navigation.historyAction=?,
    unit
  ) =>
  Js.Promise.t(navigationResult);
type updateSearchWith =
  (
    ~owned: list(string),
    ~shallow: list(string)=?,
    ~history: RouterTypes.Navigation.historyAction=?,
    list((string, list(string))) => list((string, list(string)))
  ) =>
  Js.Promise.t(navigationResult);
type updateHash =
  (~hash: string, ~history: RouterTypes.Navigation.historyAction=?, unit) =>
  navigationResult;

type navigationErrorRecovery =
  | StayOnPage
  | FullLoad;

type navigationError = {
  target: string,
  message: string,
  recovery: navigationErrorRecovery,
};

type blocker =
  | Unblocked
  | Blocked({
      target: string,
      action: RouterTypes.Navigation.historyAction,
      proceed: unit => unit,
      cancel: unit => unit,
    });

type invalidation =
  | All
  | Prefix(RouterRuntime.destination);

type route = {
  location: RouterTypes.Navigation.location,
  matches: list(RouterTypes.Navigation.matched),
  status: RouterTypes.Navigation.status,
  pending: option(RouterTypes.Navigation.location),
  search: list((string, list(string))),
  navigate,
  updateSearch,
  updateSearchWith,
  updateHash,
};

type contextValue = {
  committed: RouterTypes.Navigation.committed,
  search: list((string, list(string))),
};

let parseSearch = search =>
  switch (RouterQuery.parse(search)) {
  | Ok(values) => values
  | Error(_) => []
  };

let context: React.Context.t(option(contextValue)) =
  React.createContext(None);
let provider = React.Context.provider(context);

module Provider = {
  [@react.component]
  let make =
      (
        ~initial,
        ~protocolVersion as _=1,
        ~registryFingerprint as _,
        ~basePath as _,
        ~pageCacheCapacity as _=30,
        ~pageCacheMaxAge as _=0.0,
        ~routes as _: array(string)=[||],
        ~interceptLinks as _=true,
        ~viewTransitions as _=false,
        ~onNavigationError as _: option(navigationError => unit)=?,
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
  | None => invalid_arg("router hooks require an ancestor Router.Provider")
  };

let useRoute = () => {
  let { committed, search } = useContextValue();
  {
    location: committed.location,
    matches: committed.matches,
    status: RouterTypes.Navigation.Idle,
    pending: None,
    search,
    navigate,
    updateSearch,
    updateSearchWith,
    updateHash,
  };
};
let locationScope =
    (~committed: RouterTypes.Navigation.committed, ~children, ()) =>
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

let sameUrl = (location: RouterTypes.Navigation.location, destination) =>
  RouterSearchKey.isCurrent(
    ~pathname=location.pathname,
    ~search=location.search,
    RouterRuntime.href(destination),
  );

let samePath = (location: RouterTypes.Navigation.location, destination) =>
  RouterSearchKey.isActive(
    ~prefix=false,
    ~pathname=location.pathname,
    RouterRuntime.href(destination),
  );

let underPath = (location: RouterTypes.Navigation.location, destination) =>
  RouterSearchKey.isActive(
    ~prefix=true,
    ~pathname=location.pathname,
    RouterRuntime.href(destination),
  );

let useBlocker = _shouldBlock => Unblocked;

let outlet = (~owner, ~children, ()) =>
  RouterOutlet.make(
    ~key=owner,
    RouterOutlet.makeProps(~owner, ~children, ()),
  );

let suspense = (~fallback, ~children, ()) =>
  <React.Suspense fallback> children </React.Suspense>;

let errorBoundary = (~fallback, ~children, ()) =>
  RouterErrorBoundary.make(
    RouterErrorBoundary.makeProps(~fallback, ~children, ()),
  );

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
        ((name, _)) => RouterTypes.validAttributeName(name),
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
