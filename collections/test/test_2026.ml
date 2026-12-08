open! Core
open Crystal

let%expect_test _ =
  let columns =
    let c = Ascii_table.Column.create in
    let outcome_field f =
      fun event ->
      match Event.outcome event with
      | None -> ""
      | Some outcome -> f outcome
    in
    [ c "id" (fun event -> event |> Event.id |> Event_id.to_string)
    ; c "short" (fun event -> event |> Event.short)
    ; c "precise" (fun event -> event |> Event.precise)
    ; c "label" (fun event -> event |> Event.label)
    ]
    @ [ c
          "resolution"
          (outcome_field (fun outcome ->
             Outcome.resolution outcome |> Resolution.to_string))
      ; c "date" (outcome_field (fun outcome -> Outcome.date outcome |> Date.to_string))
      ; c "explanation" (outcome_field (fun outcome -> Outcome.explanation outcome))
      ]
  in
  print_endline
    (Ascii_table.to_string
       ~limit_width_to:120
       ~display:Ascii_table.Display.tall_box
       columns
       Crystal_2026.all
       ~bars:`Unicode);
  [%expect
    {|
    ┌────┬────────────────┬──────────────────────────┬────────────────┬────────────┬────────────┬──────────────────────────┐
    │ id │ short          │ precise                  │ label          │ resolution │ date       │ explanation              │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 1  │ Grand Theft Au │ Rockstar Games releases  │ gta            │ Yes        │ 2026-11-18 │ Grand Theft Auto VI was  │
    │    │ to VI is relea │ GTA VI for sale and is p │                │            │            │ released and became play │
    │    │ sed            │ layable to the public.   │                │            │            │ able on November 18, 202 │
    │    │                │                          │                │            │            │ 6.                       │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 2  │ The GOP holds  │ After the 2026 Midterms, │ senate         │ No         │ 2026-11-03 │ The Democrats won the ma │
    │    │ 52 or more Sen │  the Republican party ho │                │            │            │ jority in the U.S. Senat │
    │    │ ate seats      │ lds 52 or more seats in  │                │            │            │ e.                       │
    │    │                │ the U.S. Senate.         │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 3  │ Lionel Messi p │ Lionel Messi plays (star │ messi          │ Yes        │ 2026-06-16 │ Lionel Messi played in A │
    │    │ lays in the Wo │ ts or substitutes) in at │                │            │            │ rgentina's opening group │
    │    │ rld Cup        │  least one match for Arg │                │            │            │  stage game against Alge │
    │    │                │ entina in the 2026 FIFA  │                │            │            │ ria on June 16, 2026.    │
    │    │                │ World Cup.               │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 4  │ Artemis II suc │ NASA’s Artemis II missio │ moon           │ Yes        │ 2026-04-10 │ The mission concluded wi │
    │    │ cessfully flie │ n launches, carries a cr │                │            │            │ th a splashdown in the P │
    │    │ s around the m │ ew around the moon, and  │                │            │            │ acific at 5:07 p.m. PDT  │
    │    │ oon            │ returns safely to Earth. │                │            │            │ on April 10, 2026. The c │
    │    │                │                          │                │            │            │ rew set a new record for │
    │    │                │                          │                │            │            │  the farthest distance h │
    │    │                │                          │                │            │            │ umans have traveled from │
    │    │                │                          │                │            │            │  Earth, reaching 252,756 │
    │    │                │                          │                │            │            │  miles.                  │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 5  │ A participant  │ At least one participant │ stan           │ Yes        │ 2026-12-02 │ Some participants were T │
    │    │ is a Top 0.05% │  is notified in their Sp │                │            │            │ op 0.05% stans in their  │
    │    │  Stan          │ otify Wrapped that they  │                │            │            │ Spotify Wrapped. Sambhav │
    │    │                │ are in the Top 0.05% (or │                │            │            │  was a top fan for Mallr │
    │    │                │  higher) of listeners fo │                │            │            │ at and Fetty Wap.        │
    │    │                │ r a specific artist.     │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 6  │ Avengers: Doom │ The film Avengers: Dooms │ avengers       │ Yes        │ 2026-12-21 │ Avengers: Doomsday earne │
    │    │ sday opens to  │ day earns more than $250 │                │            │            │ d $365 million at the do │
    │    │ $250M Domestic │  million at the domestic │                │            │            │ mestic box office in its │
    │    │                │  box office in its openi │                │            │            │  opening weekend.        │
    │    │                │ ng weekend.              │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 7  │ The U.S. econo │ The National Bureau of E │ recession      │ No         │ 2026-12-31 │ The National Bureau of E │
    │    │ my enters a re │ conomic Research declare │                │            │            │ conomic Research did not │
    │    │ cession        │ s a recession.           │                │            │            │  declare a recession in  │
    │    │                │                          │                │            │            │ 2026.                    │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 8  │ The Sagrada Fa │ The central "Tower of Je │ jesus          │ Yes        │ 2026-06-10 │ The Tower of Jesus Chris │
    │    │ mília complete │ sus Christ" is declared  │                │            │            │ t was blessed and inaugu │
    │    │ s the "Jesus T │ structurally complete.   │                │            │            │ rated on June 10, 2026.  │
    │    │ ower"          │                          │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 9  │ Apple announce │ Apple officially reveals │ iphone         │ Yes        │ 2026-09-09 │ Apple officially reveale │
    │    │ s a foldable i │  a foldable smartphone m │                │            │            │ d the iPhone Duo, its fi │
    │    │ Phone          │ odel during their annual │                │            │            │ rst foldable smartphone, │
    │    │                │  September keynote.      │                │            │            │  during their annual Sep │
    │    │                │                          │                │            │            │ tember keynote on Septem │
    │    │                │                          │                │            │            │ ber 9, 2026.             │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 10 │ BTS performs a │ The K-pop group BTS perf │ bts            │ Yes        │ 2026-03-21 │ BTS returned as a full g │
    │    │  reunion conce │ orms live together as a  │                │            │            │ roup with a globally str │
    │    │ rt             │ full group (seven member │                │            │            │ eamed concert on Netflix │
    │    │                │ s) following their milit │                │            │            │  from Gwanghwamun Square │
    │    │                │ ary service.             │                │            │            │  in Seoul on March 21, 2 │
    │    │                │                          │                │            │            │ 026.                     │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 11 │ The President  │ The House of Representat │ impeach        │ No         │ 2026-12-31 │ The President was not im │
    │    │ is impeached   │ ives votes to impeach th │                │            │            │ peached.                 │
    │    │                │ e President.             │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 12 │ LeBron James r │ LeBron James announces h │ lebron         │ No         │ 2026-12-31 │ LeBron James did not ret │
    │    │ etires         │ is retirement from profe │                │            │            │ ire.                     │
    │    │                │ ssional basketball.      │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 13 │ The Guggenheim │ The Guggenheim Abu Dhabi │ guggenheim     │ Yes        │ 2026-12-11 │ The Guggenheim Abu Dhabi │
    │    │  Abu Dhabi ope │  museum officially opens │                │            │            │  museum officially opene │
    │    │ ns             │  its doors to the public │                │            │            │ d to the public on Decem │
    │    │                │ .                        │                │            │            │ ber 11, 2026.            │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 14 │ Oscars Best Pi │ The winner of Best Pictu │ oscars         │ No         │ 2026-03-15 │ The Best Picture winner, │
    │    │ cture is a str │ re at the 98th Academy A │                │            │            │  One Battle After Anothe │
    │    │ eaming movie   │ wards is a film distribu │                │            │            │ r, is distributed by War │
    │    │                │ ted primarily by a strea │                │            │            │ ner Bros. Pictures.      │
    │    │                │ ming service (e.g., Appl │                │            │            │                          │
    │    │                │ e, Netflix, Amazon).     │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 15 │ Eli Lilly's we │ The FDA officially appro │ orforglipron   │ Yes        │ 2026-04-01 │ The FDA approved Eli Lil │
    │    │ ight loss pill │ ves Eli Lilly's oral GLP │                │            │            │ ly's once-daily oral wei │
    │    │  is FDA approv │ -1 agonist, orforglipron │                │            │            │ ght-loss pill, Foundayo  │
    │    │ ed             │ , for chronic weight man │                │            │            │ (orforglipron), on April │
    │    │                │ agement.                 │                │            │            │  1, 2026.                │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 16 │ We record 10,0 │ The collective running d │ strava         │ No         │ 2026-12-31 │ Participants did not rec │
    │    │ 00 miles run o │ istance recorded by all  │                │            │            │ ord very many miles on S │
    │    │ n Strava       │ participants on Strava i │                │            │            │ trava in 2026.           │
    │    │                │ n 2026 is at least 10,00 │                │            │            │                          │
    │    │                │ 0 miles.                 │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 17 │ The US Preside │ On July 4, 2026 (the 250 │ semiquincenten │ No         │ 2026-07-04 │ The President gave a spe │
    │    │ nt attends the │ th anniversary of the US │ nial           │            │            │ ech in Washington, D.C.  │
    │    │  250th anniver │ ), the sitting US Presid │                │            │            │ instead.                 │
    │    │ sary           │ ent delivers a speech at │                │            │            │                          │
    │    │                │  Independence Hall in Ph │                │            │            │                          │
    │    │                │ iladelphia.              │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 18 │ A release date │ George R. R. Martin anno │ game of throne │ No         │ 2026-12-31 │ George R. R. Martin did  │
    │    │  for The Winds │ unces the release date f │ s              │            │            │ not announce a release d │
    │    │  of Winter is  │ or The Winds of Winter.  │                │            │            │ ate for The Winds of Win │
    │    │ announced      │                          │                │            │            │ ter.                     │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 19 │ USA wins more  │ The number of silver med │ medals         │ No         │ 2026-02-22 │ USA won twelve gold meda │
    │    │ silver medals  │ als the United States of │                │            │            │ ls and twelve silver med │
    │    │ than gold meda │  America wins exceeds th │                │            │            │ als.                     │
    │    │ ls             │ e number of gold medals  │                │            │            │                          │
    │    │                │ the country wins at the  │                │            │            │                          │
    │    │                │ 2026 Winter Olympics.    │                │            │            │                          │
    ├────┼────────────────┼──────────────────────────┼────────────────┼────────────┼────────────┼──────────────────────────┤
    │ 20 │ Participants v │ The group takes a collec │ korea          │ Yes        │ 2026-12-03 │ Participants visited Sou │
    │    │ isit Korea mor │ tive total of more than  │                │            │            │ th Korea seven times in  │
    │    │ e than six tim │ six round-trips to South │                │            │            │ 2026: Nimit, Kunal, and  │
    │    │ es             │  Korea in 2026.          │                │            │            │ Rachel each went once, a │
    │    │                │                          │                │            │            │ nd Lillian went four tim │
    │    │                │                          │                │            │            │ es.                      │
    └────┴────────────────┴──────────────────────────┴────────────────┴────────────┴────────────┴──────────────────────────┘
    |}]
;;
