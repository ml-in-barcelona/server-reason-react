type content('payload) =
  | Replace('payload)
  | Graft({
      graftAt: string,
      payload: 'payload,
    });

type response('payload) = {
  baseRevision: string,
  canonicalUrl: string,
  targetRevision: string,
  matches: list(Types.Navigation.matched),
  layouts: list(Types.Navigation.layout),
  content: content('payload),
};

type render('payload) =
  | ReplacePayload('payload)
  | GraftPayload({
      serial: int,
      graftAt: string,
      targetLayouts: list(string),
      payload: 'payload,
    });

type prepared('payload) = {
  navigationState: Types.Navigation.state,
  committed: Types.Navigation.committed,
  key: string,
  url: string,
  render: render('payload),
  restore: (Types.Navigation.historyAction, string, string),
};

type error =
  | InvalidGraft
  | Canceled;

let prepare:
  (
    ~action: Types.Navigation.historyAction,
    ~requestId: int,
    ~validatedRequestId: int,
    ~currentState: Types.Navigation.state,
    ~currentCommitted: Types.Navigation.committed,
    ~targetHash: string,
    ~historyKey: option(string),
    ~locationFromUrl: (~key: string, string) => Types.Navigation.location,
    response('payload)
  ) =>
  result(prepared('payload), error);
