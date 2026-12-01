Router.make ~basePath:"/"
  [
    Router.group ~path:"/settings"
      ~index:(Router.redirect ~target:(fun () -> Routes.Profile.destination ()))
      [ Router.route Profile ~page:Page ~path:"/profile" ];
  ]
