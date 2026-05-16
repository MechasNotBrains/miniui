#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
from chroma import ColorRGBX
import miniui
import miniui/backend/tfb as tinyfb

when isMainModule:
  var screen = tinyfb.init(title = "Font Preview")
  screen.frame_clear()

  let white = rgba(220u8, 220u8, 220u8, 255u8)
  let green = rgba(80u8, 200u8, 120u8, 255u8)
  let blue  = rgba(100u8, 150u8, 230u8, 255u8)

  var pixels: seq[tuple[x, y: int32; color: RGBA]]
  text_render(pixels, "ABCDEFGHIJKLM", 30, 30, white, 2)
  text_render(pixels, "NOPQRSTUVWXYZ", 30, 60, white, 2)
  text_render(pixels, "abcdefghijklm", 30, 100, green, 2)
  text_render(pixels, "nopqrstuvwxyz", 30, 130, green, 2)
  text_render(pixels, "0123456789", 30, 170, blue, 3)
  text_render(pixels, "Hello, World!", 30, 220, white, 3)
  text_render(pixels, "fitness: 98.7  gen: 42", 30, 270, green, 2)
  text_render(pixels, "nodes: 5  edges: 7  score: 0.95", 30, 300, blue, 1)

  for pixel in pixels:
    if pixel.x >= 0 and pixel.x < int32(screen.size.width) and
       pixel.y >= 0 and pixel.y < int32(screen.size.height):
      screen[pixel.x.Natural, pixel.y.Natural] = ColorRGBX(
        r: pixel.color.red, g: pixel.color.green,
        b: pixel.color.blue, a: pixel.color.alpha)

  screen.present()

  while not screen.close():
    screen.events()

  screen.term()

