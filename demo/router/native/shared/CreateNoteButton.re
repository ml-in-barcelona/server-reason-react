[@react.client.component]
let make = (~children: React.element) => {
  let { Router.search, _ } = Router.useRoute();
  <Router.NewNote search className=Theme.button> children </Router.NewNote>;
};
