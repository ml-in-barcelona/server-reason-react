Router.make ~basePath:"/" ~search:{ q = Router.Search.optional string } ~index:(Router.route Home ~page:HomePage)
  [
    Router.route Results ~page:ResultsPage ~path:"/results" ~search:{ page = Router.Search.default int 1 };
  ]
