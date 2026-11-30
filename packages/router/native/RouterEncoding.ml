type pattern = RouterPattern.t

let wellFormed value =
  if RouterPattern.validUtf8 value then value
  else
    let length = String.length value in
    let buffer = Buffer.create length in
    let rec loop index =
      if index < length then (
        let decoded = String.get_utf_8_uchar value index in
        Buffer.add_utf_8_uchar buffer
          (if Uchar.utf_decode_is_valid decoded then Uchar.utf_decode_uchar decoded else Uchar.rep);
        loop (index + Uchar.utf_decode_length decoded))
    in
    loop 0;
    Buffer.contents buffer

let encode value = Js.Global.encodeURIComponent (wellFormed value)
let encodeSegment = encode

let pattern path =
  match RouterPattern.parseTemplate path with
  | Ok pattern -> pattern
  | Error _ -> invalid_arg ("invalid generated route pattern " ^ path)

let encodeSearch search =
  search
  |> List.sort (fun (left, _) (right, _) -> String.compare left right)
  |> List.concat_map (fun (name, values) -> List.map (fun value -> encode name ^ "=" ^ encode value) values)
  |> String.concat "&"

let destinationFromPattern ~pattern ~parameters ~search =
  RouterTypes.renderDestination ~pattern ~parameters ~search ~encodeParameter:encodeSegment ~encodeSearch

let withHash = RouterTypes.destinationWithHash ~encode
