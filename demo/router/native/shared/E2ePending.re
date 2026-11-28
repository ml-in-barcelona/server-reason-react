[@react.client.component]
let make = () => {
  let pending = Router.React.useIsPending(Routes.E2eSlow.destination());
  let active =
    Router.React.useIsActive(
      ~activeWhen=Router.React.Subtree,
      Routes.E2e.destination(),
    );
  let (clicks, setClicks) = RR.useStateValue(0);
  let (_, updateSearch) = Routes.useSearch();
  let%melange_only onSearch = _ =>
    updateSearch({ Routes.text: Some("pending") }) |> ignore;
  <div className="flex flex-row gap-2">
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
