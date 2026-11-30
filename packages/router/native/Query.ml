type error = SearchParse.error = QueryTooLong

let parse search = SearchParse.parse ~text:Fun.id ~slice:Url.slice search
