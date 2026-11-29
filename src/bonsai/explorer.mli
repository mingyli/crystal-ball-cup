open! Core
open Bonsai_web.Cont

module Db_state : sig
  type t =
    | Loading
    | Loaded of Crystal_sqljs.Db.t
    | Error of Error.t
  [@@deriving equal]
end

val load_db : db_path:string -> Bonsai.graph -> Db_state.t Bonsai.t

val component
  :  db:Db_state.t Bonsai.t
  -> initial_query:string
  -> ?interactive:bool
  -> Bonsai.graph
  -> Vdom.Node.t Bonsai.t
