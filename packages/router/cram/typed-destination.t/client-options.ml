Router.make ~basePath:"/app" ~interceptLinks:false ~viewTransitions:true ~pageCacheMaxAge:30.0 ~index:(Router.route Home ~page:HomePage) []
