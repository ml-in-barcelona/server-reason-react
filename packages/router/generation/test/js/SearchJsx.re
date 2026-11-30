let recordHref =
  Routes.Inspector.href(
    ~search={
      target: "x",
      error: Some("e"),
      input: "all",
      hash: ["a"],
      value: None,
      pattern: None,
    },
    (),
  );

let constructorHref =
  Routes.Inspector.href(
    ~search=Routes.Inspector.search(~target="a b", ~input="x", ()),
    (),
  );

let record =
  Routes.Inspector.search(~target="t", ~input="i", ~hash=["a", "b"], ());

let roundTrip =
  Routes.Inspector.search_of_rsc(Routes.Inspector.search_to_rsc(record))
  == record;

let elements = [
  <Routes.Inspector
    target="_blank"
    search={
      target: "x",
      error: None,
      input: "all",
      hash: [],
      value: None,
      pattern: None,
    }>
    {React.string("record")}
  </Routes.Inspector>,
  <Routes.Inspector
    target="_blank" search={Routes.Inspector.search(~target="x", ())}>
    {React.string("constructor")}
  </Routes.Inspector>,
];

module SupportSearch = {
  [@react.component]
  let make = (~onSearch) => {
    let (search, updateSearch) = Routes.Support.useSearch();
    onSearch(search, updateSearch);
    React.null;
  };
};

let renderSupportSearch = onSearch =>
  ReactDOMServer.renderToString(<SupportSearch onSearch />);

module SupportUpdate = {
  [@react.component]
  let make = (~onUpdate) => {
    onUpdate(Routes.Support.useUpdateSearch());
    React.null;
  };
};

let renderSupportUpdate = onUpdate =>
  ReactDOMServer.renderToString(<SupportUpdate onUpdate />);
