let shouldFail = ref(false);
let shouldNotFound = ref(false);
let fail = () => shouldFail := true;
let notFound = () => shouldNotFound := true;
let reset = () => {
  shouldFail := false;
  shouldNotFound := false;
};

let load =
    (~workspaceId as _, ~id, ~search as _, ~workspace, ())
    : Lwt.t(Router.Loader.result(int, string)) => {
  if (shouldFail^) {
    raise(Failure("private loader failure"));
  };
  WorkspaceLoader.record("note:" ++ workspace);
  if (shouldNotFound^) {
    Lwt.return(Router.Loader.NotFound);
  } else {
    Lwt.return(Router.Loader.Data(id));
  };
};
