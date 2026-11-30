[@react.client.component]
let make = (~children: React.element) => {
  let { Routes.search, _ } = Routes.useRoute();
  <Routes.NewNote search className=Theme.button> children </Routes.NewNote>;
};
