[@react.client.component]
let make =
    (~id: option(NoteId.t), ~initialTitle: string, ~initialBody: string) => {
  let (navigate, navigation) = Routes.useNavigation();
  let (search, _) = Routes.useSearch();
  let (title, setTitle) = RR.useStateValue(initialTitle);
  let (body, setBody) = RR.useStateValue(initialBody);
  let isNavigating =
    switch (navigation) {
    | Routes.Navigation.Loading(_) => true
    | Routes.Navigation.Idle
    | Routes.Navigation.Failed(_) => false
    };

  let%melange_only onChangeTitle = e => {
    let newValue = React.Event.Form.target(e)##value;
    setTitle(newValue);
  };

  let%melange_only onChangeBody = e => {
    let newValue = React.Event.Form.target(e)##value;
    setBody(newValue);
  };

  <div className="flex flex-col gap-4">
    <form
      className="flex flex-col gap-2"
      autoComplete="off"
      onSubmit={e => React.Event.Form.preventDefault(e)}>
      <InputText value=title onChange=onChangeTitle />
      <Textarea rows=10 value=body onChange=onChangeBody />
    </form>
    <div className="flex flex-col gap-4">
      <div className="flex flex-row gap-2">
        <button
          className=Theme.button
          disabled=isNavigating
          onClick=[%melange_only
            _ => {
              let action =
                switch (id) {
                | Some(id) =>
                  ServerFunctions.Notes.edit.call(~id, ~title, ~content=body)
                | None =>
                  ServerFunctions.Notes.create.call(~title, ~content=body)
                };

              action
              |> Js.Promise.then_((result: Note.t) => {
                   navigate(
                     ~revalidate=true,
                     Routes.Note.destination(
                       ~id=NoteId.make(result.id),
                       ~search,
                       (),
                     ),
                   )
                   |> ignore;
                   Js.Promise.resolve();
                 })
              |> ignore;
            }
          ]>
          {React.string("Done")}
        </button>
        {switch (id) {
         | Some(id) => <DeleteNoteButton id />
         | None => React.null
         }}
      </div>
      <NotePreview key="note-preview" body />
    </div>
  </div>;
};
