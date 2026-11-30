Router.make ~basePath:"/"
  [ Router.route Router ~page:RuntimePage ~path:"/router"; Router.route Note ~page:NotePage ~path:"/n" ]
