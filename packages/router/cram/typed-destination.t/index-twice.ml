Router.make ~basePath:"/" ~index:(Router.route Home ~page:Page) ~index:(Router.route Other ~page:Page) []
