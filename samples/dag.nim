#:___________________________________________________________________
#  miniui  |  Copyright (C) Ivan Mar (sOkam!)  |  GPL-3.0-or-later  :
#:___________________________________________________________________
import miniui
import miniui/backend/tfb as tinyfb

when isMainModule:
  var graph = Graph(
    nodes: @[
      Node(id: 0, kind: Input,  value: 0.8),
      Node(id: 1, kind: Input,  value: 0.3),
      Node(id: 2, kind: Input,  value: 0.6),
      Node(id: 3, kind: Hidden, value: 0.5),
      Node(id: 4, kind: Hidden, value: 0.9),
      Node(id: 5, kind: Output, value: 0.7),
    ],
    edges: @[
      Edge(source: 0, target: 3, weight: 0.8),
      Edge(source: 0, target: 4, weight: -0.3),
      Edge(source: 1, target: 3, weight: 0.5),
      Edge(source: 1, target: 4, weight: 0.7),
      Edge(source: 2, target: 4, weight: -0.9),
      Edge(source: 3, target: 5, weight: 0.6),
      Edge(source: 4, target: 5, weight: 0.4),
    ],
  )
  graph.layout_compute()

  var screen = tinyfb.init(title = "DAG Viewer")

  while not screen.close():
    screen.events()
    screen.graph_render(graph, generation = 0)
    screen.present()

  screen.term()

