Router.make ~basePath:"/" [
  Router.group ~path:"/users/:id<string>" ~index:(Router.route User ~page:Page) [
    Router.route Settings ~page:Page ~path:"/settings"
  ]
]
