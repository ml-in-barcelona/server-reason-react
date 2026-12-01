Router.make ~basePath:"/"
  [
    Router.group ~path:"/x" ~index:(Router.route X ~page:Page)
      [ Router.group ~path:"/" ~layout:Layout [ Router.route A ~page:Page ~path:"/a" ] ];
  ]
