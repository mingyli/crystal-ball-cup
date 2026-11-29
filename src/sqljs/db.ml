open! Core
open Js_of_ocaml

module Table = struct
  type t =
    { columns : string list
    ; rows : string list list
    }
  [@@deriving fields]

  type js =
    < columns : Js.js_string Js.t Js.js_array Js.t Js.readonly_prop
    ; values : Js.Unsafe.any Js.js_array Js.t Js.js_array Js.t Js.readonly_prop >
      Js.t

  let any_to_string_fallback (x : Js.Unsafe.any) : string =
    Js.to_string (Js.Unsafe.fun_call (Js.Unsafe.pure_js_expr "String") [| x |])
  ;;

  let of_js (js : js) : t =
    let columns =
      js##.columns |> Js.to_array |> Array.to_list |> List.map ~f:Js.to_string
    in
    let rows =
      js##.values
      |> Js.to_array
      |> Array.to_list
      |> List.map ~f:(fun row ->
        row |> Js.to_array |> Array.to_list |> List.map ~f:any_to_string_fallback)
    in
    { columns; rows }
  ;;
end

type t = < exec : Js.js_string Js.t -> Table.js Js.js_array Js.t Js.meth > Js.t

let equal a b = Js.equals a b

let fetch (url : string) : 'a Js.t =
  Js.Unsafe.fun_call (Js.Unsafe.js_expr "fetch") [| Js.Unsafe.inject (Js.string url) |]
;;

let of_js_promise (p : 'a Js.t) : 'a Or_error.t Promise.t =
  Promise.make (fun ~resolve ~reject:_ ->
    let then_ (x : 'a) = resolve (Ok x) in
    let catch (err : Js.Unsafe.any) =
      resolve (Error (Error.of_string (Table.any_to_string_fallback err)))
    in
    (Js.Unsafe.coerce p)##then_ (Js.wrap_callback then_) (Js.wrap_callback catch))
;;

let load ~db_path =
  let open Promise.Syntax in
  let config : Sqljs.Config.t =
    { locate_file =
        (fun file ->
          [%string "https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.8.0/%{file}"])
    }
  in
  let sql_promise = of_js_promise (Sqljs.init config) in
  let fetch_promise = of_js_promise (fetch db_path) in
  let* sql_constructor = sql_promise in
  let* response = fetch_promise in
  match Or_error.both sql_constructor response with
  | Error _ as err -> Promise.return err
  | Ok (sql_constructor, response) ->
    if not (Js.to_bool response##.ok)
    then (
      let status : int = response##.status in
      Promise.return
        (Or_error.error_s
           [%message "Failed to fetch database" (db_path : string) (status : int)]))
    else
      let* buffer = of_js_promise response##arrayBuffer in
      (match buffer with
       | Error _ as err -> Promise.return err
       | Ok buffer ->
         let db_uint8_array = new%js Typed_array.uint8Array_fromBuffer buffer in
         let constr = sql_constructor##.Database in
         let db = new%js constr db_uint8_array in
         Promise.return (Ok db))
;;

let exec (t : t) query : Table.t list =
  let results = t##exec (Js.string query) in
  results |> Js.to_array |> Array.to_list |> List.map ~f:Table.of_js
;;
