## Rendering approach
Rounded rectangles are the only primitive. Everything is built from them.

A rounded rectangle is defined by: position, width, height, corner radius.
- radius = 0 gives a sharp rectangle
- radius = min(width, height) / 2 gives a circle/pill
- anything between gives rounded corners


### SDF (signed distance field)
Every shape is rendered via a fragment shader that evaluates a distance function.
The rounded rect SDF: `length(max(abs(p) - size + radius, 0)) - radius`

Benefits over vertex arrays:
- Single draw call per shape (fullscreen quad or instanced quads)
- Anti-aliasing is free (smoothstep on the distance at the edge)
- Outlines: `abs(distance) - thickness`
- Shadows/glow: just evaluate at a larger distance threshold or offset the center
- Shape combination (union, intersection, subtraction) is basic min/max math
- Resolution independent, no tessellation quality tradeoffs

Pezzza uses vertex arrays in triangle fan mode instead (quarter-circle arcs at corners,
assembled into a single fan). He avoids shaders entirely. This works but requires
more geometry, manual outline generation (two concentric generators in strip mode),
and doesn't get free anti-aliasing or shape combination.


### Outlines and shadows with SDFs
Outline : render pixels where `abs(distance) < thickness`. One parameter.
Shadow  : evaluate the same SDF with an offset position and larger size. Darken those pixels.
Glow    : smoothstep over a wider distance band around the shape edge.

Pezzza achieves shadows by generating two vertex sets (inner/outer) with different colors
in triangle strip mode. The SDF approach is simpler: just shift the evaluation center
downward and expand the radius slightly.


## Layout principles
Same as Pezzza's approach. These are independent of rendering technique:
- Centralized spacing constants. All gaps between elements use the same value.
- Nested radius rule: inner_radius = outer_radius - spacing.
  This keeps edges parallel between nested containers and avoids the "uneven gap" look.
- Elements placed at top/bottom of containers with equal spacing for balance.


## Animation system
A single primitive: the interpolated variable.
- Has a current value and a target value.
- Every frame, current moves toward target at a configured speed.
- Setting the target to a new value is all you do. The animation happens automatically.

Used for: hover scale, selection borders, tooltip opacity, any transition.
Fast interpolation speed for responsive feel. No keyframes, no tweening library.

Implementation: `current += (target - current) * speed * dt`
That's exponential decay toward the target. Simple, framerate independent, no state machine.


## Visual style
- Drop shadows: SDF evaluated at offset position (shifted down a few pixels).
  Increases offset when element "lifts" (hover). Pezzza does the same conceptually.
- Color with transparency for text: same color everywhere, slight alpha. Tints consistently.
- Smoked glass effect for tooltips (blurred/darkened background behind floating element).
- Hatched pattern for empty/background areas to increase contrast with filled content.
- Borders/outlines on selected elements via SDF outline rendering.
- Hover: slight scale increase on the element, animated via interpolated variable.


## Widgets
Built entirely from SDFs + interpolated variables + spacing constants:
- Buttons       : rounded rect SDF with shadow, scale on hover, outline on selection
- Progress bars : outer SDF as track, inner SDF as fill (intersection of two rects)
- Timelines     : container SDF with nested colored segments (multiple rect SDFs)
- Tooltips      : floating rounded rect SDF with smoked glass, animated opacity
- Labels        : text positioned with spacing rules inside containers
- Containers    : rounded rect SDF grouping child elements with consistent padding

