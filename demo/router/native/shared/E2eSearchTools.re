[@react.client.component]
let make = () => {
  let { Routes_gen.navigate, _ } = Routes_gen.useRoute();
  let (search, updateSearch) = Routes_gen.E2eSearch.useSearch();
  let (result, setResult) = RR.useStateValue("");
  let (blocking, setBlocking) = RR.useStateValue(false);
  let blocker = Router.React.useBlocker(blocking);
  let%melange_only go = next =>
    navigate(Routes_gen.E2eSearch.destination(~search=next, ())) |> ignore;
  let%melange_only onPanel = _ =>
    go({
      ...search,
      panel: Some("p1"),
    });
  let%melange_only onView = _ =>
    go({
      ...search,
      view: Some("v2"),
    });
  let%melange_only append = (current: Routes_gen.E2eSearch.search) => {
    ...current,
    panel: Some(Option.value(current.panel, ~default="") ++ "x"),
  };
  let%melange_only onBatch = _ => {
    updateSearch(~history=Routes_gen.Navigation.Push, append) |> ignore;
    updateSearch(~history=Routes_gen.Navigation.Push, append) |> ignore;
  };
  let%melange_only show = promise =>
    promise
    |> Js.Promise.then_(next => {
         setResult(E2eTools.describe(next));
         Js.Promise.resolve();
       })
    |> ignore;
  let%melange_only view = (value, current: Routes_gen.E2eSearch.search) => {
    ...current,
    view: Some(value),
  };
  let%melange_only onUpdateView = _ =>
    show(
      updateSearch(~history=Routes_gen.Navigation.Push, _ =>
        view("v2", search)
      ),
    );
  let%melange_only onReplaceView = _ =>
    show(updateSearch(_ => view("v4", search)));
  let%melange_only onSetPanel = _ =>
    show(
      updateSearch(~history=Routes_gen.Navigation.Push, _ =>
        {
          ...search,
          panel: Some("s"),
        }
      ),
    );
  let%melange_only onMixed = _ => {
    updateSearch(~history=Routes_gen.Navigation.Push, append) |> ignore;
    show(updateSearch(~history=Routes_gen.Navigation.Push, view("v3")));
  };
  let%melange_only onMixedReverse = _ => {
    updateSearch(~history=Routes_gen.Navigation.Push, view("v3")) |> ignore;
    show(updateSearch(~history=Routes_gen.Navigation.Push, append));
  };
  <div className="flex flex-row gap-2">
    <span id="client-panel">
      {React.string(Option.value(search.panel, ~default="none"))}
    </span>
    <button id="navigate-panel" type_="button" onClick=onPanel>
      {React.string("Change the panel")}
    </button>
    <button id="navigate-view" type_="button" onClick=onView>
      {React.string("Change the view")}
    </button>
    <button id="batch-panel" type_="button" onClick=onBatch>
      {React.string("Append to the panel twice")}
    </button>
    <button id="update-view" type_="button" onClick=onUpdateView>
      {React.string("Update the view")}
    </button>
    <button id="replace-view" type_="button" onClick=onReplaceView>
      {React.string("Replace the view")}
    </button>
    <button id="set-panel" type_="button" onClick=onSetPanel>
      {React.string("Set the panel from this render")}
    </button>
    <button id="batch-mixed" type_="button" onClick=onMixed>
      {React.string("Append to the panel, then change the view")}
    </button>
    <button id="batch-mixed-reverse" type_="button" onClick=onMixedReverse>
      {React.string("Change the view, then append to the panel")}
    </button>
    <span id="search-result"> {React.string(result)} </span>
    <button
      id="search-block" type_="button" onClick={_ => setBlocking(!blocking)}>
      {React.string(blocking ? "Stop blocking" : "Block navigation")}
    </button>
    {switch (blocker) {
     | Router.React.Unblocked =>
       <span id="search-blocker"> {React.string("unblocked")} </span>
     | Router.React.Blocked({ target, proceed, _ }) =>
       <span id="search-blocker">
         {React.string("blocked " ++ target)}
         <button id="search-proceed" type_="button" onClick={_ => proceed()}>
           {React.string("Leave")}
         </button>
       </span>
     }}
  </div>;
};
