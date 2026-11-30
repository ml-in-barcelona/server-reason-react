[@react.client.component]
let make = () => {
  let { Routes_gen.location, pending, updateSearch, _ } =
    Routes_gen.useRoute();
  let slow = Routes_gen.E2eSlow.destination();
  let pending =
    Option.fold(
      ~none=false,
      ~some=pending => Router.React.samePath(pending, slow),
      pending,
    );
  let checks = Routes_gen.E2e.destination();
  let active = Router.React.underPath(location, checks);
  let (clicks, setClicks) = RR.useStateValue(0);
  let%melange_only onSearch = _ =>
    updateSearch(_ => { Routes_gen.text: Some("pending") }) |> ignore;
  <div className="flex flex-row gap-2">
    <Routes_gen.E2e
      className="link-self" isActive={Router.React.sameUrl(location, checks)}>
      {React.string("This page")}
    </Routes_gen.E2e>
    <Routes_gen.E2eSlow
      className={pending ? "link-slow link-pending" : "link-slow"}
      isActive={Router.React.sameUrl(location, slow)}>
      {React.string("Slow page")}
    </Routes_gen.E2eSlow>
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
