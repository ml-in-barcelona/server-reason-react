[@react.client.component]
let make = () => {
  let { Routes_gen.route, search: { text }, navigate, _ } =
    Routes_gen.useRoute();
  let routerText = text |> Option.value(~default="");
  let (text, setText) = RR.useStateValue(routerText);
  let (_, startSearching) = React.useTransition();

  React.useEffect1(
    () => {
      setText(routerText);
      None;
    },
    [|routerText|],
  );

  let%melange_only installNavigation = onNavigate => {
    let install: (string => unit, unit) => unit = [%mel.raw
      {js|(onNavigate) => {
        const handler = (event) => {
          if (event.defaultPrevented || event.button !== 0 || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
          const anchor = event.target.closest && event.target.closest("a[href]");
          if (!anchor || anchor.hasAttribute("download") || (anchor.target && anchor.target !== "_self")) return;
          const url = new URL(anchor.href, window.location.href);
          if (url.origin !== window.location.origin || (url.pathname !== "/demo/hacker-news" && !url.pathname.startsWith("/demo/hacker-news/"))) return;
          event.preventDefault();
          onNavigate(url.pathname + url.search + url.hash);
        };
        document.addEventListener("click", handler);
        return () => document.removeEventListener("click", handler);
      }|js}
    ];
    Some(install(onNavigate));
  };

  React.useEffect(() =>
    installNavigation(href => {
      navigate(Routes_gen.unsafeDestination(href)) |> ignore
    })
  );

  let%melange_only toggleTheme = () => {
    let run: unit => unit = [%mel.raw
      {js|() => {
        const root = document.documentElement;
        const next = root.dataset.hnTheme === "dark" ? "light" : "dark";
        root.dataset.hnTheme = next;
        try { localStorage.setItem("hn-theme", next); } catch (_) {}
      }|js}
    ];
    run();
  };

  let%melange_only onChange = event =>
    setText(React.Event.Form.target(event)##value);

  let%melange_only onSubmit = event => {
    React.Event.Form.preventDefault(event);
    let search = { Routes_gen.text: text == "" ? None : Some(text) };
    let destination =
      switch (route) {
      | Some(Routes_gen.New) => Routes_gen.New.destination(~search, ())
      | Some(Routes_gen.Best) => Routes_gen.Best.destination(~search, ())
      | Some(Routes_gen.Ask) => Routes_gen.Ask.destination(~search, ())
      | Some(Routes_gen.Show) => Routes_gen.Show.destination(~search, ())
      | Some(Routes_gen.Jobs) => Routes_gen.Jobs.destination(~search, ())
      | Some(Routes_gen.Top)
      | Some(Routes_gen.Story(_))
      | None => Routes_gen.Top.destination(~search, ())
      };
    startSearching(() => navigate(destination) |> ignore);
  };

  <header className="hn-header">
    <div className="hn-header-inner">
      <Routes_gen.Top className="hn-brand">
        <span className="hn-brand-label"> {React.string("HN in RSC")} </span>
        <span className="hn-brand-subtitle">
          {React.string("server-reason-react")}
        </span>
      </Routes_gen.Top>
      <nav className="hn-nav" ariaLabel="Hacker News feeds">
        <Routes_gen.Top
          className="hn-nav-link" isActive={route == Some(Routes_gen.Top)}>
          {React.string("top.md")}
        </Routes_gen.Top>
        <Routes_gen.New
          className="hn-nav-link" isActive={route == Some(Routes_gen.New)}>
          {React.string("new.md")}
        </Routes_gen.New>
        <Routes_gen.Best
          className="hn-nav-link" isActive={route == Some(Routes_gen.Best)}>
          {React.string("best.md")}
        </Routes_gen.Best>
        <Routes_gen.Ask
          className="hn-nav-link" isActive={route == Some(Routes_gen.Ask)}>
          {React.string("ask.md")}
        </Routes_gen.Ask>
        <Routes_gen.Show
          className="hn-nav-link" isActive={route == Some(Routes_gen.Show)}>
          {React.string("show.md")}
        </Routes_gen.Show>
        <Routes_gen.Jobs
          className="hn-nav-link" isActive={route == Some(Routes_gen.Jobs)}>
          {React.string("jobs.md")}
        </Routes_gen.Jobs>
      </nav>
      <div className="hn-tools">
        <form className="hn-search" role="search" onSubmit>
          <label className="sr-only" htmlFor="hn-search-input">
            {React.string("Search Hacker News")}
          </label>
          <span className="hn-search-icon" ariaHidden=true />
          <input
            id="hn-search-input"
            type_="search"
            placeholder="search stories..."
            value=text
            onChange
          />
        </form>
        <button
          type_="button"
          className="hn-theme-toggle"
          ariaLabel="Toggle color theme"
          onClick={_ => toggleTheme()}>
          <span className="hn-theme-light" ariaHidden=true />
          <span className="hn-theme-dark" ariaHidden=true />
        </button>
      </div>
    </div>
  </header>;
};
