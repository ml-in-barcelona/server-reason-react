Router.make ~basePath:"/" [ Router.redirect ~path:"/old" ~target:(fun () -> Routes_gen.Note.destination ()) ~permanent:"yes" ]
