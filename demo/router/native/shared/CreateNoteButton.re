[@react.client.component]
let make = (~children: React.element) => {
  let { Routes_gen.search, _ } = Routes_gen.useRoute();
  <Routes_gen.NewNote search className=Theme.button>
    children
  </Routes_gen.NewNote>;
};
