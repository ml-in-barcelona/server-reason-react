switch (SearchKeyCases.failures(SearchKey.isCurrent)) {
| [] => ()
| names =>
  failwith(
    "native and shared isCurrent answers differ: "
    ++ String.concat(", ", names),
  )
};

switch (SearchKeyCases.activeFailures(SearchKey.isActive)) {
| [] => ()
| names =>
  failwith("native isActive answers differ: " ++ String.concat(", ", names))
};
