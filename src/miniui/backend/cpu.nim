#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
import tinyfb
import ../sdf
import ./tfb

proc frame_clear *(screen :var tinyfb.Screen) =
  for y in 0u32 ..< screen.screen_height():
    for x in 0u32 ..< screen.screen_width():
      screen.pixel_set(x.Natural, y.Natural, view_background)

proc frame_render_rects *(screen :var tinyfb.Screen; elements :seq[Rect]) =
  let width = screen.screen_width()
  let height = screen.screen_height()
  for rect in elements:
    let margin = rect.shadow_offset + 4.0f32
    let min_x = max(0i32, int32(rect.center_x - rect.half_width - margin))
    let max_x = min(int32(width) - 1, int32(rect.center_x + rect.half_width + margin))
    let min_y = max(0i32, int32(rect.center_y - rect.half_height - margin))
    let max_y = min(int32(height) - 1, int32(rect.center_y + rect.half_height + margin))
    for y in min_y .. max_y:
      for x in min_x .. max_x:
        let pixel_x = float32(x)
        let pixel_y = float32(y)
        var color = view_background
        rect_shadow_render(pixel_x, pixel_y, rect, color)
        rect_render(pixel_x, pixel_y, rect, color)
        if color != view_background:
          screen.pixel_set(x.Natural, y.Natural, color)

proc frame_render_lines *(screen :var tinyfb.Screen; lines :seq[Line]) =
  let width = screen.screen_width()
  let height = screen.screen_height()
  for line in lines:
    let margin = line.thickness + 2.0f32
    let min_x = max(0i32, int32(min(line.start_x, line.end_x) - margin))
    let max_x = min(int32(width) - 1, int32(max(line.start_x, line.end_x) + margin))
    let min_y = max(0i32, int32(min(line.start_y, line.end_y) - margin))
    let max_y = min(int32(height) - 1, int32(max(line.start_y, line.end_y) + margin))
    for y in min_y .. max_y:
      for x in min_x .. max_x:
        var color = view_background
        line_render(float32(x), float32(y), line, color)
        if color != view_background:
          screen.pixel_set(x.Natural, y.Natural, color)

proc frame_render_pixels *(screen :var tinyfb.Screen; pixels :seq[tuple[x, y: int32; color: RGBA]]) =
  let width = screen.screen_width()
  let height = screen.screen_height()
  for pixel in pixels:
    if pixel.x >= 0 and pixel.x < int32(width) and
       pixel.y >= 0 and pixel.y < int32(height):
      screen.pixel_set(pixel.x.Natural, pixel.y.Natural, pixel.color)

proc frame_render *(screen :var tinyfb.Screen; elements :seq[Rect]) =
  screen.frame_clear()
  screen.frame_render_rects(elements)

