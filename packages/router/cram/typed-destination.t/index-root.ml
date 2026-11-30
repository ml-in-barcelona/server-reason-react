Router.make ~basePath:"/" ~index:(Router.route Home ~page:Page) [ Router.route About ~page:Page ~path:"/about" ]
