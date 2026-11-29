open! Core
module Bonsai = Bonsai.Cont
open Bonsai_web.Cont
open Js_of_ocaml

let year_from_dom () =
  match Dom_html.getElementById_opt "app" with
  | None -> None
  | Some el ->
    el##getAttribute (Js.string "data-year")
    |> Js.Opt.to_option
    |> Option.map ~f:Js.to_string
;;

let all graph =
  match year_from_dom () with
  | Some "2025" -> Page_2025.component graph
  | Some "2026" -> Page_2026.component graph
  | Some "2027" -> Page_2027.component graph
  | Some year ->
    Bonsai.return
      (Vdom.Node.p [ Vdom.Node.text [%string "Unknown Crystal Ball Cup year: %{year}"] ])
  | None ->
    Bonsai.return
      (Vdom.Node.p [ Vdom.Node.text "Missing data-year attribute on #app element" ])
;;

let () = Bonsai_web.Start.start ~bind_to_element_with_id:"app" all
