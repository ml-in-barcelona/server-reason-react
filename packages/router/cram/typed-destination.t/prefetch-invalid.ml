Router.make ~basePath:"/app" ~index:(Router.route Home ~page:HomePage ~prefetch:Eager) []
