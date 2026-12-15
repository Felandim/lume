import cairo,math
s=cairo.ImageSurface(cairo.FORMAT_ARGB32,512,512)
c=cairo.Context(s)
c.translate(256,256)
def gradient(colors):
    g=cairo.LinearGradient(-150,-170,155,170)
    for i,rgb in enumerate(colors):
        g.add_color_stop_rgb(i/(len(colors)-1),*[v/255 for v in rgb])
    c.set_source(g)
for i,(x,y) in enumerate([(128,-128),(128,128),(-128,128),(-128,-128)]):
    c.arc(x,y,111,(i-1)*math.pi/2,i*math.pi/2)
c.close_path()
gradient([(41,81,93),(20,29,54),(54,41,93)])
c.fill_preserve()
c.set_source_rgba(1,1,1,.23);c.set_line_width(6);c.stroke()
gradient([(118,255,218),(114,217,255),(164,139,255)])
c.set_line_width(43);c.set_line_cap(cairo.LINE_CAP_ROUND)
c.arc(0,0,152,-math.pi/2,math.pi*1.29);c.stroke()
c.move_to(0,-66);c.line_to(0,0);c.line_to(61,35);c.set_line_width(38);c.stroke()
c.set_source_rgb(1,1,1);c.arc(0,-152,27,0,math.tau);c.fill()
s.write_to_png("assets/io.lume.Timer.png")
