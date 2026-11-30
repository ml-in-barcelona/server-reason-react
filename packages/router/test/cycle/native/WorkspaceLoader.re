let events = ref([]);
let shouldNotFound = ref(false);
let shouldRedirect = ref(false);
let shouldError = ref(false);

let reset = () => {
  events := [];
  shouldNotFound := false;
  shouldRedirect := false;
  shouldError := false;
};
let notFound = () => shouldNotFound := true;
let redirect = () => shouldRedirect := true;
let error = () => shouldError := true;
let record = event => events := [event, ...events^];
let events = () => List.rev(events^);

let load =
    (~workspaceId, ~search: Routes_gen.search, ())
    : Lwt.t(Router.Loader.result(string, string)) => {
  record("workspace");
  if (shouldError^) {
    Lwt.return(Router.Loader.Error("denied"));
  } else if (shouldRedirect^) {
    Lwt.return(Router.Loader.Redirect(Router.destination(~path="/login")));
  } else if (shouldNotFound^) {
    Lwt.return(Router.Loader.NotFound);
  } else {
    Lwt.return(
      Router.Loader.Data(
        WorkspaceId.to_string(workspaceId)
        ++ ":"
        ++ Int.to_string(search.page),
      ),
    );
  };
};
