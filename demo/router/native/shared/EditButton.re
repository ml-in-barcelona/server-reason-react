[@react.client.component]
let make = (~noteId: NoteId.t, ~children: React.element) => {
  let { Routes_gen.search, _ } = Routes_gen.useRoute();
  <Routes_gen.EditNote id=noteId search className=Theme.button>
    children
  </Routes_gen.EditNote>;
};
