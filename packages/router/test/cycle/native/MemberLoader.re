let shouldNotFound = ref(false);

let reset = () => shouldNotFound := false;
let notFound = () => shouldNotFound := true;

let load =
    (~teamId, ~search as _, ()): Lwt.t(Router.Loader.result(string, string)) =>
  if (shouldNotFound^) {
    Lwt.return(Router.Loader.NotFound);
  } else {
    Lwt.return(
      Router.Loader.Data("member@" ++ WorkspaceId.to_string(teamId)),
    );
  };
