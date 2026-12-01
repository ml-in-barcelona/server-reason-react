Router.make ~basePath:"/" [ Router.group ~path:"/x" [ Router.route X ~page:Page ~path:"/" ] ]
