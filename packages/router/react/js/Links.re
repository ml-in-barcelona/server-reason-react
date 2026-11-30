type event;
type anchor;

[@mel.get] external defaultPrevented: event => bool = "defaultPrevented";
[@mel.get] external button: event => int = "button";
[@mel.get] external altKey: event => bool = "altKey";
[@mel.get] external ctrlKey: event => bool = "ctrlKey";
[@mel.get] external metaKey: event => bool = "metaKey";
[@mel.get] external shiftKey: event => bool = "shiftKey";
[@mel.send] [@mel.return nullable]
external getAttribute: (anchor, string) => option(string) = "getAttribute";
[@mel.send] external hasAttribute: (anchor, string) => bool = "hasAttribute";

let anchorOf: event => Js.Nullable.t(anchor) = [%mel.raw
  {|(event) => {
  const target = event.target;
  return target && typeof target.closest === "function" ? target.closest("a[href]") : null;
}|}
];

let plainClick = event =>
  !defaultPrevented(event)
  && button(event) == 0
  && !altKey(event)
  && !ctrlKey(event)
  && !metaKey(event)
  && !shiftKey(event);

let anchorUrl = (~basePath, ~page: Location.page, anchor) =>
  if (!hasAttribute(anchor, "download")
      && !hasAttribute(anchor, "data-router-reload")
      && (
        switch (getAttribute(anchor, "target")) {
        | None
        | Some("")
        | Some("_self") => true
        | Some(_) => false
        }
      )) {
    switch (getAttribute(anchor, "href")) {
    | Some(href) =>
      switch (
        Location.routerUrl(~basePath, ~page, href),
        Location.parse(~base=page.href, href),
      ) {
      | (Some(url), Some(parsed)) =>
        let samePage =
          String.equal(Webapi.Url.pathname(parsed), page.pathname)
          && String.equal(Webapi.Url.search(parsed), page.search);
        samePage && !String.equal(Webapi.Url.hash(parsed), "")
          ? None : Some(url);
      | _ => None
      }
    | None => None
    };
  } else {
    None;
  };

let clickedUrl = (~basePath, ~page, event) =>
  switch (plainClick(event), Js.Nullable.toOption(anchorOf(event))) {
  | (true, Some(anchor)) => anchorUrl(~basePath, ~page, anchor)
  | _ => None
  };

let eventAnchor = event => Js.Nullable.toOption(anchorOf(event));
