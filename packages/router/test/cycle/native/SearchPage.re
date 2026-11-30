[@react.component]
let make =
    (
      ~workspaceId: WorkspaceId.t,
      ~search: Routes_gen.SearchResults.search,
      ~workspace: string,
    ) => {
  ignore(workspaceId);
  ignore(search.view);
  React.string(workspace);
};
