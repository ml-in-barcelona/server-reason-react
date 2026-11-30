[@react.client.component]
let make = (~search: Routes_gen.Inspector.search) =>
  <span> {React.string(search.target)} </span>;
