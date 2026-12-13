// A globe that the app draws itself, in a process of its own.
const API = 1;
const FPS = 24;
const RENDERER = "com.example.Globe.Renderer";
const WIDGET_SIZES = ["small", "large"];

fn widget(c, ctx) {
    if !c.frame(0, 0, ctx.width, ctx.height, 0) {
        // no frame yet, or the renderer failed
        c.color("#101a33");
        c.fill_rect(0, 0, ctx.width, ctx.height, 0);
        c.color("white", 0.2);
        c.fill_circle(ctx.width / 2, ctx.height / 2, ctx.width * 0.36);
    }
    // the script draws over it as usual
    if ctx.size == "large" {
        c.color("white");
        c.label(ctx.now.format("%A %H:%M"), 20, 28, 296, 17, "Cantarell Bold");
    }
}
