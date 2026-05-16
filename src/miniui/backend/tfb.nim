#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
import tinyfb
from chroma import ColorRGBX
import ../sdf

export tinyfb.init
export tinyfb.present
export tinyfb.events
export tinyfb.close
export tinyfb.term
export tinyfb.Screen
export tinyfb.size
export tinyfb.width
export tinyfb.height
export tinyfb.`[]`
export tinyfb.`[]=`

proc pixel_set *(screen :var tinyfb.Screen; x, y :Natural; color :RGBA) =
  screen[x, y] = ColorRGBX(r: color.red, g: color.green, b: color.blue, a: color.alpha)

proc screen_width *(screen :tinyfb.Screen) :uint32=
  screen.size.width

proc screen_height *(screen :tinyfb.Screen) :uint32=
  screen.size.height
