let unreserved = function
  | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '-' | '_' | '.' | '!' | '~' | '*' | '\'' | '(' | ')' -> true
  | _ -> false

let encode value =
  let buffer = Buffer.create (String.length value) in
  String.iter
    (fun character ->
      if unreserved character then Buffer.add_char buffer character
      else Buffer.add_string buffer (Printf.sprintf "%%%02X" (Char.code character)))
    value;
  Buffer.contents buffer

let native search =
  match Query.parse search with Ok values -> Ok values | Error Query.QueryTooLong -> Error "too long"

let shared search =
  match
    SearchParse.parse ~text:Fun.id ~slice:(fun value start stop -> String.sub value start (stop - start)) search
  with
  | Ok values -> Ok values
  | Error SearchParse.QueryTooLong -> Error "too long"

let check name parse =
  match SearchParseCases.failures ~parse ~encode with
  | [] -> ()
  | failures -> failwith (name ^ " differs from the case table: " ^ String.concat ", " failures)

let () =
  check "native Query.parse" native;
  check "shared SearchParse on native" shared
