Router.make ~basePath:"/"
  [
    Router.group ~path:"/workspaces" ~search:{ filter = Router.Search.optional string }
      ~index:(Router.route Workspace ~page:Page) [];
  ]
