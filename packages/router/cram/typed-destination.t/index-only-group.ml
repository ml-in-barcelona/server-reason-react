Router.make ~basePath:"/" [ Router.group ~path:"/x" ~layout:Layout ~index:(Router.route X ~page:Page) [] ]
