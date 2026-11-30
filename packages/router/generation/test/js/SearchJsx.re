let recordHref =
  Routes_gen.Inspector.href(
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
  Routes_gen.Inspector.href(
    ~search=Routes_gen.Inspector.search(~target="a b", ~input="x", ()),
    (),
  );

let record =
  Routes_gen.Inspector.search(~target="t", ~input="i", ~hash=["a", "b"], ());

let roundTrip =
  Routes_gen.Inspector.search_of_rsc(
    Routes_gen.Inspector.search_to_rsc(record),
  )
  == record;

let elements = [
  <Routes_gen.Inspector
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
  </Routes_gen.Inspector>,
  <Routes_gen.Inspector
    target="_blank" search={Routes_gen.Inspector.search(~target="x", ())}>
    {React.string("constructor")}
  </Routes_gen.Inspector>,
];

module SupportSearch = {
  [@react.component]
  let make = (~onSearch) => {
    let (search, updateSearch) = Routes_gen.Support.useSearch();
    onSearch(search, updateSearch);
    React.null;
  };
};

let renderSupportSearch = onSearch =>
  ReactDOMServer.renderToString(<SupportSearch onSearch />);
