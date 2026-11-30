Router.make ~basePath:"/"
  [ Router.group ~path:"/notes" ~context:Session.t ~index:(Router.route Note ~page:Page) [] ]
