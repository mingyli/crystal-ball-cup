open! Core
open Crystal

let name = "2026"

let all =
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
  List.mapi
    ~f:(fun i f -> f ~id:(Event_id.of_int (i + 1)))
    [ yes
        "gta"
        "Grand Theft Auto VI is released"
        "Rockstar Games releases GTA VI for sale and is playable to the public."
        "2026-11-18"
        "Grand Theft Auto VI was released and became playable on November 18, 2026."
    ; no
        "senate"
        "The GOP holds 52 or more Senate seats"
        "After the 2026 Midterms, the Republican party holds 52 or more seats in the \
         U.S. Senate."
        "2026-11-03"
        "The Democrats won the majority in the U.S. Senate."
    ; yes
        "messi"
        "Lionel Messi plays in the World Cup"
        "Lionel Messi plays (starts or substitutes) in at least one match for Argentina \
         in the 2026 FIFA World Cup."
        "2026-06-16"
        "Lionel Messi played in Argentina's opening group stage game against Algeria on \
         June 16, 2026."
    ; yes
        "moon"
        "Artemis II successfully flies around the moon"
        "NASA’s Artemis II mission launches, carries a crew around the moon, and returns \
         safely to Earth."
        "2026-04-10"
        "The mission concluded with a splashdown in the Pacific at 5:07 p.m. PDT on \
         April 10, 2026. The crew set a new record for the farthest distance humans have \
         traveled from Earth, reaching 252,756 miles."
    ; yes
        "stan"
        "A participant is a Top 0.05% Stan"
        "At least one participant is notified in their Spotify Wrapped that they are in \
         the Top 0.05% (or higher) of listeners for a specific artist."
        "2026-12-02"
        "Some participants were Top 0.05% stans in their Spotify Wrapped. Sambhav was a \
         top fan for Mallrat and Fetty Wap."
    ; yes
        "avengers"
        "Avengers: Doomsday opens to $250M Domestic"
        "The film Avengers: Doomsday earns more than $250 million at the domestic box \
         office in its opening weekend."
        "2026-12-21"
        "Avengers: Doomsday earned $365 million at the domestic box office in its \
         opening weekend."
    ; no
        "recession"
        "The U.S. economy enters a recession"
        "The National Bureau of Economic Research declares a recession."
        "2026-12-31"
        "The National Bureau of Economic Research did not declare a recession in 2026."
    ; yes
        "jesus"
        "The Sagrada Família completes the \"Jesus Tower\""
        "The central \"Tower of Jesus Christ\" is declared structurally complete."
        "2026-06-10"
        "The Tower of Jesus Christ was blessed and inaugurated on June 10, 2026."
    ; yes
        "iphone"
        "Apple announces a foldable iPhone"
        "Apple officially reveals a foldable smartphone model during their annual \
         September keynote."
        "2026-09-09"
        "Apple officially revealed the iPhone Duo, its first foldable smartphone, during \
         their annual September keynote on September 9, 2026."
    ; yes
        "bts"
        "BTS performs a reunion concert"
        "The K-pop group BTS performs live together as a full group (seven members) \
         following their military service."
        "2026-03-21"
        "BTS returned as a full group with a globally streamed concert on Netflix from \
         Gwanghwamun Square in Seoul on March 21, 2026."
    ; no
        "impeach"
        "The President is impeached"
        "The House of Representatives votes to impeach the President."
        "2026-12-31"
        "The President was not impeached."
    ; no
        "lebron"
        "LeBron James retires"
        "LeBron James announces his retirement from professional basketball."
        "2026-12-31"
        "LeBron James did not retire."
    ; yes
        "guggenheim"
        "The Guggenheim Abu Dhabi opens"
        "The Guggenheim Abu Dhabi museum officially opens its doors to the public."
        "2026-12-11"
        "The Guggenheim Abu Dhabi museum officially opened to the public on December 11, \
         2026."
    ; no
        "oscars"
        "Oscars Best Picture is a streaming movie"
        "The winner of Best Picture at the 98th Academy Awards is a film distributed \
         primarily by a streaming service (e.g., Apple, Netflix, Amazon)."
        "2026-03-15"
        "The Best Picture winner, One Battle After Another, is distributed by Warner \
         Bros. Pictures."
    ; yes
        "orforglipron"
        "Eli Lilly's weight loss pill is FDA approved"
        "The FDA officially approves Eli Lilly's oral GLP-1 agonist, orforglipron, for \
         chronic weight management."
        "2026-04-01"
        "The FDA approved Eli Lilly's once-daily oral weight-loss pill, Foundayo \
         (orforglipron), on April 1, 2026."
    ; no
        "strava"
        "We record 10,000 miles run on Strava"
        "The collective running distance recorded by all participants on Strava in 2026 \
         is at least 10,000 miles."
        "2026-12-31"
        "Participants did not record very many miles on Strava in 2026."
    ; no
        "semiquincentennial"
        "The US President attends the 250th anniversary"
        "On July 4, 2026 (the 250th anniversary of the US), the sitting US President \
         delivers a speech at Independence Hall in Philadelphia."
        "2026-07-04"
        "The President gave a speech in Washington, D.C. instead."
    ; no
        "game of thrones"
        "A release date for The Winds of Winter is announced"
        "George R. R. Martin announces the release date for The Winds of Winter."
        "2026-12-31"
        "George R. R. Martin did not announce a release date for The Winds of Winter."
    ; no
        "medals"
        "USA wins more silver medals than gold medals"
        "The number of silver medals the United States of America wins exceeds the \
         number of gold medals the country wins at the 2026 Winter Olympics."
        "2026-02-22"
        "USA won twelve gold medals and twelve silver medals."
    ; yes
        "korea"
        "Participants visit Korea more than six times"
        "The group takes a collective total of more than six round-trips to South Korea \
         in 2026."
        "2026-12-03"
        "Participants visited South Korea seven times in 2026: Nimit, Kunal, and Rachel \
         each went once, and Lillian went four times."
    ]
;;

include Collection.Make (struct
    let name = name
    let all = all
  end)
