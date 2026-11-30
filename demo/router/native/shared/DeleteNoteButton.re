[@react.client.component]
let make = (~id: NoteId.t) => {
  let (isDeleting, setIsDeleting) = RR.useStateValue(false);
  let { Routes_gen.navigate, status, search, _ } = Routes_gen.useRoute();
  let isNavigating =
    switch (status) {
    | Routes_gen.Navigation.Loading(_) => true
    | Routes_gen.Navigation.Idle
    | Routes_gen.Navigation.Failed(_) => false
    };
  let%melange_only onClick = _ => {
    setIsDeleting(true);
    ServerFunctions.Notes.delete_.call(~id)
    |> Js.Promise.then_(_ => {
         setIsDeleting(false);
         navigate(
           ~history=Routes_gen.Navigation.Replace,
           ~revalidate=true,
           Routes_gen.Home.destination(~search, ()),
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
