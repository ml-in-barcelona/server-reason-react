Router.make ~basePath:"/"
  [ Router.group ~path:"/x" ~index:(Router.route X ~page:Page) [ Router.route X ~page:Page ~path:"/y" ] ]
