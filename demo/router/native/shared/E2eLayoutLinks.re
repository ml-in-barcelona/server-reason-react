[@react.client.component]
let make = () => {
  let { Routes.location, pending, _ } = Routes.useRoute();
  let className = (name, matches, destination) =>
    switch (pending) {
    | Some(pending) when matches(pending, destination) =>
      name ++ " link-pending"
    | Some(_)
    | None => name
    };
  let checks = Routes.E2e.destination();
  let long = Routes.E2eLong.destination();
  <nav className="flex flex-row gap-2">
    <Routes.E2e
      className={className("layout-e2e", Router.React.sameUrl, checks)}
      isActive={Router.React.sameUrl(location, checks)}>
      {React.string("Checks")}
    </Routes.E2e>
    <Routes.E2eLong
      className={className("layout-long", Router.React.sameUrl, long)}
      isActive={Router.React.sameUrl(location, long)}>
      {React.string("Long page")}
    </Routes.E2eLong>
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
