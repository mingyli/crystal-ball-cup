open! Core
open Crystal

let name = "2027"

let all =
  let pending label short precise = Event.create ~short ~precise ~label ~outcome:None in
  let yes label short precise date explanation =
    Event.create
      ~label
      ~short
      ~precise
      ~outcome:(Some (Outcome.create Yes (Date.of_string date) explanation))
  in
  let no label short precise date explanation =
    Event.create
      ~label
      ~short
      ~precise
      ~outcome:(Some (Outcome.create No (Date.of_string date) explanation))
  in
  ignore (pending, yes, no);
  List.mapi ~f:(fun i f -> f ~id:(Event_id.of_int (i + 1))) []
;;

include Collection.Make (struct
    let name = name
    let all = all
  end)
