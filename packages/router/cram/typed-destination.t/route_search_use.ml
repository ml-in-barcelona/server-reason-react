let next () =
  let _, updateSearch = RouteSearch.Results.useSearch () in
  updateSearch ~history:RouteSearch.Navigation.Replace (fun search -> { search with page = search.page + 1 })
