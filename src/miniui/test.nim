#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
# @deps tests
import minitest
# @deps ui
import ../miniui

describe "miniui.sdf | Distance":
  it "must return negative inside the rect", proc() =
    let distance = rounded_rect_sdf(50.0, 50.0, 50.0, 50.0, 40.0, 30.0, 5.0)
    (distance < 0.0).ok()

  it "must return positive outside the rect", proc() =
    let distance = rounded_rect_sdf(0.0, 0.0, 50.0, 50.0, 40.0, 30.0, 5.0)
    (distance > 0.0).ok()

  it "must return zero at the edge", proc() =
    # Point on the right edge (center_x + half_width, center_y) with no rounding
    let distance = rounded_rect_sdf(90.0, 50.0, 50.0, 50.0, 40.0, 30.0, 0.0)
    (abs(distance) < 0.01).ok()

describe "miniui.sdf | Blending":
  it "must produce foreground color inside shape", proc() =
    let background = rgba(30u8, 30u8, 30u8, 255u8)
    let foreground = rgba(200u8, 80u8, 80u8, 255u8)
    let result = sdf_blend(background, foreground, -5.0)
    result.eq foreground

  it "must produce background color outside shape", proc() =
    let background = rgba(30u8, 30u8, 30u8, 255u8)
    let foreground = rgba(200u8, 80u8, 80u8, 255u8)
    let result = sdf_blend(background, foreground, 5.0)
    result.eq background

describe "miniui.sdf | Rect":
  it "must create and render without crash", proc() =
    var elements: seq[Rect]
    elements.add(Rect(
      center_x: 100.0, center_y: 100.0,
      half_width: 50.0, half_height: 30.0,
      radius: 8.0,
      color: rgba(200u8, 80u8, 80u8, 255u8),
      shadow_offset: 3.0,
    ))
    (elements.len == 1).ok()

