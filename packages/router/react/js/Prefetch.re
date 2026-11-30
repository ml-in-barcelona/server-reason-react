module Level = RouterRuntime.PrefetchLevel;

type request = {
  url: string,
  trigger: Level.t,
};

type t = {
  limit: int,
  mutable inFlight: list(string),
  mutable queued: list(request),
  mutable refused: list((string, Level.t)),
};

let refusedLimit = 200;

let make = (~limit) => {
  limit,
  inFlight: [],
  queued: [],
  refused: [],
};

let attribute = "data-router-prefetch";

let levelOfAttribute = value =>
  switch (Option.bind(value, Level.fromString)) {
  | Some(level) => level
  | None => Level.Intent
  };

let rec take = (count, values) =>
  switch (values) {
  | [value, ...values] when count > 0 => [value, ...take(count - 1, values)]
  | _ => []
  };

let refuse = (state, ~url, level) =>
  state.refused =
    take(
      refusedLimit,
      [(url, level), ...List.remove_assoc(url, state.refused)],
    );

let allowed = (state, ~url, ~level, ~trigger) => {
  let level =
    switch (List.assoc_opt(url, state.refused)) {
    | Some(refused) when Level.compare(refused, level) < 0 => refused
    | Some(_)
    | None => level
    };
  Level.compare(trigger, level) <= 0
  && !List.mem(url, state.inFlight)
  && !List.exists(request => String.equal(request.url, url), state.queued);
};

let rec pump = (state, ~run) =>
  switch (state.queued) {
  | [request, ...rest] when List.length(state.inFlight) < state.limit =>
    state.queued = rest;
    start(state, ~run, request);
  | _ => ()
  }
and start = (state, ~run, request) => {
  state.inFlight = [request.url, ...state.inFlight];
  run(
    request,
    () => {
      state.inFlight = List.filter(url => url != request.url, state.inFlight);
      pump(state, ~run);
    },
  );
};

let request = (state, ~run, ~url, ~level, ~trigger) =>
  if (allowed(state, ~url, ~level, ~trigger)) {
    if (List.length(state.inFlight) < state.limit) {
      start(
        state,
        ~run,
        {
          url,
          trigger,
        },
      );
    } else {
      state.queued =
        trigger == Level.Intent
          ? [
            {
              url,
              trigger,
            },
            ...state.queued,
          ]
          : state.queued
            @ [
              {
                url,
                trigger,
              },
            ];
    };
  };

let clear = state => state.queued = [];

let prefetchTarget = (~basePath, ~page, anchor) =>
  Option.map(
    url => (url, levelOfAttribute(Links.getAttribute(anchor, attribute))),
    Links.anchorUrl(~basePath, ~page, anchor),
  );

type observer;

let observeAnchors: (Links.anchor => unit) => Js.Nullable.t(observer) = [%mel.raw
  {|(visible) => {
  if (typeof IntersectionObserver !== "function") return null;
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        observer.unobserve(entry.target);
        visible(entry.target);
      }
    }
  }, { rootMargin: "200px" });
  return observer;
}|}
];
[@mel.send] external observe: (observer, Links.anchor) => unit = "observe";
[@mel.send] external disconnect: observer => unit = "disconnect";

let anchorsWithLevels: array(string) => array(Links.anchor) = [%mel.raw
  {|(levels) => Array.from(document.querySelectorAll(levels.map((level) => "a[href][data-router-prefetch=" + level + "]").join(",")))|}
];

let onIdle: (unit => unit, unit) => unit = [%mel.raw
  {|(callback) => {
  if (typeof requestIdleCallback !== "function") return () => {};
  const handle = requestIdleCallback(() => callback(), { timeout: 2000 });
  return () => cancelIdleCallback(handle);
}|}
];

let saveData: unit => bool = [%mel.raw
  {|() => { const connection = typeof navigator !== "undefined" ? navigator.connection : undefined; return !!(connection && connection.saveData); }|}
];
