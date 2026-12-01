Router.make ~basePath:"/" ~index:(Router.route Home ~page:Page) [
  Router.group ~path:"/parent" ~index:(Router.route Parent ~page:Page) [
    Router.route Leaf ~page:Page ~path:"/leaf"
  ];
  Router.route Other ~page:Page ~path:"/other";
  Router.route Flat ~page:Page ~path:"/parent/flat"
]
