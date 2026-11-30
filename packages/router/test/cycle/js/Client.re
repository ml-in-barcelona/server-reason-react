let noteHref =
  Routes.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=
      Routes.Note.search(
        ~filter=Filter.make("active/" ++ Js.String.fromCharCode(252)),
        (),
      ),
    (),
  );

let quoteHref =
  Routes.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=Routes.Note.search(~filter=Filter.make("it's"), ()),
    (),
  );

let assetHref =
  Routes.Asset.href(
    ~parts=["img", "caf" ++ Js.String.fromCharCode(233), "a+b"],
    (),
  );

let scalarHref = value =>
  Routes.Scalar.href(~scalarId=ScalarId.make(value), ());

let useGeneratedClientHooks = () => {
  let {
    Routes.route,
    search: { page, searchText: _ },
    updateSearch,
    updateHash,
    _,
  } =
    Routes.useRoute();
  let updateResult =
    updateSearch(_ =>
      {
        page: page + 1,
        searchText: None,
      }
    );
  (route, updateResult, updateHash);
};
