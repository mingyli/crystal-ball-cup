open! Core
open Bonsai_web.Cont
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

val stringable
  :  ('k, 'cmp) Bonsai.comparator
  -> ?selected_item_attr:Vdom.Attr.t Bonsai.t
  -> ?extra_list_container_attr:Vdom.Attr.t Bonsai.t
  -> ?extra_input_attr:Vdom.Attr.t Bonsai.t
  -> ?extra_attr:Vdom.Attr.t Bonsai.t
  -> ?filter_strategy:Query_box.Filter_strategy.t
  -> ?render_pill:(index:int -> 'k -> remove:unit Effect.t -> Vdom.Node.t) Bonsai.t
  -> ('k, string, 'cmp) Map.t Bonsai.t
  -> Bonsai.graph
  -> ('k, 'cmp) t Bonsai.t
