let pattern = Generated.pattern("/s/:v<string>");

let encodeSegment = value => {
  let href =
    RouterRuntime.href(
      Generated.destinationFromPattern(
        ~pattern,
        ~parameters=[("v", value)],
        ~search=[],
      ),
    );
  String.sub(href, 3, String.length(href) - 3);
};

let platform: UrlCases.platform = {
  text: Search.utf8Text,
  encodeSearch: Generated.encodeSearch,
  parseSearch: search => Result.to_option(Search.parse(search)),
  encodeSegment,
  decodeSegment: segment =>
    Url.decodeSegment(segment)
    |> Result.to_option
    |> Option.map(Search.utf8Text),
};

UrlCases.run(platform, print_endline);
