Router.make ~basePath:"/"
  [ Router.group ~path:"/x" ~index:(Router.route X ~page:Page) [ Router.route Rest ~page:Page ~path:"/:rest?<string...>" ] ]
