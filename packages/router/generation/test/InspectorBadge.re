[@react.client.component]
let make = (~search: Routes.Inspector.search) =>
  <span> {React.string(search.target)} </span>;
