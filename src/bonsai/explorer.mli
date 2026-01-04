open! Core
open Bonsai_web.Cont

val load_db : db_path:string -> Bonsai.graph -> Crystal_sqljs.Db.t option Bonsai.t

val component
  :  db:Crystal_sqljs.Db.t option Bonsai.t
  -> initial_query:string
  -> ?interactive:bool
  -> Bonsai.graph
  -> Vdom.Node.t Bonsai.t
