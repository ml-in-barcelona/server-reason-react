[@react.client.component]
let make = (~noteId: NoteId.t, ~children: React.element) => {
  let (search, _) = Routes.useSearch();
  <Routes.EditNote id=noteId search className=Theme.button>
    children
  </Routes.EditNote>;
};
