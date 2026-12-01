Router.make ~basePath:"/app" ~index:(Router.route Home ~page:Page)
  [
    Router.group ~path:"/:id<int>" ~index:(Router.route Note ~page:Page)
      [ Router.route EditNote ~page:Page ~path:"/edit" ];
  ]
