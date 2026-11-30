Router.make ~basePath:"/" ~index:(Router.route Home ~page:Page ~path:"/") [ Router.route About ~page:Page ~path:"/about" ]
