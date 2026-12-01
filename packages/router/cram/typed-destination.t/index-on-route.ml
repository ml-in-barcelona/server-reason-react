Router.make ~basePath:"/" [ Router.route X ~page:Page ~path:"/x" ~index:(Router.route Y ~page:Page) ]
