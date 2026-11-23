type navigationResult = RouterRuntime.Navigation.Result.t;
type navigate =
  (
    ~history: RouterRuntime.Navigation.historyAction=?,
    ~revalidate: bool=?,
    ~resetScroll: bool=?,
    RouterRuntime.destination
  ) =>
  Js.Promise.t(navigationResult);
/** Sets the values of the [owned] names. When every changed name is in
    [shallow] (default [[]]), it commits the URL without a request;
    otherwise it navigates to the new URL like [navigate], keeping the scroll
    position. An update while an earlier one waits for the server starts from
    the waiting values and replaces that navigation. */
type updateSearch =
  (
    ~owned: list(string),
    ~values: list((string, list(string))),
    ~shallow: list(string)=?,
    ~history: RouterRuntime.Navigation.historyAction=?,
    unit
  ) =>
  Js.Promise.t(navigationResult);
/** Updates the search from its latest value: the function receives every
    current name with its values, including updates made earlier in the same
    task, and returns the values of the [owned] names. [shallow] as for
    [updateSearch]. */
type updateSearchWith =
  (
    ~owned: list(string),
    ~shallow: list(string)=?,
    ~history: RouterRuntime.Navigation.historyAction=?,
    list((string, list(string))) => list((string, list(string)))
  ) =>
  Js.Promise.t(navigationResult);
type updateHash =
  (~hash: string, ~history: RouterRuntime.Navigation.historyAction=?, unit) =>
  navigationResult;

/** How the router recovered from a failed client navigation. */
type navigationErrorRecovery =
  | StayOnPage
  | DocumentLoad;

/** A failed client navigation: the URL it targeted and why it failed. */
type navigationError = {
  target: string,
  message: string,
  recovery: navigationErrorRecovery,
};

/** A navigation held by [useBlocker]. [proceed] resumes it; [cancel] drops it
    and its [navigate] promise resolves to [Canceled]. */
type blocker =
  | Unblocked
  | Blocked({
      target: string,
      action: RouterRuntime.Navigation.historyAction,
      proceed: unit => unit,
      cancel: unit => unit,
    });

/** Which cached navigation responses [useInvalidate] drops: every entry, or
    the entries whose path is the destination's path or below it. */
type invalidation =
  | All
  | Prefix(RouterRuntime.destination);

/** Router settings that only the browser uses. Wrap the element given to
    [hydrateRoot] or [createRoot] with it. [onNavigationError] receives every
    failed client navigation. [requestHeaders] is called when each navigation
    or prefetch request starts, and the request adds the headers it returns,
    so loaders can see client state, such as which queries the browser
    already has; [Accept] and [Router-*] headers keep the router's values.
    When it raises, the request fails. The headers are hints, not part of
    any cache's identity (see the router guide). It
    holds no router state: router hooks work in the pages, not next to [App]
    in the client entry. On the server it returns [children]. */
module Provider: {
  [@react.component]
  let make:
    (
      ~onNavigationError: navigationError => unit=?,
      ~requestHeaders: unit => list((string, string))=?,
      ~children: React.element,
      unit
    ) =>
    React.element;
};

/** The router state around the page. The router's own root renders it in
    every document; applications do not. */
module Root: {
  [@react.component]
  let make:
    (
      ~initial: RouterRuntime.Navigation.committed,
      ~protocolVersion: int=?,
      ~registryFingerprint: string,
      ~basePath: string,
      ~pageCacheCapacity: int=?,
      ~pageCacheMaxAge: float=?,
      ~routes: array(string)=?,
      ~interceptLinks: bool=?,
      ~viewTransitions: bool=?,
      ~metadata: React.element,
      ~children: React.element,
      unit
    ) =>
    React.element;
};

/** The router state. [location] and [matches] are those of the committed
    page; [matches] lists every active route, outermost first: the index
    route of each scope above the matched route, then the matched route.
    [pending] is the
    target of the content navigation in flight, until its page is on screen,
    and is always [None] on the server. [search] holds every name of the
    committed search with its values. The functions keep their identity for
    the provider's lifetime. */
type route = {
  location: RouterRuntime.Navigation.location,
  matches: list(RouterRuntime.Navigation.matched),
  status: RouterRuntime.Navigation.status,
  pending: option(RouterRuntime.Navigation.location),
  search: list((string, list(string))),
  navigate,
  updateSearch,
  updateSearchWith,
  updateHash,
};

let useRoute: unit => route;

/** True when the location has the destination's path and search. The
    search may be in any order, and a space may be [+] or [%20]. The hash is
    ignored. Apply it to [location] for the committed page or to [pending]
    for the navigation in flight. */
let sameUrl:
  (RouterRuntime.Navigation.location, RouterRuntime.destination) => bool;

/** True when the location has the destination's path, with any search. */
let samePath:
  (RouterRuntime.Navigation.location, RouterRuntime.destination) => bool;

/** True when the location's path is the destination's path or below it, by
    whole decoded segments. */
let underPath:
  (RouterRuntime.Navigation.location, RouterRuntime.destination) => bool;

/** Gives components rendered on the server the committed location, which
    [useRoute] returns there. The server wraps each routed element with it.
    In the browser it returns [children]. */
let locationScope:
  (
    ~committed: RouterRuntime.Navigation.committed,
    ~children: React.element,
    unit
  ) =>
  React.element;

/** Drops cached navigation responses. Call it after a change on the server
    that cached pages do not show. */
let useInvalidate: (unit, invalidation) => unit;

/** While the argument is true, [navigate], [Link], intercepted clicks, and
    Back or Forward to other content wait for [proceed] or [cancel]. */
let useBlocker: bool => blocker;
let outlet: (~id: string, ~children: React.element, unit) => React.element;
let suspense:
  (~fallback: React.element, ~children: React.element, unit) => React.element;

/** Renders [children], or [fallback] once rendering [children] in the
    browser throws. It shows [children] again after the next content
    navigation commits. Generated routes wrap each scope that declares
    [~error] with it. */
let errorBoundary:
  (~fallback: React.element, ~children: React.element, unit) => React.element;

module Link: {
  /** Anchor attributes for a generated route link, whose labelled arguments
      are its path parameters. [data] entries render as [data-<name>]. */
  type attributes;

  let attributes:
    (
      ~id: string=?,
      ~title: string=?,
      ~rel: string=?,
      ~ariaLabel: string=?,
      ~style: ReactDOM.Style.t=?,
      ~data: list((string, string))=?,
      ~anchorRef: ReactDOM.domRef=?,
      ~onClick: React.Event.Mouse.t => unit=?,
      ~onMouseEnter: React.Event.Mouse.t => unit=?,
      unit
    ) =>
    attributes;

  /** An anchor to [destination]. With [~isActive=true] it renders
      [aria-current="page"]; the router never sets it. */
  [@react.component]
  let make:
    (
      ~destination: RouterRuntime.destination,
      ~className: string=?,
      ~target: string=?,
      ~download: string=?,
      ~isActive: bool=?,
      ~id: string=?,
      ~title: string=?,
      ~rel: string=?,
      ~ariaLabel: string=?,
      ~style: ReactDOM.Style.t=?,
      ~data: list((string, string))=?,
      ~anchorRef: ReactDOM.domRef=?,
      ~attributes: attributes=?,
      ~onClick: React.Event.Mouse.t => unit=?,
      ~onMouseEnter: React.Event.Mouse.t => unit=?,
      ~history: RouterRuntime.Navigation.historyAction=?,
      ~revalidate: bool=?,
      ~resetScroll: bool=?,
      ~children: React.element,
      unit
    ) =>
    React.element;
};
