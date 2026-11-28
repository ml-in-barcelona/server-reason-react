[@react.client.component]
let make = (~noteId: NoteId.t, ~children: React.element) => {
  let { Router.search, _ } = Router.useRoute();
  <Router.EditNote id=noteId search className=Theme.button>
    children
  </Router.EditNote>;
};
