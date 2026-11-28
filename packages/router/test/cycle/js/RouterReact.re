type navigationResult = RouterRuntime.Navigation.Result.t;
type navigate =
  (
    ~history: RouterRuntime.Navigation.historyAction=?,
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
    ~history: RouterRuntime.Navigation.historyAction=?,
    unit
  ) =>
  Js.Promise.t(navigationResult);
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

type blocker =
  | Unblocked
  | Blocked({
      target: string,
      action: RouterRuntime.Navigation.historyAction,
      proceed: unit => unit,
      cancel: unit => unit,
    });

type invalidation =
  | All
  | Prefix(RouterRuntime.destination);

module Link = {
  type attributes = unit;
  let makeProps =
      (
        ~destination as _,
        ~attributes as _: option(attributes)=?,
        ~className as _=?,
        ~target as _=?,
        ~download as _=?,
        ~isActive as _=?,
        ~history as _=?,
        ~revalidate as _=?,
        ~resetScroll as _=?,
        ~children,
        (),
      ) => children;
  let make = children => children;
};
let navigate: navigate =
    (~history as _=?, ~revalidate as _=?, ~resetScroll as _=?, _destination) =>
  assert(false);
let searchValues: ref(list((string, list(string)))) = ref([]);
let searchUpdates:
  ref(list((list(string), list((string, list(string)))))) =
  ref([]);
let searchShallow: ref(list(list(string))) = ref([]);
let updateSearch: updateSearch =
    (~owned, ~values, ~shallow=[], ~history as _=?, ()) => {
  searchUpdates := [(owned, values), ...searchUpdates^];
  searchShallow := [shallow, ...searchShallow^];
  Js.Promise.resolve(RouterRuntime.Navigation.Result.Canceled);
};
let updateSearchWith: updateSearchWith =
    (~owned, ~shallow=[], ~history as _=?, update) => {
  let values = update(searchValues^);
  searchUpdates := [(owned, values), ...searchUpdates^];
  searchShallow := [shallow, ...searchShallow^];
  searchValues :=
    RouterEngine.SearchValues.update(~owned, ~values, searchValues^);
  Js.Promise.resolve(RouterRuntime.Navigation.Result.Canceled);
};
let updateHash: updateHash = (~hash as _, ~history as _=?, ()) =>
  assert(false);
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
let matches: ref(list(RouterRuntime.Navigation.matched)) = ref([]);
let useRoute = () => {
  location: {
    pathname: "/",
    search: "",
    hash: "",
    key: "test",
  },
  matches: matches^,
  status: RouterRuntime.Navigation.Idle,
  pending: None,
  search: searchValues^,
  navigate,
  updateSearch,
  updateSearchWith,
  updateHash,
};
let useBlocker = _shouldBlock => Unblocked;
let useInvalidate = ((), _invalidation) => ();
