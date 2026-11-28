[@react.client.component]
let make = () => {
  let { Router.location, pending, _ } = Router.useRoute();
  let className = (name, matches, destination) =>
    switch (pending) {
    | Some(pending) when matches(pending, destination) =>
      name ++ " link-pending"
    | Some(_)
    | None => name
    };
  let checks = Router.E2e.destination();
  let long = Router.E2eLong.destination();
  <nav className="flex flex-row gap-2">
    <Router.E2e
      className={className("layout-e2e", RouterReact.sameUrl, checks)}
      isActive={RouterReact.sameUrl(location, checks)}>
      {React.string("Checks")}
    </Router.E2e>
    <Router.E2eLong
      className={className("layout-long", RouterReact.sameUrl, long)}
      isActive={RouterReact.sameUrl(location, long)}>
      {React.string("Long page")}
    </Router.E2eLong>
    <RouterReact.Link
      destination=checks
      className={className(
        "layout-e2e-subtree",
        RouterReact.underPath,
        checks,
      )}
      isActive={RouterReact.underPath(location, checks)}>
      {React.string("All checks")}
    </RouterReact.Link>
  </nav>;
};
