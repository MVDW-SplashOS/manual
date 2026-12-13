// A clock. It only changes once a second, so it needs no FPS.
const API = 1;
const FACE = "face.svg";

fn hand(c, degrees, length, tail, width) {
    c.save();
    c.translate(64, 64);
    c.rotate(degrees);
    c.line(0, tail, 0, -length, width);
    c.restore();
}

fn icon(c, ctx) {
    let now = ctx.now;
    // whole seconds: the hand ticks
    let second = now.second.floor();
    let minute = now.minute + second / 60.0;
    let hour = now.hour % 12 + minute / 60.0;

    c.color("#16233f");
    hand(c, hour * 30, 19, 0, 6);
    hand(c, minute * 6, 29, 0, 4.5);
    c.color("#ff5d4f");
    hand(c, second * 6, 31, 7, 1.8);
    c.fill_circle(64, 64, 3.4);
}
