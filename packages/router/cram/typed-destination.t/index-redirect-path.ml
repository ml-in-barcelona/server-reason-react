Router.make ~basePath:"/"
  [
    Router.group ~path:"/settings"
      ~index:(Router.redirect ~path:"/x" ~target:(fun () -> Routes.Profile.destination ()))
      [ Router.route Profile ~page:Page ~path:"/profile" ];
  ]
