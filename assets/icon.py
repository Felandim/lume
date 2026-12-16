"""Render the Lume launcher icon from simple geometric primitives."""
from math import pi
from pathlib import Path

import cairo

surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, 512, 512)
ctx = cairo.Context(surface)
ctx.translate(256, 256)

# Graphite tile with a fine edge for contrast against dark docks.
for i, (x, y) in enumerate(((119, -119), (119, 119), (-119, 119), (-119, -119))):
    ctx.arc(x, y, 119, (i - 1) * pi / 2, i * pi / 2)
ctx.close_path()
ctx.set_source_rgb(0.17, 0.17, 0.17)
ctx.fill_preserve()
ctx.set_source_rgb(0.30, 0.30, 0.30)
ctx.set_line_width(4)
ctx.stroke()

# Keep the gap and hands distinct even at 24 px.
ctx.set_source_rgb(1, 1, 1)
ctx.set_line_width(30)
ctx.set_line_cap(cairo.LINE_CAP_ROUND)
ctx.set_line_join(cairo.LINE_JOIN_ROUND)
ctx.arc(0, 0, 151, -pi / 2, 5 * pi / 4)
ctx.stroke()
ctx.move_to(0, -78)
ctx.line_to(0, 0)
ctx.line_to(62, 36)
ctx.stroke()
surface.write_to_png(str(Path(__file__).with_name("io.lume.Timer.png")))
