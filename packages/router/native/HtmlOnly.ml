let key : bool Lwt.key = Lwt.new_key ()
let enabled () = Lwt.get key = Some true
let with_mode value run = Lwt.with_value key (Some value) run
