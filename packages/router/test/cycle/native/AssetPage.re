[@react.component]
let make = (~parts: list(string), ~search as _) => {
  React.string(Routes_gen.Asset.href(~parts, ()));
};
