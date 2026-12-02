open! Core

let blue = "blue"
let red = "#dc2626"
let green = "#16a34a"
let yellow = "yellow"
let orange = "orange"
let burgundy = "#5C504F"
let gray = "#9ca3af"
let white = "white"
let black = "black"
let light_blue = "rgba(0, 0, 255, 0.2)"
let light_green = "rgba(22, 163, 74, 0.18)"
let light_orange = "rgba(255, 165, 0, 0.2)"
let light_red = "rgba(220, 38, 38, 0.18)"
let light_gray = "rgba(156, 163, 175, 0.15)"
let dark_gray = "rgba(128, 128, 128, 0.8)"
let very_light_blue = "rgba(0, 0, 255, 0.1)"
let very_light_green = "rgba(22, 163, 74, 0.15)"
let very_light_red = "rgba(220, 38, 38, 0.15)"
let very_light_orange = "rgba(255, 165, 0, 0.1)"
let very_light_gray = "rgba(156, 163, 175, 0.12)"
let transparent = "rgba(0, 0, 0, 0)"

let highlight_palette =
  [| "#2563eb"
   ; "#9333ea"
   ; "#d97706"
   ; "#0891b2"
   ; "#db2777"
   ; "#7c2d12"
   ; "#4f46e5"
   ; "#1e293b"
  |]
;;

let highlight_color index =
  if index < Array.length highlight_palette
  then highlight_palette.(index)
  else (
    let hue = Float.mod_float (Float.of_int index *. 137.508) 360. in
    sprintf "hsl(%.0f, 68%%, 42%%)" hue)
;;
