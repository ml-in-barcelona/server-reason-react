[@react.client.component]
let make = () => {
  let { Router.location, pending, updateSearch, _ } = Router.useRoute();
  let slow = Router.E2eSlow.destination();
  let pending =
    Option.fold(
      ~none=false,
      ~some=pending => RouterReact.samePath(pending, slow),
      pending,
    );
  let checks = Router.E2e.destination();
  let active = RouterReact.underPath(location, checks);
  let (clicks, setClicks) = RR.useStateValue(0);
  let%melange_only onSearch = _ =>
    updateSearch(_ => { Router.text: Some("pending") }) |> ignore;
  <div className="flex flex-row gap-2">
    <Router.E2e
      className="link-self" isActive={RouterReact.sameUrl(location, checks)}>
      {React.string("This page")}
    </Router.E2e>
    <Router.E2eSlow
      className={pending ? "link-slow link-pending" : "link-slow"}
      isActive={RouterReact.sameUrl(location, slow)}>
      {React.string("Slow page")}
    </Router.E2eSlow>
    <span id="slow-pending">
      {React.string(pending ? "pending" : "idle")}
    </span>
    <span id="checks-active">
      {React.string(active ? "active" : "inactive")}
    </span>
    <button
      id="pending-click" type_="button" onClick={_ => setClicks(clicks + 1)}>
      {React.string("Clicked " ++ string_of_int(clicks))}
    </button>
    <button id="pending-search" type_="button" onClick=onSearch>
      {React.string("Update the search")}
    </button>
  </div>;
};
