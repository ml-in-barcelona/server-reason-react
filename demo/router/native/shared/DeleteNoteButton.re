[@react.client.component]
let make = (~id: NoteId.t) => {
  let (isDeleting, setIsDeleting) = RR.useStateValue(false);
  let (navigate, navigation) = Routes.useNavigation();
  let (search, _) = Routes.useSearch();
  let isNavigating =
    switch (navigation) {
    | Routes.Navigation.Loading(_) => true
    | Routes.Navigation.Idle
    | Routes.Navigation.Failed(_) => false
    };
  let%melange_only onClick = _ => {
    setIsDeleting(true);
    ServerFunctions.Notes.delete_.call(~id)
    |> Js.Promise.then_(_ => {
         setIsDeleting(false);
         navigate(
           ~history=Routes.Navigation.Replace,
           ~revalidate=true,
           Routes.Home.destination(~search, ()),
         )
         |> ignore;
         Js.Promise.resolve();
       })
    |> ignore;
  };

  <button className=Theme.button disabled={isNavigating || isDeleting} onClick>
    {React.string("Delete")}
  </button>;
};
