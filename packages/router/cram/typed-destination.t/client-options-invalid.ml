Router.make ~basePath:"/app" ~viewTransitions:"yes" ~index:(Router.route Home ~page:HomePage) []
