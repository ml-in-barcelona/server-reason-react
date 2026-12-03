type 'value ref = { mutable current : 'value }
type domRef = CallbackDomRef of (Dom.element Js.nullable -> unit) | CurrentDomRef of Dom.element Js.nullable ref

module Ref = struct
  type 'value t = 'value ref

  let current ref = ref.current
  let setCurrent ref value = ref.current <- value
end

module DOMRef = struct
  type t = domRef
  type currentDomRef = Dom.element Js.nullable ref
  type callbackDomRef = Dom.element Js.nullable -> unit

  let domRef (v : currentDomRef) = CurrentDomRef v
  let callbackDomRef (v : callbackDomRef) = CallbackDomRef v
end

let createRef () = { current = None }
let useRef value = { current = value }

module Event = struct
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

  let fail name = Runtime.fail_impossible_action_in_ssr ("React.Event." ^ name)

  module MakeEventWithType (Type : sig
    type t
  end) =
  struct
    let bubbles : Type.t -> bool = fun _ -> fail "bubbles"
    let cancelable : Type.t -> bool = fun _ -> fail "cancelable"
    let currentTarget : Type.t -> target_like = fun _ -> fail "currentTarget"
    let defaultPrevented : Type.t -> bool = fun _ -> fail "defaultPrevented"
    let eventPhase : Type.t -> int = fun _ -> fail "eventPhase"
    let isTrusted : Type.t -> bool = fun _ -> fail "isTrusted"
    let nativeEvent : Type.t -> target_like = fun _ -> fail "nativeEvent"
    let preventDefault : Type.t -> unit = fun _ -> fail "preventDefault"
    let isDefaultPrevented : Type.t -> bool = fun _ -> fail "isDefaultPrevented"
    let stopPropagation : Type.t -> unit = fun _ -> fail "stopPropagation"
    let isPropagationStopped : Type.t -> bool = fun _ -> fail "isPropagationStopped"
    let target : Type.t -> target_like = fun _ -> fail "target"
    let timeStamp : Type.t -> float = fun _ -> fail "timeStamp"
    let type_ : Type.t -> string = fun _ -> fail "type_"
    let persist : Type.t -> unit = fun _ -> fail "persist"
  end

  module Synthetic = struct
    type tag
    type t = tag synthetic

    let bubbles : 'a synthetic -> bool = fun _ -> fail "Synthetic.bubbles"
    let cancelable : 'a synthetic -> bool = fun _ -> fail "Synthetic.cancelable"
    let currentTarget : 'a synthetic -> target_like = fun _ -> fail "Synthetic.currentTarget"
    let defaultPrevented : 'a synthetic -> bool = fun _ -> fail "Synthetic.defaultPrevented"
    let eventPhase : 'a synthetic -> int = fun _ -> fail "Synthetic.eventPhase"
    let isTrusted : 'a synthetic -> bool = fun _ -> fail "Synthetic.isTrusted"
    let nativeEvent : 'a synthetic -> target_like = fun _ -> fail "Synthetic.nativeEvent"
    let preventDefault : 'a synthetic -> unit = fun _ -> fail "Synthetic.preventDefault"
    let isDefaultPrevented : 'a synthetic -> bool = fun _ -> fail "Synthetic.isDefaultPrevented"
    let stopPropagation : 'a synthetic -> unit = fun _ -> fail "Synthetic.stopPropagation"
    let isPropagationStopped : 'a synthetic -> bool = fun _ -> fail "Synthetic.isPropagationStopped"
    let target : 'a synthetic -> target_like = fun _ -> fail "Synthetic.target"
    let timeStamp : 'a synthetic -> float = fun _ -> fail "Synthetic.timeStamp"
    let type_ : 'a synthetic -> string = fun _ -> fail "Synthetic.type_"
    let persist : 'a synthetic -> unit = fun _ -> fail "Synthetic.persist"
  end

  let toSyntheticEvent : 'a synthetic -> Synthetic.t = fun _ -> fail "toSyntheticEvent"

  module Clipboard = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let clipboardData : t -> target_like = fun _ -> fail "Clipboard.clipboardData"
  end

  module Composition = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let data : t -> string = fun _ -> fail "Composition.data"
  end

  module Keyboard = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let altKey : t -> bool = fun _ -> fail "Keyboard.altKey"
    let charCode : t -> int = fun _ -> fail "Keyboard.charCode"
    let ctrlKey : t -> bool = fun _ -> fail "Keyboard.ctrlKey"
    let getModifierState : t -> string -> bool = fun _ _ -> fail "Keyboard.getModifierState"
    let key : t -> string = fun _ -> fail "Keyboard.key"
    let keyCode : t -> int = fun _ -> fail "Keyboard.keyCode"
    let locale : t -> string = fun _ -> fail "Keyboard.locale"
    let location : t -> int = fun _ -> fail "Keyboard.location"
    let metaKey : t -> bool = fun _ -> fail "Keyboard.metaKey"
    let repeat : t -> bool = fun _ -> fail "Keyboard.repeat"
    let shiftKey : t -> bool = fun _ -> fail "Keyboard.shiftKey"
    let which : t -> int = fun _ -> fail "Keyboard.which"
  end

  module Focus = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let relatedTarget : t -> target_like option = fun _ -> fail "Focus.relatedTarget"
  end

  module Form = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)
  end

  module Mouse = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let altKey : t -> bool = fun _ -> fail "Mouse.altKey"
    let button : t -> int = fun _ -> fail "Mouse.button"
    let buttons : t -> int = fun _ -> fail "Mouse.buttons"
    let clientX : t -> int = fun _ -> fail "Mouse.clientX"
    let clientY : t -> int = fun _ -> fail "Mouse.clientY"
    let ctrlKey : t -> bool = fun _ -> fail "Mouse.ctrlKey"
    let getModifierState : t -> string -> bool = fun _ _ -> fail "Mouse.getModifierState"
    let metaKey : t -> bool = fun _ -> fail "Mouse.metaKey"
    let movementX : t -> int = fun _ -> fail "Mouse.movementX"
    let movementY : t -> int = fun _ -> fail "Mouse.movementY"
    let pageX : t -> int = fun _ -> fail "Mouse.pageX"
    let pageY : t -> int = fun _ -> fail "Mouse.pageY"
    let relatedTarget : t -> target_like option = fun _ -> fail "Mouse.relatedTarget"
    let screenX : t -> int = fun _ -> fail "Mouse.screenX"
    let screenY : t -> int = fun _ -> fail "Mouse.screenY"
    let shiftKey : t -> bool = fun _ -> fail "Mouse.shiftKey"
  end

  module Pointer = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let detail : t -> int = fun _ -> fail "Pointer.detail"
    let view : t -> Dom.window = fun _ -> fail "Pointer.view"
    let screenX : t -> int = fun _ -> fail "Pointer.screenX"
    let screenY : t -> int = fun _ -> fail "Pointer.screenY"
    let clientX : t -> int = fun _ -> fail "Pointer.clientX"
    let clientY : t -> int = fun _ -> fail "Pointer.clientY"
    let pageX : t -> int = fun _ -> fail "Pointer.pageX"
    let pageY : t -> int = fun _ -> fail "Pointer.pageY"
    let movementX : t -> int = fun _ -> fail "Pointer.movementX"
    let movementY : t -> int = fun _ -> fail "Pointer.movementY"
    let ctrlKey : t -> bool = fun _ -> fail "Pointer.ctrlKey"
    let shiftKey : t -> bool = fun _ -> fail "Pointer.shiftKey"
    let altKey : t -> bool = fun _ -> fail "Pointer.altKey"
    let metaKey : t -> bool = fun _ -> fail "Pointer.metaKey"
    let getModifierState : t -> string -> bool = fun _ _ -> fail "Pointer.getModifierState"
    let button : t -> int = fun _ -> fail "Pointer.button"
    let buttons : t -> int = fun _ -> fail "Pointer.buttons"
    let relatedTarget : t -> target_like option = fun _ -> fail "Pointer.relatedTarget"
    let pointerId : t -> Dom.eventPointerId = fun _ -> fail "Pointer.pointerId"
    let width : t -> float = fun _ -> fail "Pointer.width"
    let height : t -> float = fun _ -> fail "Pointer.height"
    let pressure : t -> float = fun _ -> fail "Pointer.pressure"
    let tangentialPressure : t -> float = fun _ -> fail "Pointer.tangentialPressure"
    let tiltX : t -> int = fun _ -> fail "Pointer.tiltX"
    let tiltY : t -> int = fun _ -> fail "Pointer.tiltY"
    let twist : t -> int = fun _ -> fail "Pointer.twist"
    let pointerType : t -> string = fun _ -> fail "Pointer.pointerType"
    let isPrimary : t -> bool = fun _ -> fail "Pointer.isPrimary"
  end

  module Selection = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)
  end

  module Touch = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let altKey : t -> bool = fun _ -> fail "Touch.altKey"
    let changedTouches : t -> target_like = fun _ -> fail "Touch.changedTouches"
    let ctrlKey : t -> bool = fun _ -> fail "Touch.ctrlKey"
    let getModifierState : t -> string -> bool = fun _ _ -> fail "Touch.getModifierState"
    let metaKey : t -> bool = fun _ -> fail "Touch.metaKey"
    let shiftKey : t -> bool = fun _ -> fail "Touch.shiftKey"
    let targetTouches : t -> target_like = fun _ -> fail "Touch.targetTouches"
    let touches : t -> target_like = fun _ -> fail "Touch.touches"
  end

  module UI = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let detail : t -> int = fun _ -> fail "UI.detail"
    let view : t -> Dom.window = fun _ -> fail "UI.view"
  end

  module Wheel = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let deltaMode : t -> int = fun _ -> fail "Wheel.deltaMode"
    let deltaX : t -> float = fun _ -> fail "Wheel.deltaX"
    let deltaY : t -> float = fun _ -> fail "Wheel.deltaY"
    let deltaZ : t -> float = fun _ -> fail "Wheel.deltaZ"
  end

  module Media = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)
  end

  module Image = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)
  end

  module Animation = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let animationName : t -> string = fun _ -> fail "Animation.animationName"
    let pseudoElement : t -> string = fun _ -> fail "Animation.pseudoElement"
    let elapsedTime : t -> float = fun _ -> fail "Animation.elapsedTime"
  end

  module Transition = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let propertyName : t -> string = fun _ -> fail "Transition.propertyName"
    let pseudoElement : t -> string = fun _ -> fail "Transition.pseudoElement"
    let elapsedTime : t -> float = fun _ -> fail "Transition.elapsedTime"
  end

  module Drag = struct
    type tag
    type t = tag synthetic

    include MakeEventWithType (struct
      type nonrec t = t [@@nonrec]
    end)

    let altKey : t -> bool = fun _ -> fail "Drag.altKey"
    let button : t -> int = fun _ -> fail "Drag.button"
    let buttons : t -> int = fun _ -> fail "Drag.buttons"
    let clientX : t -> int = fun _ -> fail "Drag.clientX"
    let clientY : t -> int = fun _ -> fail "Drag.clientY"
    let ctrlKey : t -> bool = fun _ -> fail "Drag.ctrlKey"
    let getModifierState : t -> string -> bool = fun _ _ -> fail "Drag.getModifierState"
    let metaKey : t -> bool = fun _ -> fail "Drag.metaKey"
    let movementX : t -> int = fun _ -> fail "Drag.movementX"
    let movementY : t -> int = fun _ -> fail "Drag.movementY"
    let pageX : t -> int = fun _ -> fail "Drag.pageX"
    let pageY : t -> int = fun _ -> fail "Drag.pageY"
    let relatedTarget : t -> target_like option = fun _ -> fail "Drag.relatedTarget"
    let screenX : t -> int = fun _ -> fail "Drag.screenX"
    let screenY : t -> int = fun _ -> fail "Drag.screenY"
    let shiftKey : t -> bool = fun _ -> fail "Drag.shiftKey"
    let dataTransfer : t -> target_like = fun _ -> fail "Drag.dataTransfer"
  end
end

module JSX = struct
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

  let bool name jsxName value = Bool (name, jsxName, value)
  let booleanishString name jsxName value = BooleanishString (name, jsxName, value)
  let string name jsxName value = String (name, jsxName, value)
  let style value = Style value
  let int name jsxName value = Int (name, jsxName, value)
  let float name jsxName value = Float (name, jsxName, value)
  let dangerouslyInnerHtml value = DangerouslyInnerHtml value#__html
  let ref value = Ref value
  let event key value = Event (key, value)

  module Event = struct
    let drag key value = event key (Drag value)
    let mouse key value = event key (Mouse value)
    let selection key value = event key (Selection value)
    let touch key value = event key (Touch value)
    let ui key value = event key (UI value)
    let wheel key value = event key (Wheel value)
    let clipboard key value = event key (Clipboard value)
    let composition key value = event key (Composition value)
    let transition key value = event key (Transition value)
    let animation key value = event key (Animation value)
    let pointer key value = event key (Pointer value)
    let keyboard key value = event key (Keyboard value)
    let focus key value = event key (Focus value)
    let form key value = event key (Form value)
    let media key value = event key (Media value)
  end
end

type error = { message : string; stack : Yojson.Basic.t; env : string; digest : string }

module Model = struct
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
  | Text of string
  | Int of int
  | Float of float
  | Static of { prerendered : string; original : element }
  | Writer of {
      emit : Buffer.t -> separators:bool -> render_child:(prev_text:bool -> element -> bool) -> unit;
      original : unit -> element;
    }
  | Fragment of { key : string option; children : element }
  | Empty
  | Provider of { children : element; push : unit -> unit -> unit; async_key : Obj.t Lwt.key; async_value : Obj.t }
  | Consumer of element
  | Suspense of { key : string option; children : element; fallback : element option }

and lower_case_element = { key : string option; tag : string; attributes : JSX.prop list; children : element list }
and client_props = (string * element Model.t) list
and model_value = element Model.t

let forwardRef render ?key:_ props = render props Js.Nullable.null

exception Invalid_children of string

let prop_key (prop : JSX.prop) =
  match prop with
  | Bool (name, _, _) -> name
  | BooleanishString (name, _, _) -> name
  | String (name, _, _) -> name
  | Int (name, _, _) -> name
  | Float (name, _, _) -> name
  | Action (name, _, _) -> name
  | Style _ -> "style"
  | DangerouslyInnerHtml _ -> "dangerouslySetInnerHTML"
  | Ref _ -> "ref"
  | Event (name, _) -> name

let clone_attributes (attributes : JSX.prop list) (new_attributes : JSX.prop list) =
  let key_equals key prop = String.equal (prop_key prop) key in
  let last_new_with_key key =
    List.fold_left (fun acc prop -> if key_equals key prop then Some prop else acc) None new_attributes
  in
  let base =
    List.map
      (fun attr -> match last_new_with_key (prop_key attr) with Some replacement -> replacement | None -> attr)
      attributes
  in
  let rec append_new seen props =
    match props with
    | [] -> []
    | prop :: rest ->
        let key = prop_key prop in
        if List.exists (key_equals key) attributes || List.mem key seen then append_new seen rest
        else
          let winner = match last_new_with_key key with Some last -> last | None -> prop in
          winner :: append_new (key :: seen) rest
  in
  base @ append_new [] new_attributes

let rec has_repeated_key (attributes : JSX.prop list) =
  let rec mem key = function [] -> false | prop :: rest -> String.equal (prop_key prop) key || mem key rest in
  match attributes with [] -> false | prop :: rest -> mem (prop_key prop) rest || has_repeated_key rest

let create_element_with_key ?key tag attributes children =
  let attributes = if has_repeated_key attributes then clone_attributes [] attributes else attributes in
  match Html.is_self_closing_tag tag with
  | true when List.length children > 0 ->
      raise (Invalid_children (Printf.sprintf {|"%s" is a self-closing tag and must not have "children".\n|} tag))
  | true when List.exists (function JSX.DangerouslyInnerHtml _ -> true | _ -> false) attributes ->
      raise
        (Invalid_children
           (Printf.sprintf {|"%s" is a self-closing tag and must not have "dangerouslySetInnerHTML".\n|} tag))
  | true -> Lower_case_element { key; tag; attributes; children = [] }
  | false -> Lower_case_element { key; tag; attributes; children }

let createElement = create_element_with_key ?key:None
let createElementWithKey = create_element_with_key
let component component = component

let isValidElement = function
  | Text _ | Int _ | Float _ | List _ | Array _ | Static_list _ | Empty -> false
  | Lower_case_element _ | Upper_case_component _ | Async_component _ | Client_component _ | Static _ | Writer _
  | Fragment _ | Provider _ | Consumer _ | Suspense _ ->
      true

let jsxKeyed component props ?key () = component ?key props
let jsx (component : 'props component) props = component ?key:None props
let jsxs = jsx
let jsxsKeyed = jsxKeyed

let clone_component_error name =
  Printf.sprintf
    "React.cloneElement: cannot clone '%s'. In server-reason-react, component props are compile-time labelled \
     arguments (and extending them with new props at runtime is not supported). React.cloneElement only works with \
     lowercase DOM elements."
    name

let rec cloneElement element new_attributes =
  match element with
  | Lower_case_element { key; tag; attributes; children } ->
      Lower_case_element { key; tag; attributes = clone_attributes attributes new_attributes; children }
  | Upper_case_component (name, _) -> raise (Invalid_argument (clone_component_error name))
  | Async_component (name, _) -> raise (Invalid_argument (clone_component_error name))
  | Client_component { import_name; _ } -> raise (Invalid_argument (clone_component_error import_name))
  | Static { original; prerendered = _ } -> cloneElement original new_attributes
  | Writer { original; emit = _ } -> cloneElement (original ()) new_attributes
  | Fragment _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Fragment")
  | Text _ | Int _ | Float _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Text element")
  | Empty -> raise (Invalid_argument "React.cloneElement: cannot clone a null element")
  | List _ -> raise (Invalid_argument "React.cloneElement: cannot clone a List")
  | Array _ -> raise (Invalid_argument "React.cloneElement: cannot clone an Array")
  | Static_list _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Static_list")
  | Provider _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Provider")
  | Consumer _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Consumer")
  | Suspense _ -> raise (Invalid_argument "React.cloneElement: cannot clone a Suspense")

module Fragment = struct
  let makeProps ~children () : < children : element > Js.t =
    object
      method children = children
    end

  let make ?key props = Fragment { key; children = props#children }
end

module StrictMode = Fragment

let fragment children = Fragment.make (Fragment.makeProps ~children ())
let string txt = Text txt
let null = Empty
let int i = Int i
let float f = Float f
let array arr = Array arr
let list l = List l

type 'a provider = value:'a -> children:element -> unit -> element

module Context = struct
  type 'a t = {
    current_value : 'a ref;
    async_key : Obj.t Lwt.key;
    provider : 'a provider;
    consumer : children:element -> element;
  }

  let makeProps ~value ~children () : < value : 'a ; children : element > Js.t =
    object
      method value = value
      method children = children
    end

  let provider ctx ?key:_ props = ctx.provider ~value:props#value ~children:props#children ()
end

let createContext (initial_value : 'a) : 'a Context.t =
  let ref_value = { current = initial_value } in
  let async_key = Lwt.new_key () in
  let provider ~value ~children () =
    Provider
      {
        children;
        push =
          (fun () ->
            let prev = ref_value.current in
            ref_value.current <- value;
            fun () -> ref_value.current <- prev);
        async_key;
        async_value = Obj.repr value;
      }
  in
  let consumer ~children = Consumer children in
  { current_value = ref_value; async_key; provider; consumer }

module Suspense = struct
  let or_react_null = function None -> null | Some x -> x

  let makeProps ?children ?fallback () : < fallback : element option ; children : element option > Js.t =
    object
      method fallback = fallback
      method children = children
    end

  let make ?key props = Suspense { key; fallback = props#fallback; children = or_react_null props#children }
end

module Cache = struct
  type fn_entry = Ok of Obj.t | Error of exn

  let same_arg (a : Obj.t) (b : Obj.t) =
    a == b
    || Obj.is_block a && Obj.is_block b
       &&
       let tag_a = Obj.tag a in
       tag_a = Obj.tag b
       && ((tag_a = Obj.string_tag && String.equal (Obj.obj a) (Obj.obj b))
          || (tag_a = Obj.double_tag && Float.equal (Obj.obj a) (Obj.obj b)))

  type fn_cache = (Obj.t * fn_entry) list Stdlib.ref
  type scope = Request | Process
  type errors = Keep | Retry

  type 'a entry = {
    promise : 'a Lwt.t;
    tags : string list;  (** Each tag encoded by [tag_key]. *)
    mutable resolved_at : float option;
    mutable last_used : int;
  }

  type request_entry = Request_entry : 'a Type.Id.t * 'a entry -> request_entry
  type store = { fns : (int, fn_cache) Hashtbl.t; entries : (int * string, request_entry) Hashtbl.t }

  let store_key : store Lwt.key = Lwt.new_key ()
  let fn_id_counter : int Stdlib.ref = Stdlib.ref 0
  let new_store () = { fns = Hashtbl.create 16; entries = Hashtbl.create 16 }
  let current_store () = Lwt.get store_key
  let request_scope run = Lwt.with_value store_key (Some (new_store ())) run

  let join_or_open run =
    match current_store () with Some _ -> run () | None -> Lwt.with_value store_key (Some (new_store ())) run

  let with_request_cache run = join_or_open run
  let with_request_cache_async run = join_or_open run

  type local = Local : 'a Type.Id.t * 'a -> local

  let locals_key : local list Lwt.key = Lwt.new_key ()

  let keep_request_scope run =
    match (current_store (), Lwt.get locals_key) with
    | None, None -> run
    | store, locals ->
        fun argument ->
          Lwt.with_value store_key store (fun () -> Lwt.with_value locals_key locals (fun () -> run argument))

  module Local = struct
    type 'a t = 'a Type.Id.t

    let make () = Type.Id.make ()

    let get (type a) (id : a t) : a option =
      let find (Local (other, value)) : a option =
        match Type.Id.provably_equal id other with Some Type.Equal -> Some value | None -> None
      in
      List.find_map find (Option.value (Lwt.get locals_key) ~default:[])

    let with_value id value run =
      let locals = Option.value (Lwt.get locals_key) ~default:[] in
      Lwt.with_value locals_key (Some (Local (id, value) :: locals)) run
  end

  exception Timeout of string

  type 'a t = {
    name : string;
    scope : scope;
    ttl : float option;
    timeout : float option;
    max : int;
    errors : errors;
    id : 'a Type.Id.t;
    process : (string, 'a entry) Hashtbl.t;
  }

  type any_cache = Any : 'a t -> any_cache

  let process_caches : any_cache list Stdlib.ref = Stdlib.ref []
  let use_counter = Stdlib.ref 0

  let next_use () =
    incr use_counter;
    !use_counter

  let name cache = cache.name

  let make ~name ?(scope = Request) ?ttl ?(max = 1000) ?errors ?timeout () =
    (match (scope, ttl) with
    | Request, Some _ -> invalid_arg ("React.Cache.make: ~ttl needs ~scope:Process, in " ^ name)
    | Process, Some ttl when not (ttl > 0.) -> invalid_arg ("React.Cache.make: ~ttl must be positive, in " ^ name)
    | _ -> ());
    (match timeout with
    | Some timeout when not (timeout > 0.) -> invalid_arg ("React.Cache.make: ~timeout must be positive, in " ^ name)
    | _ -> ());
    if max < 1 then invalid_arg ("React.Cache.make: ~max must be at least 1, in " ^ name);
    let errors =
      match (errors, scope) with Some errors, _ -> errors | None, Request -> Keep | None, Process -> Retry
    in
    let cache = { name; scope; ttl; timeout; max; errors; id = Type.Id.make (); process = Hashtbl.create 16 } in
    (match scope with Process -> process_caches := Any cache :: !process_caches | Request -> ());
    cache

  let start cache run =
    let promise = Lwt.apply run () in
    match (cache.timeout, Lwt.state promise) with
    | Some seconds, Lwt.Sleep ->
        Lwt.pick [ promise; Lwt.bind (Lwt_unix.sleep seconds) (fun () -> Lwt.fail (Timeout cache.name)) ]
    | _ -> promise

  (* A caller that reacts to a failure can call again before [watch] has removed the entry. *)
  let usable cache entry =
    match (cache.errors, Lwt.state entry.promise, cache.ttl, entry.resolved_at) with
    | Retry, Lwt.Fail _, _, _ -> false
    | _, _, Some ttl, Some resolved_at -> Unix.gettimeofday () -. resolved_at < ttl
    | _ -> true

  (* Store the entry before watching the promise: a promise that already failed runs [forget] at once, and [forget]
     must find the entry to remove it. *)
  let watch cache entry ~forget =
    let resolved () = entry.resolved_at <- Some (Unix.gettimeofday ()) in
    Lwt.on_any entry.promise
      (fun _ -> resolved ())
      (fun _ ->
        resolved ();
        match cache.errors with Retry -> forget () | Keep -> ())

  let find_request (type a) (cache : a t) store slot : a entry option =
    match Hashtbl.find_opt store.entries slot with
    | Some (Request_entry (id, entry)) -> (
        match Type.Id.provably_equal id cache.id with Some Type.Equal -> Some entry | None -> None)
    | None -> None

  let run_request cache store ~key ~tags run =
    let slot = (Type.Id.uid cache.id, key) in
    match find_request cache store slot with
    | Some entry when usable cache entry -> Lwt.protected entry.promise
    | Some _ | None ->
        let entry = { promise = start cache run; tags; resolved_at = None; last_used = 0 } in
        Hashtbl.replace store.entries slot (Request_entry (cache.id, entry));
        watch cache entry ~forget:(fun () ->
            match find_request cache store slot with
            | Some stored when stored == entry -> Hashtbl.remove store.entries slot
            | _ -> ());
        Lwt.protected entry.promise

  let evict_least_recent cache =
    let oldest =
      Hashtbl.fold
        (fun key entry oldest ->
          match oldest with
          | Some (_, last_used) when last_used <= entry.last_used -> oldest
          | _ -> Some (key, entry.last_used))
        cache.process None
    in
    Option.iter (fun (key, _) -> Hashtbl.remove cache.process key) oldest

  let run_process cache ~key ~tags run =
    match Hashtbl.find_opt cache.process key with
    | Some entry when usable cache entry ->
        entry.last_used <- next_use ();
        Lwt.protected entry.promise
    | _ ->
        Hashtbl.remove cache.process key;
        if Hashtbl.length cache.process >= cache.max then evict_least_recent cache;
        (* A shared entry must not see the request that happened to start it. *)
        let promise =
          Lwt.with_value store_key None (fun () -> Lwt.with_value locals_key None (fun () -> start cache run))
        in
        let entry = { promise; tags; resolved_at = None; last_used = next_use () } in
        Hashtbl.replace cache.process key entry;
        watch cache entry ~forget:(fun () ->
            match Hashtbl.find_opt cache.process key with
            | Some stored when stored == entry -> Hashtbl.remove cache.process key
            | _ -> ());
        Lwt.protected promise

  (* A tag is any polymorphic variant. [tag_key] encodes its runtime value into a string, so two tags are equal when
     their encodings are equal. The encoding is a snapshot: it never keeps the value, so mutating a payload later
     changes nothing. Values that have no structural equality (closures, objects, lazy values, custom blocks such as
     int64) raise [Invalid_argument] here, at [run] or [expire], and never when [expire] compares stored tags. A
     cyclic or very large payload hits [tag_key_budget] and raises too. *)
  let tag_key_budget = 10_000

  let tag_key ~caller (tag : Obj.t) =
    let buffer = Buffer.create 32 in
    let budget = Stdlib.ref tag_key_budget in
    let unsupported what =
      invalid_arg
        (Printf.sprintf "React.Cache.%s: a tag payload holds %s. Use ints, strings, floats and immutable data" caller
           what)
    in
    (* [0.] and [-0.] are one tag, as [0. = -0.]; a NaN equals itself, as with [compare]. *)
    let add_float float = Buffer.add_string buffer (Printf.sprintf "%h;" (if float = 0. then 0. else float)) in
    let rec encode value =
      decr budget;
      if !budget < 0 then unsupported "a cyclic or too large value";
      if Obj.is_int value then (
        Buffer.add_char buffer 'i';
        Buffer.add_string buffer (string_of_int (Obj.obj value : int));
        Buffer.add_char buffer ';')
      else
        let tag = Obj.tag value in
        if tag = Obj.string_tag then (
          let text : string = Obj.obj value in
          Buffer.add_char buffer 's';
          Buffer.add_string buffer (string_of_int (String.length text));
          Buffer.add_char buffer ':';
          Buffer.add_string buffer text)
        else if tag = Obj.double_tag then (
          Buffer.add_char buffer 'd';
          add_float (Obj.obj value))
        else if tag = Obj.double_array_tag then (
          let floats : float array = Obj.obj value in
          Buffer.add_string buffer (Printf.sprintf "f%d(" (Array.length floats));
          Array.iter add_float floats;
          Buffer.add_char buffer ')')
        else if tag = Obj.closure_tag || tag = Obj.infix_tag then unsupported "a function"
        else if tag = Obj.object_tag then unsupported "an object"
        else if tag = Obj.lazy_tag || tag = Obj.forward_tag then unsupported "a lazy value"
        else if tag >= Obj.no_scan_tag then unsupported "an abstract or custom value (for example int64)"
        else
          let size = Obj.size value in
          Buffer.add_string buffer (Printf.sprintf "b%d,%d(" tag size);
          for index = 0 to size - 1 do
            encode (Obj.field value index)
          done;
          Buffer.add_char buffer ')'
    in
    encode tag;
    Buffer.contents buffer

  let run cache ~key ?(tags = []) run =
    let tags = List.map (fun tag -> tag_key ~caller:"run" (Obj.repr tag)) tags in
    match cache.scope with
    | Process -> run_process cache ~key ~tags run
    | Request -> (
        match current_store () with None -> Lwt.apply run () | Some store -> run_request cache store ~key ~tags run)

  let expire ~tag =
    let tag = tag_key ~caller:"expire" (Obj.repr tag) in
    let tagged tags = List.exists (String.equal tag) tags in
    List.iter
      (fun (Any cache) ->
        Hashtbl.filter_map_inplace (fun _ entry -> if tagged entry.tags then None else Some entry) cache.process)
      !process_caches;
    match current_store () with
    | None -> ()
    | Some store ->
        Hashtbl.filter_map_inplace
          (fun _ (Request_entry (_, entry) as stored) -> if tagged entry.tags then None else Some stored)
          store.entries

  module Key = struct
    type 'a t = 'a -> string

    let part value = string_of_int (String.length value) ^ ":" ^ value
    let unit () = ""
    let string value = value
    let int = string_of_int
    let bool value = if value then "t" else "f"
    let float value = Printf.sprintf "%h" value
    let int64 = Int64.to_string
    let char value = String.make 1 value
    let option key = function None -> "N" | Some value -> "S" ^ key value
    let list key values = String.concat "" (List.map (fun value -> part (key value)) values)
    let array key values = list key (Array.to_list values)
    let parts values = String.concat "" (List.map part values)
  end
end

let memo component = component
let memoCustomCompareProps component _compare = component

let cache fn =
  let fn_id = !Cache.fn_id_counter in
  Cache.fn_id_counter := fn_id + 1;
  fun arg ->
    match Cache.current_store () with
    | None -> fn arg
    | Some store -> (
        let fn_cache =
          match Hashtbl.find_opt store.fns fn_id with
          | Some cache -> cache
          | None ->
              let cache = ref [] in
              Hashtbl.add store.fns fn_id cache;
              cache
        in
        let arg_key = Obj.repr arg in
        match List.find_opt (fun (key, _) -> Cache.same_arg key arg_key) !fn_cache with
        | Some (_, Cache.Ok value) -> Obj.obj value
        | Some (_, Cache.Error error) -> raise error
        | None -> (
            try
              let result = fn arg in
              fn_cache := (arg_key, Cache.Ok (Obj.repr result)) :: !fn_cache;
              result
            with exn ->
              fn_cache := (arg_key, Cache.Error exn) :: !fn_cache;
              raise exn))

let useContext (context : 'a Context.t) =
  match Lwt.get context.async_key with Some v -> (Obj.obj v : 'a) | None -> context.current_value.current

let useState (make_initial_value : unit -> 'state) =
  let initial_value : 'state = make_initial_value () in
  let setState (fn : 'state -> 'state) =
    let _ = fn initial_value in
    ()
  in
  (initial_value, setState)

type ('input, 'output) callback = 'input -> 'output
type ('input, 'output) callbackAsync = 'input -> 'output Js.Promise.t

let useSyncExternalStore ~subscribe:_ ~getSnapshot = getSnapshot ()
let useSyncExternalStoreWithServer ~subscribe:_ ~getSnapshot:_ ~getServerSnapshot = getServerSnapshot ()

module Tree_context = struct
  type t = { id : int; overflow : string }

  let empty = { id = 1; overflow = "" }

  let clz32 x =
    if x = 0 then 32
    else
      let n = Stdlib.ref 0 in
      let v = Stdlib.ref x in
      if !v land 0xFFFF0000 = 0 then (
        n := !n + 16;
        v := !v lsl 16);
      if !v land 0xFF000000 = 0 then (
        n := !n + 8;
        v := !v lsl 8);
      if !v land 0xF0000000 = 0 then (
        n := !n + 4;
        v := !v lsl 4);
      if !v land 0xC0000000 = 0 then (
        n := !n + 2;
        v := !v lsl 2);
      if !v land 0x80000000 = 0 then n := !n + 1;
      !n

  let get_bit_length n = 32 - clz32 n
  let get_leading_bit id = 1 lsl (get_bit_length id - 1)

  let int_to_base32 n =
    if n = 0 then "0"
    else
      let digits = "0123456789abcdefghijklmnopqrstuv" in
      let buf = Buffer.create 8 in
      let rec go n =
        if n > 0 then begin
          go (n / 32);
          Buffer.add_char buf (String.get digits (n mod 32))
        end
      in
      go n;
      Buffer.contents buf

  let get_tree_id ctx =
    let overflow = ctx.overflow in
    let id_with_leading_bit = ctx.id in
    let id = id_with_leading_bit land lnot (get_leading_bit id_with_leading_bit) in
    int_to_base32 id ^ overflow

  let push base_ctx ~total_children ~index =
    let base_id_with_leading_bit = base_ctx.id in
    let base_overflow = base_ctx.overflow in
    let base_length = get_bit_length base_id_with_leading_bit - 1 in
    let base_id = base_id_with_leading_bit land lnot (1 lsl base_length) in
    let slot = index + 1 in
    let length = get_bit_length total_children + base_length in
    if length > 30 then begin
      let number_of_overflow_bits = base_length - (base_length mod 5) in
      let new_overflow_bits = (1 lsl number_of_overflow_bits) - 1 in
      let new_overflow = int_to_base32 (base_id land new_overflow_bits) in
      let rest_of_base_id = base_id asr number_of_overflow_bits in
      let rest_of_base_length = base_length - number_of_overflow_bits in
      let rest_of_length = get_bit_length total_children + rest_of_base_length in
      let rest_of_new_bits = slot lsl rest_of_base_length in
      let id = rest_of_new_bits lor rest_of_base_id in
      let overflow = new_overflow ^ base_overflow in
      { id = (1 lsl rest_of_length) lor id; overflow }
    end
    else
      let new_bits = slot lsl base_length in
      let id = new_bits lor base_id in
      { id = (1 lsl length) lor id; overflow = base_overflow }
end

let current_tree_context : Tree_context.t Stdlib.ref = Stdlib.ref Tree_context.empty
let local_id_counter : int Stdlib.ref = Stdlib.ref 0
let did_render_id_hook : bool Stdlib.ref = Stdlib.ref false
let identifier_prefix : string option Stdlib.ref = Stdlib.ref None

let reset_component_id_state (ctx : Tree_context.t) =
  current_tree_context := ctx;
  local_id_counter := 0;
  did_render_id_hook := false

let check_did_render_id_hook () = !did_render_id_hook

let reset_id_rendering ?prefix () =
  current_tree_context := Tree_context.empty;
  local_id_counter := 0;
  did_render_id_hook := false;
  identifier_prefix := prefix

let id_start = "\xc2\xab"
let id_end = "\xc2\xbb"

let useId () =
  let tree_id = Tree_context.get_tree_id !current_tree_context in
  let local_id = !local_id_counter in
  local_id_counter := local_id + 1;
  did_render_id_hook := true;
  match (!identifier_prefix, local_id > 0) with
  | None, false -> Printf.sprintf "%sR%s%s" id_start tree_id id_end
  | None, true -> Printf.sprintf "%sR%sH%s%s" id_start tree_id (Tree_context.int_to_base32 local_id) id_end
  | Some prefix, false -> Printf.sprintf "%s%sR%s%s" id_start prefix tree_id id_end
  | Some prefix, true ->
      Printf.sprintf "%s%sR%sH%s%s" id_start prefix tree_id (Tree_context.int_to_base32 local_id) id_end

let useMemo fn = fn ()
let useMemo0 fn = fn ()
let useMemo1 fn _ = fn ()
let useMemo2 fn _ = fn ()
let useMemo3 fn _ = fn ()
let useMemo4 fn _ = fn ()
let useMemo5 fn _ = fn ()
let useMemo6 fn _ = fn ()
let useMemo7 fn _ = fn ()
let useCallback fn = fn
let useCallback0 fn = fn
let useCallback1 fn _ = fn
let useCallback2 fn _ = fn
let useCallback3 fn _ = fn
let useCallback4 fn _ = fn
let useCallback5 fn _ = fn
let useCallback6 fn _ = fn
let useCallback7 fn _ = fn
let useReducer _ s = (s, fun _ -> ())
let useReducerWithMapState _ s mapper = (mapper s, fun _ -> ())
let useEffect _ = ()
let useEffect0 _ = ()
let useEffect1 _ _ = ()
let useEffect2 _ _ = ()
let useEffect3 _ _ = ()
let useEffect4 _ _ = ()
let useEffect5 _ _ = ()
let useEffect6 _ _ = ()
let useEffect7 _ _ = ()
let useInsertionEffect _ = ()
let useInsertionEffect0 _ = ()
let useInsertionEffect1 _ _ = ()
let useInsertionEffect2 _ _ = ()
let useInsertionEffect3 _ _ = ()
let useInsertionEffect4 _ _ = ()
let useInsertionEffect5 _ _ = ()
let useInsertionEffect6 _ _ = ()
let useInsertionEffect7 _ _ = ()
let useLayoutEffect _ = ()
let useLayoutEffect0 _ = ()
let useLayoutEffect1 _ _ = ()
let useLayoutEffect2 _ _ = ()
let useLayoutEffect3 _ _ = ()
let useLayoutEffect4 _ _ = ()
let useLayoutEffect5 _ _ = ()
let useLayoutEffect6 _ _ = ()
let useLayoutEffect7 _ _ = ()
let useImperativeHandle0 _ _ = ()
let useImperativeHandle1 _ _ _ = ()
let useImperativeHandle2 _ _ _ = ()
let useImperativeHandle3 _ _ _ = ()
let useImperativeHandle4 _ _ _ = ()
let useImperativeHandle5 _ _ _ = ()
let useImperativeHandle6 _ _ _ = ()
let useImperativeHandle7 _ _ _ = ()

module Uncurried = struct
  type ('input, 'output) callback = ('input -> 'output) Js.Fn.arity1

  let wrap callback = { Js.Fn.i1 = callback }

  let useState make_initial_value =
    let state, set_state = useState make_initial_value in
    (state, wrap set_state)

  let useReducer reducer state =
    let state, dispatch = useReducer reducer state in
    (state, wrap dispatch)

  let useReducerWithMapState reducer state mapper =
    let state, dispatch = useReducerWithMapState reducer state mapper in
    (state, wrap dispatch)

  let useCallback callback = wrap callback
  let useCallback0 callback = wrap callback
  let useCallback1 callback _ = wrap callback
  let useCallback2 callback _ = wrap callback
  let useCallback3 callback _ = wrap callback
  let useCallback4 callback _ = wrap callback
  let useCallback5 callback _ = wrap callback
  let useCallback6 callback _ = wrap callback
  let useCallback7 callback _ = wrap callback
end

module Children = struct
  let escape_key key =
    let buf = Buffer.create (String.length key + 4) in
    String.iter
      (function '=' -> Buffer.add_string buf "=0" | ':' -> Buffer.add_string buf "=2" | c -> Buffer.add_char buf c)
      key;
    Buffer.contents buf

  let escape_user_key key =
    let buf = Buffer.create (String.length key + 2) in
    let last = String.length key - 1 in
    String.iteri
      (fun i c ->
        Buffer.add_char buf c;
        if c = '/' && (i = last || key.[i + 1] <> '/') then Buffer.add_char buf '/')
      key;
    Buffer.contents buf

  let rec base36 n =
    let digit d = String.make 1 (Char.chr (if d < 10 then 48 + d else 87 + d)) in
    if n < 36 then digit n else base36 (n / 36) ^ digit (n mod 36)

  let rec key_of = function
    | Lower_case_element { key; _ } | Client_component { key; _ } | Suspense { key; _ } | Fragment { key; _ } -> key
    | Static { original; _ } -> key_of original
    | Writer { original; _ } -> key_of (original ())
    | _ -> None

  let rec with_key key = function
    | Lower_case_element element -> Lower_case_element { element with key = Some key }
    | Client_component component -> Client_component { component with key = Some key }
    | Suspense suspense -> Suspense { suspense with key = Some key }
    | Fragment fragment -> Fragment { fragment with key = Some key }
    | Static static -> Static { static with original = with_key key static.original }
    | Writer writer -> Writer { writer with original = (fun () -> with_key key (writer.original ())) }
    | Upper_case_component (name, render) -> Upper_case_component (name, fun () -> with_key_path key (render ()))
    | Async_component (name, render) -> Async_component (name, fun () -> Lwt.map (with_key_path key) (render ()))
    | element -> element

  and with_key_path path element =
    match element with
    | Fragment { key = None; children } -> with_key_path path children
    | List _ | Array _ | Static_list _ -> Fragment { key = Some path; children = element }
    | element -> (
        match key_of element with Some key -> with_key (path ^ "," ^ key) element | None -> with_key path element)

  let element_key index element = match key_of element with Some key -> "$" ^ escape_key key | None -> base36 index

  let map_into element fn =
    let mapped = ref [] in
    let rec visit ~prefix ~name fn = function
      | List members | Static_list members -> visit_members ~prefix ~name fn members
      | Array members -> visit_members ~prefix ~name fn (Array.to_list members)
      | child -> (
          let child_key = if name = "" then "." ^ element_key 0 child else name in
          match fn child with
          | (List _ | Array _ | Static_list _) as result ->
              visit ~prefix:(escape_user_key child_key ^ "/") ~name:"" Fun.id result
          | Empty -> ()
          | result ->
              let key =
                match key_of result with
                | Some key when key_of child <> Some key -> prefix ^ escape_user_key key ^ "/" ^ child_key
                | Some _ | None -> prefix ^ child_key
              in
              mapped := with_key key result :: !mapped)
    and visit_members ~prefix ~name fn members =
      let separator = if name = "" then "." else name ^ ":" in
      List.iteri (fun index member -> visit ~prefix ~name:(separator ^ element_key index member) fn member) members
    in
    visit ~prefix:"" ~name:"" fn element;
    Static_list (List.rev !mapped)

  let mapWithIndex element fn =
    match element with
    | Empty -> Empty
    | element ->
        let count = ref 0 in
        map_into element (fun child ->
            let index = !count in
            incr count;
            fn child index)

  let map element fn = mapWithIndex element (fun child _ -> fn child)

  let forEach element fn =
    match element with
    | List children | Static_list children -> List.iter fn children
    | Array children -> Array.iter fn children
    | _ ->
        let _ = fn element in
        ()

  let forEachWithIndex element fn =
    match element with
    | List children | Static_list children -> List.iteri (fun index element -> fn element index) children
    | Array children -> Array.iteri (fun index element -> fn element index) children
    | _ ->
        let _ = fn element 0 in
        ()

  let count element =
    match element with
    | List children | Static_list children -> List.length children
    | Array children -> Array.length children
    | Empty -> 0
    | _ -> 1

  let only element =
    match element with
    | List (child :: _) | Static_list (child :: _) -> child
    | List [] | Static_list [] -> raise (Invalid_argument "Expected at least one child")
    | Array children ->
        if Array.length children >= 1 then Array.get children 0
        else raise (Invalid_argument "Expected at least one child")
    | _ -> element

  let toArray element = [| element |]
end

let setDisplayName _ _ = ()
let displayName _ = None
let startTransition callback = callback ()
let useTransition () = (false, fun (_cb : unit -> unit) -> ())

let useTransitionAsync () =
  ( false,
    fun callback ->
      callback ();
      Js.Promise.resolve () )

let act callback = callback () |> Js.Promise.resolve
let actAsync callback = callback ()
let useDebugValue _ ?format:_ () = ()
let useDeferredValue value = value

type any_promise = Any_promise : 'a Lwt.t -> any_promise

exception Suspend of any_promise

let suspend promise = raise (Suspend (Any_promise promise))

type promise_replay = { mutable replayed : any_promise list; mutable used : any_promise list }

let promise_replay : promise_replay option Stdlib.ref = Stdlib.ref None

let call_with_promise_replay replayed component =
  let previous = !promise_replay in
  let state = { replayed; used = [] } in
  promise_replay := Some state;
  match component () with
  | value ->
      promise_replay := previous;
      Ok value
  | exception Suspend promise ->
      promise_replay := previous;
      Error (promise, List.rev state.used)
  | exception exn ->
      promise_replay := previous;
      raise exn

module Experimental = struct
  type formAction = unit

  let usePromise (type a) (promise : a Lwt.t) : a =
    let promise =
      match !promise_replay with
      | None -> promise
      | Some state ->
          let promise =
            match state.replayed with
            | [] -> promise
            | Any_promise earlier :: rest ->
                state.replayed <- rest;
                (Obj.magic earlier : a Lwt.t)
          in
          state.used <- Any_promise promise :: state.used;
          promise
    in
    match Lwt.state promise with Sleep -> suspend promise | Fail e -> raise e | Return v -> v

  let promise = usePromise
  let useContext = useContext
  let useOptimistic state _update = (state, fun _ -> ())
  let useTransitionAsync () = (false, fun callback -> callback ())
  let useActionState _action state = (state, (), false)
end
