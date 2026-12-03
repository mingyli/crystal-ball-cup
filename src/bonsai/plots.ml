open! Core
open Crystal
open Js_of_ocaml
module Bonsai = Bonsai.Cont
open Bonsai_web.Cont
open Bonsai.Let_syntax
module Query_box = Bonsai_web_ui_query_box
module Form = Bonsai_web_ui_form.With_manual_view
module E = Form.Elements

module Resolution = struct
  include Resolution

  let color = function
    | Yes -> Colors.green
    | No -> Colors.red
  ;;

  let accent_color = function
    | Yes -> Colors.light_green
    | No -> Colors.light_red
  ;;

  module Option = struct
    module T = struct
      type nonrec t = t option [@@deriving compare, equal, sexp, enumerate]
    end

    include T
    include Comparable.Make (T)

    let to_string = function
      | Some r -> to_string r
      | None -> "Pending"
    ;;

    let color = function
      | Some r -> color r
      | None -> Colors.gray
    ;;

    let accent_color = function
      | Some r -> accent_color r
      | None -> Colors.light_gray
    ;;
  end
end

module Style =
  [%css
    stylesheet
      {|
      .plots-container {
        display: grid;
        align-items: center;
        grid-template-columns: 1fr 1fr 4fr;
        margin-bottom: 10px;
      }

      .resolution-chip-wrapper {
        font-weight: bold;
        text-align: center;
      }

      .plot-div {
        padding-left: 1rem;
        padding-right: 1rem;
        width: 550px;
        max-width: 550px;
      }

      .query-box-container {
        display: grid;
        grid-template-columns: 1fr 1fr 1fr;
        grid-gap: 1rem;
        align-items: center;
        width: 100%;
        margin: 0 0 0.5rem 0;
        padding: 0;
      }

      .query-box-item {
        padding: 0.5rem;
        margin: 0;
        justify-content: center;
      }

      .selected-respondents-bar {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: 0.5rem;
        margin: 0 0 0.75rem 0;
        padding: 0 0.5rem;
      }

      .event-search-wrapper {
        position: relative;
        width: 100%;
      }

      @media (max-width: 768px) {
        .plots-container {
          display: flex;
          flex-direction: column;
          align-items: flex-start;
          margin-bottom: 1rem;
        }

        .plot-div {
          width: 100%;
          min-width: 0;
          padding-left: 0.5rem;
          padding-right: 0.5rem;
        }

        .query-box-container {
          grid-template-columns: 1fr;
          grid-gap: 0;
        }

        .query-box-item {
          margin: 0;
          max-width: none;
        }
      }
    |}]

let create_resolutions_checkboxes which_resolutions set_which_resolutions graph =
  let checkboxes =
    E.Checkbox.set
      (module Resolution.Option)
      ~layout:`Horizontal
      ~to_string:Resolution.Option.to_string
      ~style:(Bonsai.return E.Selectable_style.Native)
      ~extra_container_attrs:
        (Bonsai.return
           [ Style.query_box_item
           ; {%css| display: flex; flex-direction: row; gap: 1rem; |}
           ])
      (Bonsai.return Resolution.Option.all)
      graph
  in
  let sync_with =
    Form.Dynamic.sync_with
      ~equal:Resolution.Option.Set.equal
      ~store_value:
        (let%arr which_resolutions = which_resolutions in
         Some which_resolutions)
      ~store_set:set_which_resolutions
      checkboxes
      graph
  in
  (* TODO: When we upgrade bonsai, [sync_with] should return unit and we can delete this line. *)
  Bonsai.( *> ) sync_with checkboxes
;;

let query_box_selected_item_attr = {%css| background-color: %{Colors.light_gray}; |}

let query_box_list_container_attr =
  {%css|
    background: %{Colors.white};
    border: solid 1px %{Colors.black};
    padding: 5px;
    z-index: 9999;
  |}
;;

let query_box_base_input_attrs ~placeholder_text =
  [ Vdom.Attr.placeholder placeholder_text
  ; {%css| width: 100%; box-sizing: border-box; |}
  ; Vdom.Attr.on_focus (fun event ->
      Effect.of_sync_fun
        (fun event ->
           Js.Opt.iter event##.target (fun target ->
             Js.Opt.iter (Dom_html.CoerceTo.input target) (fun input -> input##select)))
        event)
  ]
;;

let back_to_all_button_attr =
  {%css|
    display: inline-flex;
    align-items: center;
    gap: 0.35rem;
    background-color: %{Colors.white};
    border: 1px solid %{Colors.gray};
    border-radius: 6px;
    padding: 0.35rem 0.7rem;
    font-family: inherit;
    font-size: 0.85em;
    font-weight: 600;
    color: %{Colors.black};
    cursor: pointer;
    width: fit-content;

    &:hover {
      background-color: %{Colors.light_gray};
    }
  |}
;;

let event_search_clear_attr =
  {%css|
    position: absolute;
    right: 0.75rem;
    top: 50%;
    transform: translateY(-50%);
    background: none;
    border: none;
    padding: 0 0.25rem;
    margin: 0;
    cursor: pointer;
    font-size: 1em;
    line-height: 1;
    color: %{Colors.dark_gray};

    &:hover {
      color: %{Colors.black};
    }
  |}
;;

let create_query_box
      (type a cmp)
      (module M : Bonsai.Comparator with type t = a and type comparator_witness = cmp)
      ~set_state
      ~placeholder_text
      ~(default_value : a)
      ~items
      graph
  =
  Bonsai.with_model_resetter
    ~f:(fun graph ->
      Query_box.stringable
        ~filter_strategy:Fuzzy_search_and_score
        ~on_select:set_state
        ~selected_item_attr:(return query_box_selected_item_attr)
        ~extra_list_container_attr:(return query_box_list_container_attr)
        ~extra_input_attr:
          (let%arr set_state = set_state in
           Vdom.Attr.many
             (query_box_base_input_attrs ~placeholder_text
              @ [ {%css| padding-right: 1.6rem; |}
                ; Vdom.Attr.on_change (fun _event value ->
                    if String.is_empty value
                    then set_state default_value
                    else Effect.Ignore)
                ]))
        ~extra_attr:(return Style.query_box_item)
        ~modify_input_on_select:(return `Autocomplete)
        (module M)
        items
        graph)
    graph
;;

let render_plot div_id plotly_data layout =
  Effect.of_sync_fun
    (fun () ->
       Crystal_plotly.Plotly.react
         (Dom_html.getElementById_exn div_id)
         plotly_data
         layout
         { display_mode_bar = false; displaylogo = false; responsive = true })
    ()
;;

type t =
  { events : Event.t list
  ; responses_and_scores : Responses_and_scores.t String.Map.t
  }
[@@deriving fields]

let create = Fields.create

let respondents t =
  t.responses_and_scores |> Map.keys |> List.sort ~compare:[%compare: string]
;;

let get_responses t event_id =
  List.map (respondents t) ~f:(fun r ->
    let resp_data = Map.find_exn t.responses_and_scores r in
    Map.find_exn
      (resp_data |> Responses_and_scores.responses |> Responses.probabilities)
      event_id)
  |> Array.of_list
;;

let format_prediction p = sprintf "%.10g" p

let render_plots
      t
      (which_resolutions : Resolution.Option.Set.t)
      (which_events : Which_events.t)
      (selected_respondents : string list)
  =
  let events_to_plot =
    match which_events with
    | All ->
      List.filter t.events ~f:(fun event ->
        Set.mem which_resolutions (Event.resolution event))
    | One event -> [ event ]
  in
  let effects =
    List.map events_to_plot ~f:(fun event ->
      let responses =
        get_responses t (Event.id event) |> Array.map ~f:Probability.to_float
      in
      let fill_color, line_color =
        match Event.resolution event with
        | Some Yes -> Colors.very_light_green, Colors.green
        | Some No -> Colors.very_light_red, Colors.red
        | None -> Colors.very_light_gray, Colors.gray
      in
      let plotly_data =
        let violin : Crystal_plotly.Data.t =
          Violin
            { x = responses
            ; type_ = "violin"
            ; name = ""
            ; orientation = "h"
            ; hoverinfo = "none"
            ; box = { visible = false }
            ; meanline = { visible = true }
            ; side = "positive"
            ; fillcolor = fill_color
            ; line = { color = line_color }
            ; points = false
            }
        in
        let scatters : Crystal_plotly.Data.t list =
          match selected_respondents with
          | [] ->
            [ Scatter
                { x = responses
                ; y = Array.map responses ~f:(fun _ -> "")
                ; type_ = "scatter"
                ; mode = "markers"
                ; text = Array.of_list (respondents t)
                ; customdata =
                    Array.map responses ~f:(fun p ->
                      let prediction = format_prediction p in
                      Crystal_plotly.Data.Scatter.{ prediction })
                ; hovertemplate = "<b>%{customdata.prediction}</b> %{text}<extra></extra>"
                ; marker =
                    { size = 10
                    ; color = Array.map responses ~f:(Fn.const Colors.very_light_gray)
                    }
                ; fill = None
                ; fillcolor = None
                ; line = None
                }
            ]
          | selected ->
            let selected_points =
              List.filter_mapi selected ~f:(fun color_idx respondent ->
                let open Option.Let_syntax in
                let%bind resp_data = Map.find t.responses_and_scores respondent in
                let%map prob =
                  Map.find
                    (resp_data
                     |> Responses_and_scores.responses
                     |> Responses.probabilities)
                    (Event.id event)
                in
                respondent, color_idx, Probability.to_float prob)
            in
            let grouped_by_x =
              List.fold
                selected_points
                ~init:Float.Map.empty
                ~f:(fun acc (respondent, color_idx, p) ->
                  Map.add_multi acc ~key:p ~data:(respondent, color_idx))
            in
            (* Draw tied predictions as concentric rings (largest underneath,
               smallest on top) so every participant's color stays visible, with
               a combined hover label listing all tied participants. *)
            let sized_traces =
              Map.fold grouped_by_x ~init:[] ~f:(fun ~key:p ~data:entries acc ->
                let entries = List.rev entries in
                let count = List.length entries in
                let hover_names = List.map entries ~f:fst |> String.concat ~sep:", " in
                let prediction = format_prediction p in
                List.mapi entries ~f:(fun i (_respondent, color_idx) ->
                  let ring_rank = Int.min (count - 1 - i) 4 in
                  let size = 10 + (ring_rank * 4) in
                  let trace : Crystal_plotly.Data.t =
                    Scatter
                      { x = [| p |]
                      ; y = [| "" |]
                      ; type_ = "scatter"
                      ; mode = "markers"
                      ; text = [| hover_names |]
                      ; customdata = [| Crystal_plotly.Data.Scatter.{ prediction } |]
                      ; hovertemplate =
                          "<b>%{customdata.prediction}</b> %{text}<extra></extra>"
                      ; marker = { size; color = [| Colors.highlight_color color_idx |] }
                      ; fill = None
                      ; fillcolor = None
                      ; line = None
                      }
                  in
                  size, trace)
                @ acc)
            in
            sized_traces
            |> List.sort ~compare:(fun (s1, _) (s2, _) -> Int.compare s2 s1)
            |> List.map ~f:snd
        in
        violin :: scatters
      in
      let layout : Crystal_plotly.Layout.t =
        let layout_height, layout_margin =
          match which_events with
          | All -> 100, { Crystal_plotly.Layout.l = 20; r = 20; b = 20; t = 20 }
          | One _ -> 150, { Crystal_plotly.Layout.l = 20; r = 20; b = 20; t = 40 }
        in
        { title = { text = "" }
        ; yaxis =
            { autorange = None
            ; automargin = None
            ; tickfont = None
            ; fixedrange = true
            ; range = None
            }
        ; xaxis =
            { title = ""
            ; showticklabels = true
            ; zeroline = false
            ; fixedrange = true
            ; range = Some [ Float 0.; Float 1. ]
            ; tickvals = Some [ 0.; 0.25; 0.5; 0.75; 1. ]
            ; ticktext = Some [ "0"; "0.25"; "0.5"; "0.75"; "1" ]
            }
        ; shapes = []
        ; margin = layout_margin
        ; height = layout_height
        ; showlegend = false
        }
      in
      let div_id =
        match which_events with
        | All -> [%string "plot-%{Event.id event#Event_id}"]
        | One _ -> "plot-single"
      in
      render_plot div_id plotly_data layout)
  in
  Effect.all_unit effects
;;

let component (t : t) graph =
  let which_resolutions, set_which_resolutions =
    Bonsai.state Resolution.Option.(Set.of_list all) graph
  in
  let which_events, set_which_events = Bonsai.state Which_events.All graph in
  let checkboxes_which_resolutions =
    create_resolutions_checkboxes which_resolutions set_which_resolutions graph
  in
  let query_box_which_events, reset_query_box_which_events =
    create_query_box
      (module Which_events)
      ~set_state:set_which_events
      ~placeholder_text:"View all events"
      ~default_value:All
      ~items:
        (let%arr () = return () in
         Which_events.All :: List.map (events t) ~f:Which_events.one
         |> Which_events.Set.of_list
         |> Which_events.Map.of_key_set ~f:(function
           | All -> "View all events"
           | One event -> Event.short event))
      graph
  in
  let render_respondent_pill =
    return (fun ~index respondent ~remove ->
      let open Vdom in
      let color = Colors.highlight_color index in
      Node.span
        ~attrs:
          [ {%css|
              display: inline-flex;
              align-items: center;
              gap: 0.4rem;
              padding: 0.2em 0.55em;
              border-radius: 1em;
              font-size: 0.8em;
              background-color: %{Colors.white};
              border: 1.5px solid %{color};
              color: %{Colors.black};
              line-height: 1.2;
            |}
          ; Attr.tabindex 0
          ; Attr.on_keyup (fun ev ->
              match Dom_html.Keyboard_code.of_event ev with
              | Backspace | Delete -> remove
              | _ -> Effect.Ignore)
          ]
        [ Node.span
            ~attrs:
              [ {%css|
                  width: 0.6em;
                  height: 0.6em;
                  border-radius: 50%;
                  background-color: %{color};
                  display: inline-block;
                  flex-shrink: 0;
                |}
              ]
            []
        ; Node.span [ Node.text respondent ]
        ; Node.button
            ~attrs:
              [ {%css|
                  background: none;
                  border: none;
                  padding: 0 0.1em;
                  margin: 0;
                  cursor: pointer;
                  font-size: 1em;
                  line-height: 1;
                  color: %{Colors.dark_gray};

                  &:hover {
                    color: %{Colors.black};
                  }
                |}
              ; Attr.type_ "button"
              ; Attr.title [%string "Remove %{respondent}"]
              ; Attr.on_click (fun _ -> remove)
              ]
            [ Node.text "×" ]
        ])
  in
  let query_box_which_respondents =
    Query_box_multi.stringable
      (module String)
      ~selected_item_attr:(return query_box_selected_item_attr)
      ~extra_list_container_attr:(return query_box_list_container_attr)
      ~extra_input_attr:
        (return
           (Vdom.Attr.many
              (query_box_base_input_attrs ~placeholder_text:"Highlight participants")))
      ~extra_attr:(return Style.query_box_item)
      ~render_pill:render_respondent_pill
      ~filter_strategy:Fuzzy_search_and_score
      (return (respondents t |> List.map ~f:(fun r -> r, r) |> String.Map.of_alist_exn))
      graph
  in
  let selected_respondents =
    let%arr qb = query_box_which_respondents in
    Query_box_multi.selected_order qb
  in
  let () =
    Bonsai.Edge.on_change
      ~equal:[%equal: Resolution.Option.Set.t * Which_events.t * string list]
      (let%arr which_resolutions = which_resolutions
       and which_events = which_events
       and selected_respondents = selected_respondents in
       which_resolutions, which_events, selected_respondents)
      ~callback:
        (let%arr () = return () in
         fun (which_resolutions, which_events, selected_respondents) ->
           render_plots t which_resolutions which_events selected_respondents)
      graph
  in
  let open Vdom in
  let plots =
    let%arr which_events = which_events
    and set_which_events = set_which_events
    and query_box_which_events = query_box_which_events
    and reset_query_box_which_events = reset_query_box_which_events
    and which_resolutions = which_resolutions in
    let render_resolution_chip resolution =
      let resolution_style =
        {%css| background-color: %{Resolution.Option.accent_color resolution}; color: %{Resolution.Option.color resolution}; |}
      in
      Node.span
        ~attrs:
          [ {%css|
            display: inline-block;
            padding: 0.2em 0.6em;
            border-radius: 1em;
            font-size: 0.8em;
            text-align: center;
            white-space: nowrap;
            vertical-align: middle;
            line-height: 1;
          |}
          ; resolution_style
          ]
        [ Node.text (Resolution.Option.to_string resolution) ]
    in
    let render_outcome_details event =
      match Event.outcome event with
      | None ->
        let border_color = Resolution.Option.color None in
        Node.div
          ~attrs:
            [ {%css|
              margin-top: 10px;
              margin-bottom: 10px;
              padding: 8px 12px;
              border-left: 4px solid %{border_color};
              border-radius: 4px;
            |}
            ]
          [ Node.div
              ~attrs:
                [ {%css|
                  font-weight: bold;
                  display: flex;
                  align-items: center;
                  gap: 0.4em;
                |}
                ]
              [ render_resolution_chip None; Node.text "resolution" ]
          ]
      | Some outcome ->
        let resolution = Outcome.resolution outcome in
        let border_color = Resolution.color resolution in
        Node.div
          ~attrs:
            [ {%css|
              margin-top: 10px;
              margin-bottom: 10px;
              padding: 8px 12px;
              border-left: 4px solid %{border_color};
              border-radius: 4px;
            |}
            ]
          [ Node.div
              ~attrs:
                [ {%css|
                  font-weight: bold;
                  margin-bottom: 4px;
                  display: flex;
                  align-items: center;
                  gap: 0.4em;
                |}
                ]
              [ Node.text "Resolved"
              ; render_resolution_chip (Some resolution)
              ; Node.text [%string "on %{Outcome.date outcome#Date}"]
              ]
          ; Node.div [ Node.text (Outcome.explanation outcome) ]
          ]
    in
    (* Note: Virtual DOM diffing matches children by index position between views
       and events. The outer container in both `All` and `One` views must maintain
       the plot div as the third child (index 2). Any additional content in `One`
       view (such as outcome details) should be nested inside preceding children
       so the top-level child count remains constant at 3 children. *)
    match which_events with
    | One event ->
      let precise_and_outcome =
        Node.div
          [ Node.div [ Node.text (Event.precise event) ]; render_outcome_details event ]
      in
      [ Node.div
          ~attrs:[]
          [ precise_and_outcome
          ; Node.div []
          ; Node.div ~attrs:[ Attr.id "plot-single" ] []
          ]
      ]
    | All ->
      let events_in_view =
        List.filter (events t) ~f:(fun event ->
          Set.mem which_resolutions (Event.resolution event))
      in
      List.map events_in_view ~f:(fun event ->
        let resolution = Event.resolution event in
        let resolution_hover_style =
          {%css|
            &:hover {
              background-color: %{Resolution.Option.accent_color resolution};
              color: %{Resolution.Option.color resolution};
            }

            &:active {
              background-color: %{Resolution.Option.color resolution};
              color: %{Colors.white};
            }
            |}
        in
        Node.div
          ~attrs:[ Style.plots_container ]
          [ Node.div
              ~attrs:[ Style.resolution_chip_wrapper ]
              [ render_resolution_chip resolution ]
          ; Node.a
              ~attrs:
                [ {%css|
                    font-size: 0.8em;
                    color: %{Colors.black};
                    text-decoration: underline;
                    cursor: pointer;
                    padding: 0.2em;
                  |}
                ; resolution_hover_style
                ; Attr.href "#"
                ; Attr.on_click (fun dom_event ->
                    Dom.preventDefault dom_event;
                    Effect.all_unit
                      [ set_which_events (One event)
                      ; reset_query_box_which_events
                      ; Query_box.set_query query_box_which_events (Event.short event)
                      ])
                ]
              [ Node.text (Event.short event) ]
          ; Node.div
              ~attrs:
                [ Attr.id [%string "plot-%{Event.id event#Event_id}"]; Style.plot_div ]
              []
          ])
  in
  let selected_respondents_view =
    let%arr qb = query_box_which_respondents in
    match Query_box_multi.selected_order qb with
    | [] -> Node.div []
    | selected ->
      let clear_button =
        if List.length selected > 1
        then
          [ Node.button
              ~attrs:
                [ {%css|
                    background: none;
                    border: none;
                    padding: 0.2em 0.4em;
                    cursor: pointer;
                    font-size: 0.8em;
                    color: %{Colors.dark_gray};
                    text-decoration: underline;

                    &:hover {
                      color: %{Colors.black};
                    }
                  |}
                ; Attr.type_ "button"
                ; Attr.on_click (fun _ -> Query_box_multi.clear qb)
                ]
              [ Node.text "Clear all" ]
          ]
        else []
      in
      Node.div
        ~attrs:[ Style.selected_respondents_bar ]
        (Query_box_multi.pills qb @ clear_button)
  in
  let%arr plots = plots
  and which_events = which_events
  and set_which_events = set_which_events
  and query_box_which_events = query_box_which_events
  and reset_query_box_which_events = reset_query_box_which_events
  and query_box_which_respondents = query_box_which_respondents
  and checkboxes_which_resolutions = checkboxes_which_resolutions
  and selected_respondents_view = selected_respondents_view in
  let return_to_all =
    Effect.all_unit [ set_which_events All; reset_query_box_which_events ]
  in
  let left_control =
    match which_events with
    | All -> Form.view checkboxes_which_resolutions
    | One _ ->
      Node.div
        ~attrs:[ Style.query_box_item; {%css| display: flex; align-items: center; |} ]
        [ Node.button
            ~attrs:
              [ back_to_all_button_attr
              ; Attr.type_ "button"
              ; Attr.on_click (fun _ -> return_to_all)
              ]
            [ Node.text "← All events" ]
        ]
  in
  let event_search_view =
    let clear_button =
      match which_events with
      | All -> []
      | One _ ->
        [ Node.button
            ~attrs:
              [ event_search_clear_attr
              ; Attr.type_ "button"
              ; Attr.title "Return to all events"
              ; Attr.create "aria-label" "Return to all events"
              ; Attr.on_click (fun _ -> return_to_all)
              ]
            [ Node.text "×" ]
        ]
    in
    Node.div
      ~attrs:[ Style.event_search_wrapper ]
      (Query_box.view query_box_which_events :: clear_button)
  in
  Node.div
    [ Node.div
        ~attrs:[ Style.query_box_container ]
        [ left_control
        ; event_search_view
        ; Query_box_multi.input_view query_box_which_respondents
        ]
    ; selected_respondents_view
    ; Node.div plots ~attrs:[ {%css| width: 100%; |} ]
    ]
;;
