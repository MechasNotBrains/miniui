#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
import tinyfb
import ./sdf
import ./text
import ./backend/tfb
import ./backend/cpu

type NodeKind * = enum
  Input
  Hidden
  Output

type Node * = object
  id          *:uint8
  kind        *:NodeKind
  value       *:float32
  position_x  *:float32
  position_y  *:float32

type Edge * = object
  source  *:uint8
  target  *:uint8
  weight  *:float32

type Graph * = object
  nodes  *:seq[Node]
  edges  *:seq[Edge]

const node_radius     * = 14.0f32
const node_corner     * = 7.0f32
const layer_spacing   * = 160.0f32
const node_spacing    * = 50.0f32
const edge_thickness  * = 1.5f32
const graph_offset_x  * = 100.0f32
const graph_offset_y  * = 80.0f32

proc node_color *(node :Node) :RGBA=
  case node.kind
  of Input:
    let brightness = uint8(100.0 + node.value * 155.0)
    return rgba(60u8, brightness, 200u8, 255u8)
  of Hidden:
    let brightness = uint8(80.0 + node.value * 100.0)
    return rgba(brightness, brightness, brightness, 255u8)
  of Output:
    let brightness = uint8(100.0 + node.value * 155.0)
    return rgba(200u8, 80u8, brightness, 255u8)

proc edge_color *(edge :Edge) :RGBA=
  let magnitude = clamp(abs(edge.weight), 0.0f32, 1.0f32)
  let brightness = uint8(80.0 + magnitude * 175.0)
  if edge.weight >= 0.0:
    return rgba(40u8, brightness, 60u8, 200u8)
  else:
    return rgba(brightness, 40u8, 60u8, 200u8)

proc layout_compute *(graph :var Graph) =
  var input_count  = 0
  var hidden_count = 0
  var output_count = 0
  for node in graph.nodes.mitems:
    case node.kind
    of Input:
      node.position_x = graph_offset_x
      node.position_y = graph_offset_y + float32(input_count) * node_spacing
      input_count += 1
    of Hidden:
      node.position_x = graph_offset_x + layer_spacing
      node.position_y = graph_offset_y + float32(hidden_count) * node_spacing
      hidden_count += 1
    of Output:
      node.position_x = graph_offset_x + layer_spacing * 2.0
      node.position_y = graph_offset_y + float32(output_count) * node_spacing
      output_count += 1

proc elements_build *(graph :Graph) :(seq[Line], seq[Rect])=
  var lines: seq[Line]
  var rects: seq[Rect]
  for edge in graph.edges:
    var source_node, target_node: Node
    for node in graph.nodes:
      if node.id == edge.source: source_node = node
      if node.id == edge.target: target_node = node
    let thickness = edge_thickness + abs(edge.weight) * 2.0f32
    lines.add(Line(
      start_x: source_node.position_x, start_y: source_node.position_y,
      end_x: target_node.position_x, end_y: target_node.position_y,
      thickness: thickness, color: edge_color(edge),
    ))
  for node in graph.nodes:
    rects.add(Rect(
      center_x: node.position_x, center_y: node.position_y,
      half_width: node_radius, half_height: node_radius,
      radius: node_corner, color: node_color(node), shadow_offset: 2.0f32,
    ))
  return (lines, rects)

proc graph_render *(screen :var tinyfb.Screen; graph :Graph; generation :int = 0) =
  let (lines, rects) = graph.elements_build()

  screen.frame_render_lines(lines)
  screen.frame_render_rects(rects)

  var pixels: seq[tuple[x, y: int32; color: RGBA]]
  let label_color = rgba(180u8, 180u8, 180u8, 255u8)
  for node in graph.nodes:
    let value_int = int(node.value * 255.0)
    let label = $value_int
    let label_x = int32(node.position_x) - int32(text_width(label)) div 2
    let label_y = int32(node.position_y) + int32(node_radius) + 4
    text_render(pixels, label, label_x, label_y, label_color, 1)

  let header_color = rgba(120u8, 120u8, 120u8, 255u8)
  text_render(pixels, "INPUT", int32(graph_offset_x) - 10, 20, header_color, 1)
  text_render(pixels, "HIDDEN", int32(graph_offset_x + layer_spacing) - 15, 20, header_color, 1)
  text_render(pixels, "OUTPUT", int32(graph_offset_x + layer_spacing * 2.0) - 15, 20, header_color, 1)

  let gen_color = rgba(80u8, 200u8, 120u8, 255u8)
  text_render(pixels, "gen: " & $generation, 20, int32(screen.screen_height()) - 20, gen_color, 2)

  screen.frame_render_pixels(pixels)

