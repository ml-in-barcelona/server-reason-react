type domRef
type 'value ref = { mutable current : 'value }

module Ref : sig
  type 'value t = 'value ref

  val current : 'value ref -> 'value
  val setCurrent : 'value ref -> 'value -> unit
end

module DOMRef : sig
  type t = domRef
  type currentDomRef = Dom.element Js.nullable ref
  type callbackDomRef = Dom.element Js.nullable -> unit

  val domRef : currentDomRef -> t
  val callbackDomRef : callbackDomRef -> t
end

val createRef : unit -> 'a option ref
val useRef : 'a -> 'a ref

module Event : sig
  type 'a synthetic

  type target_like =
    < checked : bool
    ; className : string
    ; id : string
    ; innerHTML : string
    ; name : string
    ; tagName : string
    ; textContent : string
    ; value : string >

  module MakeEventWithType : functor
    (Type : sig
       type t
     end)
    -> sig
    val bubbles : Type.t -> bool
    val cancelable : Type.t -> bool
    val currentTarget : Type.t -> target_like
    val defaultPrevented : Type.t -> bool
    val eventPhase : Type.t -> int
    val isTrusted : Type.t -> bool
    val nativeEvent : Type.t -> target_like
    val preventDefault : Type.t -> unit
    val isDefaultPrevented : Type.t -> bool
    val stopPropagation : Type.t -> unit
    val isPropagationStopped : Type.t -> bool
    val target : Type.t -> target_like
    val timeStamp : Type.t -> float
    val type_ : Type.t -> string
    val persist : Type.t -> unit
  end

  module Synthetic : sig
    type tag
    type t = tag synthetic

    val bubbles : 'a synthetic -> bool
    val cancelable : 'a synthetic -> bool
    val currentTarget : 'a synthetic -> target_like
    val defaultPrevented : 'a synthetic -> bool
    val eventPhase : 'a synthetic -> int
    val isTrusted : 'a synthetic -> bool
    val nativeEvent : 'a synthetic -> target_like
    val preventDefault : 'a synthetic -> unit
    val isDefaultPrevented : 'a synthetic -> bool
    val stopPropagation : 'a synthetic -> unit
    val isPropagationStopped : 'a synthetic -> bool
    val target : 'a synthetic -> target_like
    val timeStamp : 'a synthetic -> float
    val type_ : 'a synthetic -> string
    val persist : 'a synthetic -> unit
  end

  val toSyntheticEvent : 'a synthetic -> Synthetic.t

  module Clipboard : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val clipboardData : t -> target_like
  end

  module Composition : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val data : t -> string
  end

  module Keyboard : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val altKey : t -> bool
    val charCode : t -> int
    val ctrlKey : t -> bool
    val getModifierState : t -> string -> bool
    val key : t -> string
    val keyCode : t -> int
    val locale : t -> string
    val location : t -> int
    val metaKey : t -> bool
    val repeat : t -> bool
    val shiftKey : t -> bool
    val which : t -> int
  end

  module Focus : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val relatedTarget : t -> target_like option
  end

  module Form : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
  end

  module Mouse : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val altKey : t -> bool
    val button : t -> int
    val buttons : t -> int
    val clientX : t -> int
    val clientY : t -> int
    val ctrlKey : t -> bool
    val getModifierState : t -> string -> bool
    val metaKey : t -> bool
    val movementX : t -> int
    val movementY : t -> int
    val pageX : t -> int
    val pageY : t -> int
    val relatedTarget : t -> target_like option
    val screenX : t -> int
    val screenY : t -> int
    val shiftKey : t -> bool
  end

  module Pointer : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val detail : t -> int
    val view : t -> Dom.window
    val screenX : t -> int
    val screenY : t -> int
    val clientX : t -> int
    val clientY : t -> int
    val pageX : t -> int
    val pageY : t -> int
    val movementX : t -> int
    val movementY : t -> int
    val ctrlKey : t -> bool
    val shiftKey : t -> bool
    val altKey : t -> bool
    val metaKey : t -> bool
    val getModifierState : t -> string -> bool
    val button : t -> int
    val buttons : t -> int
    val relatedTarget : t -> target_like option
    val pointerId : t -> Dom.eventPointerId
    val width : t -> float
    val height : t -> float
    val pressure : t -> float
    val tangentialPressure : t -> float
    val tiltX : t -> int
    val tiltY : t -> int
    val twist : t -> int
    val pointerType : t -> string
    val isPrimary : t -> bool
  end

  module Selection : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
  end

  module Touch : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val altKey : t -> bool
    val changedTouches : t -> target_like
    val ctrlKey : t -> bool
    val getModifierState : t -> string -> bool
    val metaKey : t -> bool
    val shiftKey : t -> bool
    val targetTouches : t -> target_like
    val touches : t -> target_like
  end

  module UI : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val detail : t -> int
    val view : t -> Dom.window
  end

  module Wheel : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val deltaMode : t -> int
    val deltaX : t -> float
    val deltaY : t -> float
    val deltaZ : t -> float
  end

  module Media : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
  end

  module Image : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
  end

  module Animation : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val animationName : t -> string
    val pseudoElement : t -> string
    val elapsedTime : t -> float
  end

  module Transition : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val propertyName : t -> string
    val pseudoElement : t -> string
    val elapsedTime : t -> float
  end

  module Drag : sig
    type tag
    type t = tag synthetic

    val bubbles : t -> bool
    val cancelable : t -> bool
    val currentTarget : t -> target_like
    val defaultPrevented : t -> bool
    val eventPhase : t -> int
    val isTrusted : t -> bool
    val nativeEvent : t -> target_like
    val preventDefault : t -> unit
    val isDefaultPrevented : t -> bool
    val stopPropagation : t -> unit
    val isPropagationStopped : t -> bool
    val target : t -> target_like
    val timeStamp : t -> float
    val type_ : t -> string
    val persist : t -> unit
    val altKey : t -> bool
    val button : t -> int
    val buttons : t -> int
    val clientX : t -> int
    val clientY : t -> int
    val ctrlKey : t -> bool
    val getModifierState : t -> string -> bool
    val metaKey : t -> bool
    val movementX : t -> int
    val movementY : t -> int
    val pageX : t -> int
    val pageY : t -> int
    val relatedTarget : t -> target_like option
    val screenX : t -> int
    val screenY : t -> int
    val shiftKey : t -> bool
    val dataTransfer : t -> target_like
  end
end

(** All of those types are used by the server-reason-react.ppx internally to represent valid React code from the server.
    It currently different from reason-react-ppx due to a need for knowing the types since ReactDOM needs to render
    differently depending on the type. *)
module JSX : sig
  type event =
    | Drag of (Event.Drag.t -> unit)
    | Mouse of (Event.Mouse.t -> unit)
    | Selection of (Event.Selection.t -> unit)
    | Touch of (Event.Touch.t -> unit)
    | UI of (Event.UI.t -> unit)
    | Wheel of (Event.Wheel.t -> unit)
    | Clipboard of (Event.Clipboard.t -> unit)
    | Composition of (Event.Composition.t -> unit)
    | Transition of (Event.Transition.t -> unit)
    | Animation of (Event.Animation.t -> unit)
    | Pointer of (Event.Pointer.t -> unit)
    | Keyboard of (Event.Keyboard.t -> unit)
    | Focus of (Event.Focus.t -> unit)
    | Form of (Event.Form.t -> unit)
    | Media of (Event.Media.t -> unit)
    | Inline of string

  (** JSX.prop is the representation of HTML/SVG attributes and DOM events *)
  type prop =
    | Action : (string * string * _ Runtime.server_function) -> prop
    | Bool of (string * string * bool)
    | BooleanishString of (string * string * bool)
    | String of (string * string * string)
    | Int of (string * string * int)
    | Float of (string * string * float)
    | Style of (string * string * string) list
    | DangerouslyInnerHtml of string
    | Ref of domRef
    | Event of string * event

  (** Helpers to create JSX.prop without variants, helpful for function application *)

  val bool : string -> string -> bool -> prop
  val booleanishString : string -> string -> bool -> prop
  val string : string -> string -> string -> prop
  val style : (string * string * string) list -> prop
  val dangerouslyInnerHtml : < __html : string ; .. > -> prop
  val int : string -> string -> int -> prop
  val float : string -> string -> float -> prop
  val ref : domRef -> prop
  val event : string -> event -> prop

  module Event : sig
    val drag : string -> (Event.Drag.t -> unit) -> prop
    val mouse : string -> (Event.Mouse.t -> unit) -> prop
    val selection : string -> (Event.Selection.t -> unit) -> prop
    val touch : string -> (Event.Touch.t -> unit) -> prop
    val ui : string -> (Event.UI.t -> unit) -> prop
    val wheel : string -> (Event.Wheel.t -> unit) -> prop
    val clipboard : string -> (Event.Clipboard.t -> unit) -> prop
    val composition : string -> (Event.Composition.t -> unit) -> prop
    val transition : string -> (Event.Transition.t -> unit) -> prop
    val animation : string -> (Event.Animation.t -> unit) -> prop
    val pointer : string -> (Event.Pointer.t -> unit) -> prop
    val keyboard : string -> (Event.Keyboard.t -> unit) -> prop
    val focus : string -> (Event.Focus.t -> unit) -> prop
    val form : string -> (Event.Form.t -> unit) -> prop
    val media : string -> (Event.Media.t -> unit) -> prop
  end
end

type error = { message : string; stack : Yojson.Basic.t; env : string; digest : string }

module Model : sig
  type 'element t =
    | Function : 'server_function Runtime.server_function -> 'element t
    | List : 'element t list -> 'element t
    | Assoc : (string * 'element t) list -> 'element t
    | Json : Yojson.Basic.t -> 'element t
    | Error : error -> 'element t
    | Element : 'element -> 'element t
    | Promise : 'a Js.Promise.t * ('a -> 'element t) -> 'element t
end

type ('props, 'return) componentLike = ?key:string -> 'props -> 'return
and 'props component = ('props, element) componentLike

and element =
  | Lower_case_element of lower_case_element
  | Upper_case_component of string * (unit -> element)
  | Async_component of string * (unit -> element Lwt.t)
  | Client_component of {
      key : string option;
      props : client_props;
      client : element;
      import_module : string;
      import_name : string;
    }
  | List of element list
  | Array of element array
  | Static_list of element list
      (** A literal sibling group written in JSX under a component or a fragment. Only the PPX builds it. Its members
          are static child positions for key validation, while a [List] or [Array] member is still a runtime collection.
          Transparent for rendering. *)
  | Text of string
  | Int of int
  | Float of float
  | Static of { prerendered : string; original : element }
  | Writer of {
      emit : Buffer.t -> separators:bool -> render_child:(prev_text:bool -> element -> bool) -> unit;
      original : unit -> element;
    }
      (** Subtree with static skeleton + dynamic string/int/float/element holes. [emit] writes directly into the
          caller's buffer, avoiding the intermediate buffer + Buffer.contents allocation that a [Static] wrapping would
          require.

          [separators] tells the emit function whether adjacent text nodes must be delimited with an [<!-- -->] comment:
          [renderToString] needs the delimiters so hydration can split merged text nodes, [renderToStaticMarkup] must
          not emit them.

          [render_child] renders a dynamic child element into the same buffer. The renderer supplies it, so a streaming
          render can suspend inside the child. [prev_text] says whether the previously written sibling ended with a text
          node; the result reports the same for the child.

          [original] is a thunk that rebuilds the variant-tree form on-demand for [cloneElement] / RSC consumers. Same
          name as [Static.original] for symmetry; this variant's version is lazy. Emitted by the PPX for the
          [Needs_buffer] analysis tier. *)
  | Fragment of { key : string option; children : element }
  | Empty
  | Provider of { children : element; push : unit -> unit -> unit; async_key : Obj.t Lwt.key; async_value : Obj.t }
  | Consumer of element
  | Suspense of { key : string option; children : element; fallback : element option }

and lower_case_element = { key : string option; tag : string; attributes : JSX.prop list; children : element list }
and client_props = (string * element Model.t) list
and model_value = element Model.t

val forwardRef : ('props -> 'value ref Js.Nullable.t -> element) -> 'props component

exception Invalid_children of string

module Fragment : sig
  val makeProps : children:element -> unit -> < children : element > Js.t
  val make : (< children : element > Js.t, element) componentLike
end

module StrictMode : module type of Fragment

val prop_key : JSX.prop -> string

val createElement : string -> JSX.prop list -> element list -> element
(** The child list contains explicit sibling positions. Wrap a runtime collection with [list] or [array] so its members
    remain eligible for missing-key warnings.

    Props that render the same attribute name behave like keys repeated in a JavaScript object literal: the element
    keeps one prop at the position of the first and with the value of the last. HTML and the Flight payload render that
    one prop. *)

val createElementWithKey : ?key:string -> string -> JSX.prop list -> element list -> element
val component : 'props component -> 'props component
val isValidElement : element -> bool
val jsxKeyed : 'props component -> 'props -> ?key:string -> unit -> element
val jsx : 'props component -> 'props -> element
val jsxs : 'props component -> 'props -> element
val jsxsKeyed : 'props component -> 'props -> ?key:string -> unit -> element
val fragment : element -> element
val cloneElement : element -> JSX.prop list -> element
val string : string -> element
val null : element
val int : int -> element
val float : float -> element
val array : element array -> element
val list : element list -> element

type 'a provider = value:'a -> children:element -> unit -> element

module Context : sig
  type 'a t = {
    current_value : 'a ref;
    async_key : Obj.t Lwt.key;
    provider : 'a provider;
    consumer : children:element -> element;
  }

  val makeProps : value:'a -> children:element -> unit -> < value : 'a ; children : element > Js.t
  val provider : 'a t -> (< value : 'a ; children : element > Js.t, element) componentLike
end

val createContext : 'a -> 'a Context.t

module Suspense : sig
  val makeProps :
    ?children:element -> ?fallback:element -> unit -> < fallback : element option ; children : element option > Js.t

  val make : (< fallback : element option ; children : element option > Js.t, element) componentLike
end

(** Server caches for functions that return a promise. The [[@cache]] attribute of [server-reason-react.ppx] writes the
    calls to this module; code can also call it directly.

    A [Request] cache keeps one entry per key for the length of one request scope. The router opens that scope for the
    whole request, so loaders, metadata, headers and server components share it. [render_html], [render_model_value] and
    [renderToStream] join an open scope, and open their own when none is open. A [Process] cache keeps entries across
    requests in this process. *)
module Cache : sig
  type scope =
    | Request  (** One entry per key for one request scope. Outside a scope, every call runs the function. *)
    | Process  (** Entries live in this process across requests, until [ttl], eviction or {!expire}. *)

  type errors =
    | Keep  (** A failed promise stays in the cache, as React's [cache] keeps errors. The default for [Request]. *)
    | Retry  (** A failed promise is removed, so the next call runs the function again. The default for [Process]. *)

  type 'a t
  (** A cache for one function. Create it once, at the top level. *)

  exception Timeout of string
  (** The function of the named cache ran longer than its [timeout]. *)

  val make : name:string -> ?scope:scope -> ?ttl:float -> ?max:int -> ?errors:errors -> ?timeout:float -> unit -> 'a t
  (** [name] names the function in errors, usually its module path. [scope] defaults to [Request]. [ttl] (seconds) is
      for [Process] only: an entry older than [ttl], counted from when its promise resolved or failed, runs the function
      again. [ttl] counts from when the promise settles, so an entry still running is shared until it settles; [timeout]
      bounds that. [max] (default 1000) is for [Process]: when it is full, the least recently used entry goes. [timeout]
      (seconds, either scope) counts from when the function starts: the shared promise then fails with {!Timeout} and
      the function's promise is cancelled. [errors] decides whether that failure stays. Raises [Invalid_argument] for
      [ttl] with [Request], a [ttl] or [timeout] that is not positive, or a [max] below 1. *)

  val name : 'a t -> string

  val run : 'a t -> key:string -> ?tags:[> ] list -> (unit -> 'a Lwt.t) -> 'a Lwt.t
  (** [run cache ~key f] returns the entry for [key], or runs [f] and keeps its promise. [key] must hold every input of
      [f], encoded so that two different inputs never give the same string ({!Key} does this). Calls for one key that
      arrive while [f] runs share its promise, and a caller that cancels its promise does not cancel the shared one. A
      [Process] entry runs [f] outside the request scope that started it, and without its {!Local} values.

      [tags] name the entry for {!expire}. A tag is any polymorphic variant, with or without a payload, for example
      [`All], [`User 42] or [`Team ("acme", 3)]. Two tags are equal when they have the same constructor and structurally
      equal payloads, so [`User 1] and [`User 2] are different tags. A payload can hold ints, strings, floats, chars,
      bools, and options, lists, tuples, records and variants of these. A payload that holds a function, an object, a
      lazy value, a custom value such as [int64], or a cyclic value raises [Invalid_argument]. The tag is compared by
      its value at the time of the call, so a later change to a mutable payload has no effect. Use one payload type per
      constructor: [`User 1] and [`User "1"] are different tags. *)

  val expire : tag:[> ] -> unit
  (** Removes every [Process] entry with [tag], and every entry with [tag] in the current request scope. A promise that
      is still running is not cancelled. The next call for its key runs the function again. Raises [Invalid_argument]
      for a tag that {!run} rejects. *)

  val request_scope : (unit -> 'a Lwt.t) -> 'a Lwt.t
  (** Runs one request in a new, empty scope. It never joins an enclosing scope. *)

  val keep_request_scope : ('a -> 'b Lwt.t) -> 'a -> 'b Lwt.t
  (** [keep_request_scope f] captures the current scope and {!Local} values, so [f] uses them when it runs later, for
      example to stream a body after the handler returned. Without a current scope or {!Local} value it returns [f]. *)

  val with_request_cache : (unit -> 'a) -> 'a
  (** Runs [f] in the current scope, or in a new one when none is open. A task started inside a request, for example
      with [Lwt.async], keeps that request's scope. Wrap work that outlives the request in {!request_scope}. *)

  val with_request_cache_async : (unit -> 'a Lwt.t) -> 'a Lwt.t

  (** Request-local storage: typed slots that hold a value for one request, like [AsyncLocalStorage] in Node.js. They
      store values and do not cache results. An adapter uses them for the HTTP request it handles, for example:

      {[
        let request_key : Dream.request React.Cache.Local.t = React.Cache.Local.make ()
        let handle request = React.Cache.Local.with_value request_key request (fun () -> render ())
      ]}

      The values follow [Lwt] callbacks like an [Lwt.key], so a task started inside the request with [Lwt.async] keeps
      them. They are part of [Cache] because a [Process] entry is shared with other requests: it runs without the
      request scope and without these values, so it cannot read the request of the caller that filled it. *)
  module Local : sig
    type 'a t

    val make : unit -> 'a t
    (** A new slot. Create it once, at the top level. *)

    val get : 'a t -> 'a option
    (** The value set by the innermost {!with_value} for this slot, or [None]. A [Process] entry starts without the
        values of the request that started it, unless it sets them itself. *)

    val with_value : 'a t -> 'a -> (unit -> 'b) -> 'b
    (** [with_value slot value f] runs [f] with [slot] set to [value], and every other slot unchanged. *)
  end

  (** Key encoders. Each one is injective, so two different values never give the same key. *)
  module Key : sig
    type 'a t = 'a -> string

    val unit : unit t
    val string : string t
    val int : int t
    val bool : bool t
    val float : float t
    val int64 : int64 t
    val char : char t
    val option : 'a t -> 'a option t
    val list : 'a t -> 'a list t
    val array : 'a t -> 'a array t

    val parts : string list -> string
    (** Joins already encoded parts, for example one per argument. *)
  end
end

type any_promise = Any_promise : 'a Lwt.t -> any_promise

exception Suspend of any_promise

(** Signatures match reason-react. On the server there's no re-render, so memoization is a no-op: the component is
    returned unchanged and the compare function is ignored. *)

val memo : 'component -> 'component
val memoCustomCompareProps : 'component -> ('props -> 'props -> bool) -> 'component

val cache : ('a -> 'b) -> 'a -> 'b
(** Request-scoped memoization: within a {!Cache} request scope the wrapped function runs at most once per distinct
    argument. Arguments are compared like React's cache: primitives (ints, strings, floats) by value, all other values
    by physical identity. *)

val useContext : 'a Context.t -> 'a
val useState : (unit -> 'state) -> 'state * (('state -> 'state) -> unit)
val useMemo : (unit -> 'a) -> 'a
val useMemo0 : (unit -> 'a) -> 'a
val useMemo1 : (unit -> 'a) -> 'dependency array -> 'a
val useMemo2 : (unit -> 'a) -> 'dependency1 * 'dependency2 -> 'a
val useMemo3 : (unit -> 'a) -> 'dependency1 * 'dependency2 * 'dependency3 -> 'a
val useMemo4 : (unit -> 'a) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> 'a
val useMemo5 : (unit -> 'a) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 -> 'a

val useMemo6 :
  (unit -> 'a) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 -> 'a

val useMemo7 :
  (unit -> 'a) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
  'a

val useCallback : 'a -> 'a
val useCallback0 : 'a -> 'a
val useCallback1 : 'a -> 'dependency array -> 'a
val useCallback2 : 'a -> 'dependency1 * 'dependency2 -> 'a
val useCallback3 : 'a -> 'dependency1 * 'dependency2 * 'dependency3 -> 'a
val useCallback4 : 'a -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> 'a
val useCallback5 : 'a -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 -> 'a
val useCallback6 : 'a -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 -> 'a

val useCallback7 :
  'a -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 -> 'a

module Tree_context : sig
  type t

  val empty : t
  val push : t -> total_children:int -> index:int -> t
end

val current_tree_context : Tree_context.t Stdlib.ref
(** Rendering hook context — called by the renderer before/after rendering each function component.

    Process-global: two async renders must not be in flight concurrently in one process, or their [useId] state corrupts
    each other at Lwt yields. *)

val reset_component_id_state : Tree_context.t -> unit
val check_did_render_id_hook : unit -> bool
val reset_id_rendering : ?prefix:string -> unit -> unit

val useId : unit -> string
(** Generates a stable id for the current render.

    Relies on process-global state ([current_tree_context] et al.): only one async render may be in flight per process,
    otherwise concurrent renders interleave at Lwt yields and produce hydration mismatches. *)

type ('input, 'output) callback = 'input -> 'output
type ('input, 'output) callbackAsync = 'input -> 'output Js.Promise.t

val useSyncExternalStore :
  subscribe:((unit -> unit) -> (unit, unit) callback) -> getSnapshot:(unit -> 'snapshot) -> 'snapshot

val useSyncExternalStoreWithServer :
  subscribe:((unit -> unit) -> (unit, unit) callback) ->
  getSnapshot:(unit -> 'snapshot) ->
  getServerSnapshot:(unit -> 'snapshot) ->
  'snapshot

val useReducer : ('state -> 'action -> 'state) -> 'state -> 'state * ('action -> unit)

val useReducerWithMapState :
  ('state -> 'action -> 'state) -> 'initialState -> ('initialState -> 'state) -> 'state * ('action -> unit)

val useEffect : (unit -> (unit -> unit) option) -> unit
val useEffect0 : (unit -> (unit -> unit) option) -> unit
val useEffect1 : (unit -> (unit -> unit) option) -> 'dependency array -> unit
val useEffect2 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 -> unit
val useEffect3 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 -> unit
val useEffect4 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> unit

val useEffect5 :
  (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 -> unit

val useEffect6 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 ->
  unit

val useEffect7 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
  unit

val useInsertionEffect : (unit -> (unit -> unit) option) -> unit
val useInsertionEffect0 : (unit -> (unit -> unit) option) -> unit
val useInsertionEffect1 : (unit -> (unit -> unit) option) -> 'dependency array -> unit
val useInsertionEffect2 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 -> unit
val useInsertionEffect3 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 -> unit

val useInsertionEffect4 :
  (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> unit

val useInsertionEffect5 :
  (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 -> unit

val useInsertionEffect6 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 ->
  unit

val useInsertionEffect7 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
  unit

val useLayoutEffect : (unit -> (unit -> unit) option) -> unit
val useLayoutEffect0 : (unit -> (unit -> unit) option) -> unit
val useLayoutEffect1 : (unit -> (unit -> unit) option) -> 'dependency array -> unit
val useLayoutEffect2 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 -> unit
val useLayoutEffect3 : (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 -> unit

val useLayoutEffect4 :
  (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> unit

val useLayoutEffect5 :
  (unit -> (unit -> unit) option) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 -> unit

val useLayoutEffect6 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 ->
  unit

val useLayoutEffect7 :
  (unit -> (unit -> unit) option) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
  unit

val useImperativeHandle0 : 'value ref Js.Nullable.t -> (unit -> 'value) -> unit
val useImperativeHandle1 : 'value ref Js.Nullable.t -> (unit -> 'value) -> 'dependency array -> unit
val useImperativeHandle2 : 'value ref Js.Nullable.t -> (unit -> 'value) -> 'dependency1 * 'dependency2 -> unit

val useImperativeHandle3 :
  'value ref Js.Nullable.t -> (unit -> 'value) -> 'dependency1 * 'dependency2 * 'dependency3 -> unit

val useImperativeHandle4 :
  'value ref Js.Nullable.t -> (unit -> 'value) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> unit

val useImperativeHandle5 :
  'value ref Js.Nullable.t ->
  (unit -> 'value) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 ->
  unit

val useImperativeHandle6 :
  'value ref Js.Nullable.t ->
  (unit -> 'value) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 ->
  unit

val useImperativeHandle7 :
  'value ref Js.Nullable.t ->
  (unit -> 'value) ->
  'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
  unit

module Uncurried : sig
  type ('input, 'output) callback = ('input -> 'output) Js.Fn.arity1

  val useState : (unit -> 'state) -> 'state * (('state -> 'state) -> unit) Js.Fn.arity1
  val useReducer : ('state -> 'action -> 'state) -> 'state -> 'state * ('action -> unit) Js.Fn.arity1

  val useReducerWithMapState :
    ('state -> 'action -> 'state) ->
    'initialState ->
    ('initialState -> 'state) ->
    'state * ('action -> unit) Js.Fn.arity1

  val useCallback : ('input -> 'output) -> ('input, 'output) callback
  val useCallback0 : ('input -> 'output) -> ('input, 'output) callback
  val useCallback1 : ('input -> 'output) -> 'dependency array -> ('input, 'output) callback
  val useCallback2 : ('input -> 'output) -> 'dependency1 * 'dependency2 -> ('input, 'output) callback
  val useCallback3 : ('input -> 'output) -> 'dependency1 * 'dependency2 * 'dependency3 -> ('input, 'output) callback

  val useCallback4 :
    ('input -> 'output) -> 'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 -> ('input, 'output) callback

  val useCallback5 :
    ('input -> 'output) ->
    'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 ->
    ('input, 'output) callback

  val useCallback6 :
    ('input -> 'output) ->
    'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 ->
    ('input, 'output) callback

  val useCallback7 :
    ('input -> 'output) ->
    'dependency1 * 'dependency2 * 'dependency3 * 'dependency4 * 'dependency5 * 'dependency6 * 'dependency7 ->
    ('input, 'output) callback
end

val setDisplayName : 'component -> string -> unit

module Children : sig
  val map : element -> (element -> element) -> element
  (** Maps children like React's [Children.map] and returns a [Static_list]. A [List], [Array] or [Static_list] is
      flattened, nested collections included; any other element, a single one included, is one child. [null] gives
      [null] without calling the function. A [null] result is dropped, and a collection result is flattened.

      Every mapped element gets React's key: [.<index in base 36>] for an unkeyed child, [.$<key>] for a keyed child
      with [=] and [:] escaped as [=0] and [=2], [:] between the levels of nested collections, and a [<result key>/]
      prefix when the function returns an element with a different key. A server component result passes its key to the
      element it renders, joined as [<key>,<rendered key>] as React's Flight server does. Through an unkeyed fragment,
      the key goes to its child; a collection or a fragment of siblings that the component renders is wrapped in a
      fragment with that key. A [Provider] or [Consumer] result has no key field and stays unkeyed. *)

  val mapWithIndex : element -> (element -> int -> element) -> element
  (** Like [map]; the index counts the children passed to the function, after flattening. *)

  val forEach : element -> (element -> unit) -> unit
  val forEachWithIndex : element -> (element -> int -> unit) -> unit
  val count : element -> int
  val only : element -> element
  val toArray : element -> element array
end

val suspend : 'a Lwt.t -> unit

val call_with_promise_replay : any_promise list -> (unit -> 'a) -> ('a, any_promise * any_promise list) result
(** Used by the renderers. [call_with_promise_replay replayed component] calls [component]. Each
    [Experimental.usePromise] call in it reads the promise at its call position in [replayed], when there is one, in
    place of its argument. When [component] raises [Suspend promise], the result is [Error (promise, used)]: [used]
    holds the promises that the [usePromise] calls read, in call order, to pass as [replayed] to the next call. *)

module Experimental : sig
  type formAction

  val promise : element Js.Promise.t -> element
  val usePromise : 'a Lwt.t -> 'a
  val useContext : 'a Context.t -> 'a
  val useOptimistic : 'state -> ('state -> 'optimistic_value -> 'state) -> 'state * ('optimistic_value -> unit)
  val useTransitionAsync : unit -> bool * ((unit -> unit Js.Promise.t) -> unit Js.Promise.t)
  val useActionState : ('state -> Js.FormData.t -> unit) -> 'state -> 'state * formAction * bool
end

val useTransition : unit -> bool * ((unit -> unit) -> unit)
val startTransition : (unit -> unit) -> unit
val useTransitionAsync : unit -> bool * ((unit -> unit) -> unit Js.Promise.t)
val act : (unit -> unit) -> unit Js.Promise.t
val actAsync : (unit -> unit Js.Promise.t) -> unit Js.Promise.t
val displayName : 'props component -> string option
val useDebugValue : 'value -> ?format:('value -> string) -> unit -> unit
val useDeferredValue : 'value -> 'value
