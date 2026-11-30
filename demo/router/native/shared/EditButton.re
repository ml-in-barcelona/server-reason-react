[@react.client.component]
let make = (~noteId: NoteId.t, ~children: React.element) => {
  let { Routes.search, _ } = Routes.useRoute();
  <Routes.EditNote id=noteId search className=Theme.button>
    children
  </Routes.EditNote>;
};
