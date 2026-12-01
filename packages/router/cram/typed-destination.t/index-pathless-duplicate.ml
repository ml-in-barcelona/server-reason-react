Router.make ~basePath:"/"
  [
    Router.group ~path:"/x" ~index:(Router.route X ~page:Page)
      [ Router.group ~path:"/" ~layout:Layout ~index:(Router.route Y ~page:Page) [] ];
  ]
