open Test_renderToStream

let writer_with_async_suspense_in_stream () =
  let child () =
    mk_suspense ~fallback:(React.string "Loading")
      ~children:(deffered_component ~seconds:0. ~children:(React.string "Done") ())
      ()
  in
  let app =
    React.Writer
      {
        emit =
          (fun buf ~separators:_ ~render_child ->
            Buffer.add_string buf "<div>";
            let (_ : bool) = render_child ~prev_text:false (child ()) in
            Buffer.add_string buf "</div>");
        original = (fun () -> React.createElement "div" [] [ child () ]);
      }
  in
  let%lwt stream, _abort = ReactDOM.renderToStream app in
  assert_stream stream
    [
      "<div><!--$?--><template id=\"B:0\"></template>Loading<!--/$--></div>";
      "<div hidden id=\"S:0\"><div>Sleep 0. seconds<!-- -->, <!-- -->Done</div></div>";
      "<script>function \
       $RC(a,b){a=document.getElementById(a);b=document.getElementById(b);b.parentNode.removeChild(b);if(a){a=a.previousSibling;var \
       f=a.parentNode,c=a.nextSibling,e=0;do{if(c&&8===c.nodeType){var d=c.data;if(\"/$\"===d)if(0===e)break;else \
       e--;else\"$\"!==d&&\"$?\"!==d&&\"$!\"!==d||e++}d=c.nextSibling;f.removeChild(c);c=d}while(c);for(;b.firstChild;)f.insertBefore(b.firstChild,c);a.data=\"$\";a._reactRetry&&a._reactRetry()}}$RC('B:0','S:0')</script>";
    ]

module Reads = struct
  let make ~promise ~renders () =
    incr renders;
    span ~children:[ React.string (React.Experimental.usePromise promise) ] () [@JSX]
  [@@react.component]
end

module Counted = struct
  let make ~renders () =
    incr renders;
    span ~children:[ React.string "Before" ] () [@JSX]
  [@@react.component]
end

module Throws = struct
  let make () = raise (Failure "boom") [@@react.component]
end

let assert_writer element =
  match element with React.Writer _ -> () | _ -> Alcotest.fail "the PPX should compile this element to a Writer"

let jsx_writer_with_suspending_child_in_stream () =
  let promise = Lwt.map (fun () -> "Done") (Lwt.pause ()) in
  let renders = ref 0 in
  let app =
    (div
       ~children:
         [
           (React.Suspense.createElement ~fallback:(React.string "Loading")
              ~children:[ (Reads.createElement ~promise ~renders () [@JSX]) ]
              () [@JSX]);
         ]
       () [@JSX])
  in
  assert_writer app;
  let%lwt stream, _abort = ReactDOM.renderToStream app in
  let%lwt () =
    assert_chunks stream
      [
        "<div><!--$?--><template id=\"B:0\"></template>Loading<!--/$--></div>";
        "<div hidden id=\"S:0\"><span>Done</span></div>";
        "<script>$RC('B:0','S:0')</script>";
      ]
  in
  Alcotest.(check int) "suspending child renders on suspend and on resume" 2 !renders;
  Lwt.return ()

let jsx_writer_renders_siblings_before_suspense_once () =
  let promise = Lwt.map (fun () -> "Done") (Lwt.pause ()) in
  let reads_renders = ref 0 in
  let sibling_renders = ref 0 in
  let app =
    (div
       ~children:
         [
           (Counted.createElement ~renders:sibling_renders () [@JSX]);
           (React.Suspense.createElement ~fallback:(React.string "Loading")
              ~children:[ (Reads.createElement ~promise ~renders:reads_renders () [@JSX]) ]
              () [@JSX]);
         ]
       () [@JSX])
  in
  assert_writer app;
  let%lwt stream, _abort = ReactDOM.renderToStream app in
  let%lwt () =
    assert_chunks stream
      [
        "<div><span>Before</span><!--$?--><template id=\"B:0\"></template>Loading<!--/$--></div>";
        "<div hidden id=\"S:0\"><span>Done</span></div>";
        "<script>$RC('B:0','S:0')</script>";
      ]
  in
  Alcotest.(check int) "sibling before the boundary renders once" 1 !sibling_renders;
  Alcotest.(check int) "suspending child renders on suspend and on resume" 2 !reads_renders;
  Lwt.return ()

let jsx_writer_with_throwing_child_in_stream () =
  let app =
    (div
       ~children:
         [
           (React.Suspense.createElement ~fallback:(React.string "Loading")
              ~children:[ (Throws.createElement () [@JSX]) ]
              () [@JSX]);
         ]
       () [@JSX])
  in
  assert_writer app;
  let%lwt stream, _abort = ReactDOM.renderToStream ~env:`Prod app in
  assert_chunks stream [ "<div><!--$!--><template></template>Loading<!--/$--></div>" ]

let jsx_writer_with_text_around_suspense_in_stream () =
  let app =
    (div
       ~children:
         [
           React.string "a";
           (React.Suspense.createElement ~fallback:(React.string "Loading") ~children:[ React.string "b" ] () [@JSX]);
           React.string "c";
         ]
       () [@JSX])
  in
  assert_writer app;
  let%lwt stream, _abort = ReactDOM.renderToStream app in
  assert_chunks stream [ "<div>a<!--$-->b<!--/$-->c</div>" ]

let late_failing_app () =
  mk_suspense ~fallback:(React.string "Loading")
    ~children:
      (React.Async_component
         ( "late_failing_async",
           fun () ->
             let%lwt () = Lwt_unix.sleep 0.005 in
             Lwt.fail (Failure "late failure") ))
    ()

let suspense_with_promise_that_rejects_after_flush () =
  let previous = Printexc.backtrace_status () in
  Printexc.record_backtrace false;
  let%lwt (first_chunk, remaining), async_exceptions =
    with_async_exception_hook (fun () ->
        let%lwt stream, _abort =
          ReactDOM.renderToStream ~env:`Dev (React.Upper_case_component ("app", late_failing_app))
        in
        let%lwt first_chunk = Lwt_stream.get stream in
        let%lwt remaining = Lwt_stream.to_list stream in
        Lwt.return (first_chunk, remaining))
  in
  Printexc.record_backtrace previous;
  (match first_chunk with
  | Some chunk -> assert_string chunk "<!--$?--><template id=\"B:0\"></template>Loading<!--/$-->"
  | None -> Alcotest.fail "Expected the shell chunk with the fallback");
  assert_list Alcotest.string remaining
    [
      "<script>$RX=function(b,c,d,e,f){var \
       a=document.getElementById(b);a&&(b=a.previousSibling,b.data=\"$!\",a=a.dataset,c&&(a.dgst=c),d&&(a.msg=d),e&&(a.stck=e),f&&(a.cstck=f),b._reactRetry&&b._reactRetry())};;$RX(\"B:0\",\"\",\"Switched \
       to client rendering because the server rendering errored:\\n\\nFailure(\\\"late failure\\\")\")</script>";
    ];
  assert_list Alcotest.string async_exceptions [];
  Lwt.return ()

let suspense_rejects_after_flush_in_prod () =
  let%lwt stream, _abort = ReactDOM.renderToStream ~env:`Prod (React.Upper_case_component ("app", late_failing_app)) in
  let%lwt first_chunk = Lwt_stream.get stream in
  let%lwt remaining = Lwt_stream.to_list stream in
  (match first_chunk with
  | Some chunk -> assert_string chunk "<!--$?--><template id=\"B:0\"></template>Loading<!--/$-->"
  | None -> Alcotest.fail "Expected the shell chunk with the fallback");
  assert_list Alcotest.string remaining
    [
      "<script>$RX=function(b,c,d,e,f){var \
       a=document.getElementById(b);a&&(b=a.previousSibling,b.data=\"$!\",a=a.dataset,c&&(a.dgst=c),d&&(a.msg=d),e&&(a.stck=e),f&&(a.cstck=f),b._reactRetry&&b._reactRetry())};;$RX(\"B:0\",\"\")</script>";
    ];
  Lwt.return ()

let tests =
  [
    test "writer_with_async_suspense_in_stream" writer_with_async_suspense_in_stream;
    test "jsx_writer_with_suspending_child_in_stream" jsx_writer_with_suspending_child_in_stream;
    test "jsx_writer_renders_siblings_before_suspense_once" jsx_writer_renders_siblings_before_suspense_once;
    test "jsx_writer_with_throwing_child_in_stream" jsx_writer_with_throwing_child_in_stream;
    test "jsx_writer_with_text_around_suspense_in_stream" jsx_writer_with_text_around_suspense_in_stream;
    test "suspense_with_promise_that_rejects_after_flush" suspense_with_promise_that_rejects_after_flush;
    test "suspense_rejects_after_flush_in_prod" suspense_rejects_after_flush_in_prod;
  ]
