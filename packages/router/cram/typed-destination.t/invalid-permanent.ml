Router.make ~basePath:"/" [ Router.redirect ~path:"/old" ~target:(fun () -> Routes.Note.destination ()) ~permanent:"yes" ]
