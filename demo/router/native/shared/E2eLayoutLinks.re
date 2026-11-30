[@react.client.component]
let make = () => {
  let { Routes_gen.location, pending, _ } = Routes_gen.useRoute();
  let className = (name, matches, destination) =>
    switch (pending) {
    | Some(pending) when matches(pending, destination) =>
      name ++ " link-pending"
    | Some(_)
    | None => name
    };
  let checks = Routes_gen.E2e.destination();
  let long = Routes_gen.E2eLong.destination();
  <nav className="flex flex-row gap-2">
    <Routes_gen.E2e
      className={className("layout-e2e", Router.React.sameUrl, checks)}
      isActive={Router.React.sameUrl(location, checks)}>
      {React.string("Checks")}
    </Routes_gen.E2e>
    <Routes_gen.E2eLong
      className={className("layout-long", Router.React.sameUrl, long)}
      isActive={Router.React.sameUrl(location, long)}>
      {React.string("Long page")}
    </Routes_gen.E2eLong>
    <Router.React.Link
      destination=checks
      className={className(
        "layout-e2e-subtree",
        Router.React.underPath,
        checks,
      )}
      isActive={Router.React.underPath(location, checks)}>
      {React.string("All checks")}
    </Router.React.Link>
  </nav>;
};
