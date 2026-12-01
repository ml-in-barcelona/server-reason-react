Router.make ~basePath:"/app" ~index:(Router.route Home ~page:HomePage)
  [
    Router.group ~path:"/settings" ~prefetch:Viewport ~index:(Router.route Settings ~page:SettingsPage)
      [
        Router.route Billing ~page:BillingPage ~path:"/billing" ~prefetch:Off;
      ];
  ]
