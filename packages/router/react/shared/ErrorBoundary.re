[@react.client.component]
let make = (~fallback: React.element, ~children: React.element) =>
  Catch.make(~fallback, ~children);
