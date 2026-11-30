Router.make ~basePath:"/" ~search:{ page = Router.Search.required int } ~error:AppError
  ~index:(Router.route Home ~page:Page) []
