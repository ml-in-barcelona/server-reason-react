[@react.client.component]
let make = (~children: React.element) => {
  let (search, _) = Routes.useSearch();
  <Routes.NewNote search className=Theme.button> children </Routes.NewNote>;
};
