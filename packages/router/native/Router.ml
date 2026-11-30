(** Typed routing for server-reason-react: destinations, statuses, loader results and errors, plus {!Server} for the
    HTTP side and {!React} for components. A generated [Routes_gen] module re-exports the types below for its routes. *)

include RouterRuntime
module Server = Server
module React = RouterReact
module Pattern = Pattern

module Generated = Generated
(** Used by generated code. Not a stable API. *)
