Router.make ~basePath:"/"
  [ Router.group ~path:"/x" ~index:(Router.route X ~page:Page) [ Router.route Lang ~page:Page ~path:"/:lang?<string>" ] ]
