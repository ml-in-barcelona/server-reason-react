let useDebouncedCallback = (~delay, callback) => {
  let latest = React.useRef(callback);
  latest.current = callback;
  let pending = React.useRef(None);
  let%melange_only take = () => {
    let waiting = pending.current;
    pending.current = None;
    Option.iter(((timer, _, _)) => Js.Global.clearTimeout(timer), waiting);
    waiting;
  };
  let%melange_only run = ((_, value, settle)) =>
    latest.current(value)
    |> Js.Promise.then_(() => {
         settle();
         Js.Promise.resolve();
       });
  let%melange_only flush = () =>
    switch (take()) {
    | Some(waiting) => run(waiting)
    | None => Js.Promise.resolve()
    };
  let%melange_only schedule = value => {
    Option.iter(((_, _, settle)) => settle(), take());
    Js.Promise.make((~resolve, ~reject as _) => {
      let done_ = ();
      let settle = () => resolve(. done_);
      let timer =
        Js.Global.setTimeout(
          ~f=() => Option.iter(waiting => run(waiting) |> ignore, take()),
          delay,
        );
      pending.current = Some((timer, value, settle));
    });
  };
  React.useEffect0(() =>
    Some(() => Option.iter(((_, _, settle)) => settle(), take()))
  );
  (schedule, flush);
};

[@react.client.component]
let make = () => {
  let { Routes_gen.search: { text }, updateSearch, _ } =
    Routes_gen.useRoute();
  let routerText = text |> Option.value(~default="");
  let (text, setText) =
    React.Experimental.useOptimistic(routerText, (_current, next) => next);
  let (isSearching, startSearching) = React.Experimental.useTransitionAsync();

  let%melange_only search = value =>
    updateSearch(_ => { Routes_gen.text: value == "" ? None : Some(value) })
    |> Js.Promise.then_(_ => Js.Promise.resolve());
  let (searchLater, flushSearch) = useDebouncedCallback(~delay=300, search);

  let%melange_only onSubmit = event => {
    React.Event.Form.preventDefault(event);
    startSearching(flushSearch) |> ignore;
  };

  let%melange_only onChange = event => {
    let target = React.Event.Form.target(event);
    let nextText = target##value;
    startSearching(() => {
      setText(nextText);
      searchLater(nextText);
    })
    |> ignore;
  };

  <form className="search" role="search" onSubmit>
    <label className="offscreen mr-4" htmlFor="sidebar-search-input">
      <Text> "Search for a note by title" </Text>
    </label>
    <InputText
      id="sidebar-search-input"
      placeholder="Search"
      value=text
      onChange
    />
    <Spinner active=isSearching label="Filtering notes" />
  </form>;
};
