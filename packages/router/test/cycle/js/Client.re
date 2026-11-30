let noteHref =
  Routes_gen.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=
      Routes_gen.Note.search(
        ~filter=Filter.make("active/" ++ Js.String.fromCharCode(252)),
        (),
      ),
    (),
  );

let quoteHref =
  Routes_gen.Note.href(
    ~workspaceId=WorkspaceId.make(7),
    ~id=NoteId.make(42),
    ~search=Routes_gen.Note.search(~filter=Filter.make("it's"), ()),
    (),
  );

let assetHref =
  Routes_gen.Asset.href(
    ~parts=["img", "caf" ++ Js.String.fromCharCode(233), "a+b"],
    (),
  );

let scalarHref = value =>
  Routes_gen.Scalar.href(~scalarId=ScalarId.make(value), ());

let useGeneratedClientHooks = () => {
  let {
    Routes_gen.route,
    search: { page, searchText: _ },
    updateSearch,
    updateHash,
    _,
  } =
    Routes_gen.useRoute();
  let updateResult =
    updateSearch(_ =>
      {
        page: page + 1,
        searchText: None,
      }
    );
  (route, updateResult, updateHash);
};
