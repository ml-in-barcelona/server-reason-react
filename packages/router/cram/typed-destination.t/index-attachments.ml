Router.make ~basePath:"/"
  [
    Router.group ~path:"/notes"
      ~index:
        (Router.route Notes ~page:Page
           ~search:{ page = Router.Search.default int 1 }
           ~loader:NotesLoader ~error:NotesError ~layout:NotesLayout ~metadata:NotesMetadata.make
           ~headers:NotesHeaders.make ~prefetch:Viewport)
      [ Router.route Note ~page:Page ~path:"/:id<int>" ];
  ]
