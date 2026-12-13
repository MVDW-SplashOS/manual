// A sun that turns, with rays that grow and shrink.
const API = 1;
const FACE = "face.svg";
const FPS = 24;
const YELLOW = "#ffd54a";

fn icon(c, ctx) {
    c.color(global::YELLOW);

    // once around in 16 seconds
    let turned = cycle(ctx.t, 16) * 360;
    // 0 at t = 0, so the first frame is the app's normal icon
    let longer = wave(ctx.t, 4) * 5;

    for i in 0..8 {
        c.save();
        c.translate(64, 64);
        c.rotate(turned + i * 45);
        c.line(0, -30, 0, -39 - longer, 6);
        c.restore();
    }
    c.fill_circle(64, 64, 20);
}
