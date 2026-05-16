#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
import std/math

type RGBA * = object
  ## A single pixel color.
  red    *:uint8
  green  *:uint8
  blue   *:uint8
  alpha  *:uint8

type Rect * = object
  ## A rounded rectangle UI element. The only primitive.
  center_x      *:float32  ## Center X position in pixels.
  center_y      *:float32  ## Center Y position in pixels.
  half_width    *:float32  ## Half the total width.
  half_height   *:float32  ## Half the total height.
  radius        *:float32  ## Corner radius. 0 = sharp, min(half_width, half_height) = pill.
  color         *:RGBA     ## Fill color.
  shadow_offset *:float32  ## Vertical offset for drop shadow (pixels downward).

type Line * = object
  ## A line segment between two points, rendered with a given thickness.
  start_x    *:float32
  start_y    *:float32
  end_x      *:float32
  end_y      *:float32
  thickness  *:float32  ## Half-width of the line in pixels.
  color      *:RGBA

type Interpolated * = object
  ## A value that smoothly moves toward its target every frame.
  ## Set target to a new value, call update() each frame. current follows.
  current  *:float32
  target   *:float32
  speed    *:float32  ## How fast current approaches target. Higher = snappier.

const view_background * = RGBA(red: 25u8, green: 25u8, blue: 30u8, alpha: 255u8)


proc rgba *(red, green, blue, alpha :uint8) :RGBA=
  RGBA(red: red, green: green, blue: blue, alpha: alpha)


proc rounded_rect_sdf *(
    pixel_x, pixel_y   : float32;
    center_x, center_y : float32;
    half_width         : float32;
    half_height        : float32;
    radius             : float32;
  ) :float32=
  ## Compute signed distance from a pixel to a rounded rectangle.
  ## Returns negative inside, zero at edge, positive outside.
  let offset_x = abs(pixel_x - center_x) - (half_width - radius)
  let offset_y = abs(pixel_y - center_y) - (half_height - radius)
  let outside_x = max(offset_x, 0.0f32)
  let outside_y = max(offset_y, 0.0f32)
  let outside_distance = sqrt(outside_x * outside_x + outside_y * outside_y)
  let inside_distance = max(min(offset_x, 0.0f32), min(offset_y, 0.0f32))
  return outside_distance + inside_distance - radius


proc line_sdf *(
    pixel_x, pixel_y : float32;
    start_x, start_y : float32;
    end_x, end_y     : float32;
  ) :float32=
  ## Signed distance from a pixel to a line segment.
  let segment_x = end_x - start_x
  let segment_y = end_y - start_y
  let pixel_offset_x = pixel_x - start_x
  let pixel_offset_y = pixel_y - start_y
  let segment_length_squared = segment_x * segment_x + segment_y * segment_y
  var projection = (pixel_offset_x * segment_x + pixel_offset_y * segment_y) / segment_length_squared
  projection = clamp(projection, 0.0f32, 1.0f32)
  let closest_x = start_x + projection * segment_x
  let closest_y = start_y + projection * segment_y
  let distance_x = pixel_x - closest_x
  let distance_y = pixel_y - closest_y
  return sqrt(distance_x * distance_x + distance_y * distance_y)


proc sdf_blend *(
    background : RGBA;
    foreground : RGBA;
    distance   : float32;
  ) :RGBA=
  ## Blend foreground onto background based on SDF distance.
  ## Negative = inside, positive = outside. Transition band provides anti-aliasing.
  let alpha = clamp(0.5f32 - distance, 0.0f32, 1.0f32)
  if alpha <= 0.0f32: return background
  if alpha >= 1.0f32: return foreground
  let inverse = 1.0f32 - alpha
  return RGBA(
    red:   uint8(float32(foreground.red)   * alpha + float32(background.red)   * inverse),
    green: uint8(float32(foreground.green) * alpha + float32(background.green) * inverse),
    blue:  uint8(float32(foreground.blue)  * alpha + float32(background.blue)  * inverse),
    alpha: 255u8,
  )


proc interpolated_update *(value :var Interpolated; dt :float32) :void=
  value.current += (value.target - value.current) * value.speed * dt


proc rect_render *(pixel_x, pixel_y :float32; rect :Rect; color :var RGBA) :void=
  let distance = rounded_rect_sdf(pixel_x, pixel_y, rect.center_x, rect.center_y, rect.half_width, rect.half_height, rect.radius)
  color = sdf_blend(color, rect.color, distance)


proc rect_shadow_render *(pixel_x, pixel_y :float32; rect :Rect; color :var RGBA) :void=
  let shadow_color = rgba(0u8, 0u8, 0u8, 100u8)
  let distance = rounded_rect_sdf(pixel_x, pixel_y, rect.center_x, rect.center_y + rect.shadow_offset, rect.half_width + 2.0f32, rect.half_height + 2.0f32, rect.radius + 1.0f32)
  color = sdf_blend(color, shadow_color, distance)


proc line_render *(pixel_x, pixel_y :float32; line :Line; color :var RGBA) :void=
  let distance = line_sdf(pixel_x, pixel_y, line.start_x, line.start_y, line.end_x, line.end_y)
  color = sdf_blend(color, line.color, distance - line.thickness)


proc rect_contains_pixel *(pixel_x, pixel_y :float32; rect :Rect; margin :float32) :bool=
  let dx = abs(pixel_x - rect.center_x)
  let dy = abs(pixel_y - rect.center_y)
  return dx <= rect.half_width + margin and dy <= rect.half_height + margin


proc line_contains_pixel *(pixel_x, pixel_y :float32; line :Line; margin :float32) :bool=
  let min_x = min(line.start_x, line.end_x) - line.thickness - margin
  let max_x = max(line.start_x, line.end_x) + line.thickness + margin
  let min_y = min(line.start_y, line.end_y) - line.thickness - margin
  let max_y = max(line.start_y, line.end_y) + line.thickness + margin
  return pixel_x >= min_x and pixel_x <= max_x and pixel_y >= min_y and pixel_y <= max_y
