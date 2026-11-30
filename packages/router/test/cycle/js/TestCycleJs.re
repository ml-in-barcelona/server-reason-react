let () =
  if (Client.noteHref
      != "/fixture/workspaces/7/notes/42?filter=active%2F%C3%BC") {
    failwith("generated Melange href did not use the typed parameter");
  };
if (Client.quoteHref != "/fixture/workspaces/7/notes/42?filter=it's") {
  failwith("generated Melange href did not match encodeURIComponent");
};
if (Client.assetHref != "/fixture/assets/img/caf%C3%A9/a%2Bb") {
  failwith("generated Melange catch-all href did not encode segments");
};
if (Client.scalarHref("caf" ++ Js.String.fromCharCode(233) ++ "+@")
    != "/fixture/scalar/caf%C3%A9%2B%40") {
  failwith("generated Melange custom scalar href did not encode the value");
};
if (Client.scalarHref("a/b") != "/fixture/scalar/a%2Fb") {
  failwith("generated Melange custom scalar href did not encode a slash");
};
let unicodeHref =
  Router.Generated.destinationFromPattern(
    ~pattern=Router.Generated.pattern("/café/東京"),
    ~parameters=[],
    ~search=[],
  )
  |> Router.href;
if (unicodeHref != "/caf%C3%A9/%E6%9D%B1%E4%BA%AC") {
  failwith("Melange static paths did not use UTF-8 encoding");
};
let scalarPattern = Router.Generated.pattern("/notes/:id<string>");
let scalarHref = value =>
  Router.Generated.destinationFromPattern(
    ~pattern=scalarPattern,
    ~parameters=[("id", value)],
    ~search=[],
  )
  |> Router.href;
if (scalarHref("!$&'()*+,:;=@_~-")
    != "/notes/!%24%26'()*%2B%2C%3A%3B%3D%40_~-") {
  failwith("Melange scalar paths did not encode URI punctuation");
};
[
  ("", "/notes/"),
  (".", "/notes/."),
  ("..", "/notes/.."),
  ("a/b", "/notes/a%2Fb"),
  (Js.String.fromCharCode(0), "/notes/%00"),
  (Js.String.fromCharCode(31), "/notes/%1F"),
  (Js.String.fromCharCode(127), "/notes/%7F"),
  (Js.String.fromCharCode(0xD800), "/notes/%EF%BF%BD"),
]
|> List.iter(((value, expected)) =>
     if (scalarHref(value) != expected) {
       failwith("Melange scalar destination printed " ++ scalarHref(value));
     }
   );

let location =
  Router.Navigation.{
    pathname: "/from",
    search: "",
    hash: "",
    key: "initial",
  };
let committed =
  Router.Navigation.{
    location,
    matches: [],
    layouts: [
      {
        id: "root",
        instanceKey: "root",
      },
    ],
    revision: "r1",
  };
let (loading, requestId) =
  Router.Generated.Navigation.start(
    Router.Generated.Navigation.make(committed),
    ~to_={
      ...location,
      pathname: "/to",
    },
    ~action=Router.Navigation.Push,
  );
let response =
  Transaction.{
    baseRevision: "r1",
    canonicalUrl: "/to",
    targetRevision: "r2",
    matches: [],
    layouts: [
      {
        id: "root",
        instanceKey: "root",
      },
    ],
    content: Replace(React.string("next")),
  };
switch (
  Transaction.prepare(
    ~action=Router.Navigation.Push,
    ~requestId,
    ~validatedRequestId=requestId,
    ~currentState=loading,
    ~currentCommitted=committed,
    ~targetHash="",
    ~historyKey=None,
    ~locationFromUrl=
      (~key, _url) =>
        {
          ...location,
          pathname: "/to",
          key,
        },
    response,
  )
) {
| Ok(prepared) =>
  if (prepared.committed.revision != "r2"
      || prepared.key != "navigation-"
      ++ string_of_int(requestId)) {
    failwith("router transaction did not commit the normalized response");
  }
| Error(_) =>
  failwith("router transaction unexpectedly rejected a full response")
};

let (patchLoading, patchRequestId) =
  Router.Generated.Navigation.start(
    Router.Generated.Navigation.make(committed),
    ~to_={
      ...location,
      pathname: "/to",
    },
    ~action=Router.Navigation.Replace,
  );
let patch =
  Transaction.{
    ...response,
    content:
      Graft({
        graftAt: "root",
        payload: React.string("patch"),
      }),
  };
switch (
  Transaction.prepare(
    ~action=Router.Navigation.Replace,
    ~requestId=patchRequestId,
    ~validatedRequestId=patchRequestId,
    ~currentState=patchLoading,
    ~currentCommitted=committed,
    ~targetHash="",
    ~historyKey=None,
    ~locationFromUrl=
      (~key, _url) =>
        {
          ...location,
          pathname: "/to",
          key,
        },
    patch,
  )
) {
| Ok({ render: Transaction.GraftPayload({ graftAt: "root", _ }), _ }) => ()
| Ok(_) => failwith("router transaction did not preserve the patch operation")
| Error(_) =>
  failwith("router transaction unexpectedly rejected a valid patch")
};

let invalidPatch =
  Transaction.{
    ...patch,
    content:
      Graft({
        graftAt: "missing",
        payload: React.string("patch"),
      }),
  };
switch (
  Transaction.prepare(
    ~action=Router.Navigation.Replace,
    ~requestId=patchRequestId,
    ~validatedRequestId=patchRequestId,
    ~currentState=patchLoading,
    ~currentCommitted=committed,
    ~targetHash="",
    ~historyKey=None,
    ~locationFromUrl=
      (~key, _url) =>
        {
          ...location,
          pathname: "/to",
          key,
        },
    invalidPatch,
  )
) {
| Error(Transaction.InvalidGraft) => ()
| Ok(_)
| Error(_) => failwith("router transaction accepted an invalid patch graft")
};

let (hashLoading, hashRequestId) =
  Router.Generated.Navigation.start(
    Router.Generated.Navigation.make(committed),
    ~to_={
      ...location,
      pathname: "/to",
      hash: "#details",
    },
    ~action=Router.Navigation.Push,
  );
switch (
  Transaction.prepare(
    ~action=Router.Navigation.Push,
    ~requestId=hashRequestId,
    ~validatedRequestId=hashRequestId,
    ~currentState=hashLoading,
    ~currentCommitted=committed,
    ~targetHash="#details",
    ~historyKey=None,
    ~locationFromUrl=
      (~key, _url) =>
        {
          ...location,
          pathname: "/to",
          key,
        },
    response,
  )
) {
| Ok({ url, restore: (_, hash, _), _ }) =>
  if (url != "/to#details" || hash != "#details") {
    failwith("a content navigation dropped the fragment of its target");
  }
| Error(_) =>
  failwith("router transaction unexpectedly rejected a response with a hash")
};
