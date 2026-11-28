let noteHref =
  Router.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=
      Router.Note.search(
        ~filter=Filter.make("active/" ++ Js.String.fromCharCode(252)),
        (),
      ),
    (),
  );

let quoteHref =
  Router.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=Router.Note.search(~filter=Filter.make("it's"), ()),
    (),
  );

let assetHref =
  Router.Asset.href(
    ~parts=["img", "caf" ++ Js.String.fromCharCode(233), "a+b"],
    (),
  );

let scalarHref = value =>
  Router.Scalar.href(~scalarId=ScalarId.make(value), ());

let useGeneratedClientHooks = () => {
  let {
    Router.route,
    search: { page, searchText: _ },
    updateSearch,
    updateHash,
    _,
  } =
    Router.useRoute();
  let updateResult =
    updateSearch(_ =>
      {
        page: page + 1,
        searchText: None,
      }
    );
  (route, updateResult, updateHash);
};
