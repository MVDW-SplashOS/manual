// Water that moves and rises with the day. It has no face: the script
// draws the whole icon.
const API = 1;
const FPS = 20;

// A wave 112 wide, from x, that is filled down to the bottom.
fn wave_path(x, y) {
    let d = `M${x} ${y}`;
    for i in 0..3 {
        d += "q28 -14 56 0t56 0";
    }
    d + "V130H" + x + "z"
}

fn icon(c, ctx) {
    // the body of the icon, and nothing outside of it from here on
    c.color("black", 0.18);
    c.fill_rect(8, 10, 112, 112, 26);
    c.clip_rect(8, 8, 112, 112, 26);
    c.gradient(0, 8, 0, 120, "#f4f8ff", "#d5e2f5");
    c.fill_rect(8, 8, 112, 112, 0);

    // empty at midnight, full a day later
    let day = (ctx.now.hour + ctx.now.minute / 60.0) / 24;
    let level = lerp(112, 24, day);

    c.color("#2f86e6", 0.45);
    c.fill_path(wave_path(8 - 112 + cycle(ctx.t, 5) * 112, level - 4));
    c.color("#2f86e6");
    c.fill_path(wave_path(8 - cycle(ctx.t, 3) * 112, level));
}
