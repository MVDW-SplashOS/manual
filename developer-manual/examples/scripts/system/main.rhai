// What the system knows: the battery, and what is playing.
const API = 1;
const WIDGET_SIZES = ["medium"];
const NEEDS = ["battery", "media"];

fn widget(c, ctx) {
    c.gradient(0, 0, 0, ctx.height, "#3b3560", "#1d1a35");
    c.fill_rect(0, 0, ctx.width, ctx.height, 0);

    // () on a computer without a battery
    let battery = ctx.system.battery;
    if battery != () {
        c.color("white", 0.2);
        c.arc(80, 80, 46, 0, 360, 9);
        c.color(if battery.charging { "#57e389" } else { "white" });
        c.arc(80, 80, 46, 0, battery.level * 360, 9);
        c.text(`${(battery.level * 100).round().to_int()}%`, 80, 80, 24);
    }

    // () when nothing plays, and until the user allows it
    let media = ctx.system.media;
    c.color("white");
    c.label(if media == () { "Nothing is playing" } else { media.title }, 152, 70, 168, 17, "Cantarell Bold");
    if media != () {
        c.color("white", 0.7);
        c.label(media.artist, 152, 94, 168, 14);
    }
}
