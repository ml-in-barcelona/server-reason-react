[@react.client.component]
let make =
    (
      ~initial: Types.Navigation.committed,
      ~protocolVersion: int,
      ~revision: string,
      ~basePath: string,
      ~pageCacheCapacity: int=30,
      ~pageCacheMaxAge: float=0.0,
      ~routes: array(string)=[||],
      ~interceptLinks: bool=true,
      ~viewTransitions: bool=false,
      ~metadata: React.element,
      ~children: React.element,
    ) => {
  <RouterReact.Provider
    initial
    protocolVersion
    revision
    basePath
    pageCacheCapacity
    pageCacheMaxAge
    routes
    interceptLinks
    viewTransitions
    metadata>
    children
  </RouterReact.Provider>;
};
