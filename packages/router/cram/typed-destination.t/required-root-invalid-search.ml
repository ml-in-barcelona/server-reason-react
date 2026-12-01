Router.make ~basePath:"/" ~search:{ page = Router.Search.required int } ~error:AppError
  ~invalidSearch:InvalidSearch ~index:(Router.route Home ~page:Page) []
