open! Core
open Js_of_ocaml
module Bonsai = Bonsai.Cont
open Bonsai_web.Cont
open Bonsai.Let_syntax
module Query_box = Bonsai_web_ui_query_box

type ('k, 'cmp) t =
  { selected_items : ('k, 'cmp) Set.t
  ; selected_order : 'k list
  ; clear : unit Effect.t
  ; view : Vdom.Node.t
  ; input_view : Vdom.Node.t
  ; pills : Vdom.Node.t list
  ; pills_view : Vdom.Node.t
  }
[@@deriving fields ~getters]

module Style =
  [%css
    stylesheet
      {|
      .pills-container {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: 0.4rem;
      }

      .default-pill {
        display: inline-flex;
        align-items: center;
        gap: 0.3rem;
        padding: 0.2em 0.55em;
        border-radius: 1em;
        font-size: 0.85em;
        border: 1px solid #cbd5e1;
        background-color: #f1f5f9;
        cursor: pointer;
        line-height: 1.2;
      }

      .default-pill:hover {
        background-color: #e2e8f0;
      }
    |}]

let backspace_attr ~remove_last =
  Vdom.Attr.on_keydown (fun event ->
    if Bonsai_web.am_within_disabled_fieldset event
    then Effect.Ignore
    else (
      match Dom_html.Keyboard_code.of_event event with
      | Backspace ->
        let is_empty_input =
          let open Option.Let_syntax in
          let%bind target = Js.Opt.to_option event##.target in
          let%map input = Dom_html.CoerceTo.input target |> Js.Opt.to_option in
          String.is_empty (Js.to_string input##.value)
        in
        if Option.value is_empty_input ~default:false then remove_last else Effect.Ignore
      | _ -> Effect.Ignore))
;;

let default_pill_renderer ~to_string =
  let%arr to_string = to_string in
  fun ~index:_ key ~remove ->
    let label = to_string key in
    let remove_if_enabled event =
      if Bonsai_web.am_within_disabled_fieldset event then Effect.Ignore else remove
    in
    let open Vdom in
    Node.span
      ~attrs:
        [ Style.default_pill
        ; Attr.tabindex 0
        ; Attr.create "data-value" label
        ; Attr.on_click remove_if_enabled
        ; Attr.on_keyup (fun ev ->
            match Dom_html.Keyboard_code.of_event ev with
            | Space | Enter | NumpadEnter | Backspace | Delete -> remove_if_enabled ev
            | _ -> Effect.Ignore)
        ]
      [ Node.text (label ^ " ×") ]
;;

let stringable
      (type k cmp)
      (module Key : Bonsai.Comparator with type t = k and type comparator_witness = cmp)
      ?selected_item_attr
      ?extra_list_container_attr
      ?(extra_input_attr = return Vdom.Attr.empty)
      ?extra_attr
      ?(filter_strategy = Query_box.Filter_strategy.Fuzzy_search_and_score)
      ?render_pill
      items
      graph
  =
  let module Key = struct
    include Key
    include Comparable.Make_plain_using_comparator (Key)
  end
  in
  let module Model = struct
    type t =
      { selected_items : Key.Set.t
      ; selected_order : Key.t list
      }
    [@@deriving equal, sexp_of]

    let empty = { selected_items = Key.Set.empty; selected_order = [] }
  end
  in
  let module Action = struct
    type t =
      | Add of Key.t
      | Remove of Key.t
      | Remove_last
      | Clear
    [@@deriving sexp_of]
  end
  in
  let model, inject =
    Bonsai.state_machine0
      ~sexp_of_model:[%sexp_of: Model.t]
      ~sexp_of_action:[%sexp_of: Action.t]
      ~equal:[%equal: Model.t]
      ~default_model:Model.empty
      ~apply_action:(fun _ model -> function
         | Action.Add key ->
           if Set.mem model.selected_items key
           then model
           else
             { selected_items = Set.add model.selected_items key
             ; selected_order = model.selected_order @ [ key ]
             }
         | Remove key ->
           if not (Set.mem model.selected_items key)
           then model
           else
             { selected_items = Set.remove model.selected_items key
             ; selected_order =
                 List.filter model.selected_order ~f:(Fn.non (Key.equal key))
             }
         | Remove_last ->
           (match List.rev model.selected_order with
            | [] -> model
            | last :: rest ->
              { selected_items = Set.remove model.selected_items last
              ; selected_order = List.rev rest
              })
         | Clear -> Model.empty)
      graph
  in
  let filtered_items =
    let%arr items = items
    and { selected_items; _ } = model in
    Set.fold selected_items ~init:items ~f:Map.remove
  in
  let combined_input_attr =
    let%arr extra_input_attr = extra_input_attr
    and inject = inject in
    Vdom.Attr.many [ extra_input_attr; backspace_attr ~remove_last:(inject Remove_last) ]
  in
  let query_box =
    Query_box.stringable
      (module Key)
      ?selected_item_attr
      ?extra_list_container_attr
      ~extra_input_attr:combined_input_attr
      ?extra_attr
      ~modify_input_on_select:(return `Reset)
      ~filter_strategy
      ~on_select:
        (let%arr inject = inject in
         fun key -> inject (Add key))
      filtered_items
      graph
  in
  let render_pill =
    match render_pill with
    | Some r -> r
    | None ->
      let to_string =
        let%arr items = items in
        fun key ->
          Map.find items key
          |> Option.value_or_thunk ~default:(fun () ->
            Key.sexp_of_t key |> Sexp.to_string_hum)
      in
      default_pill_renderer ~to_string
  in
  let pills =
    let%arr { selected_order; _ } = model
    and inject = inject
    and render_pill = render_pill in
    List.mapi selected_order ~f:(fun index key ->
      render_pill ~index key ~remove:(inject (Remove key)))
  in
  let pills_view =
    let%arr pills = pills in
    match pills with
    | [] -> Vdom.Node.none
    | pills -> Vdom.Node.div ~attrs:[ Style.pills_container ] pills
  in
  let%arr { selected_items; selected_order } = model
  and inject = inject
  and query_box = query_box
  and pills = pills
  and pills_view = pills_view in
  let input_view = Query_box.view query_box in
  { selected_items
  ; selected_order
  ; clear = inject Clear
  ; view = Vdom.Node.div [ input_view; pills_view ]
  ; input_view
  ; pills
  ; pills_view
  }
;;
