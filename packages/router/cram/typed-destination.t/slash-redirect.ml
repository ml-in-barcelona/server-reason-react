Router.make ~basePath:"/"
  [
    Router.group ~path:"/settings"
      [
        Router.redirect ~path:"/" ~target:(fun () -> Routes.Profile.destination ());
        Router.route Profile ~page:Page ~path:"/profile";
      ];
  ]
