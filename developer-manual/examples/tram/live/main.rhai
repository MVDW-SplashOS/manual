// The minutes to the next tram, as icon and as widget. The app writes the
// departures of the coming hours once; this counts down by itself, also
// when the app is closed.
const API = 1;
const FACE = "face.svg";
const WIDGET_SIZES = ["small", "medium"];

// The departures that are still to come, and that you can still catch:
// `walk` is the minutes to the stop, a setting of the app.
fn coming(ctx) {
    if ctx.data == () || ctx.data.departures == () {
        return [];
    }
    let walk = if ctx.data.walk == () { 0 } else { ctx.data.walk };
    let leave = ctx.now.unix + walk * 60;
    ctx.data.departures.filter(|d| d.at > leave)
}

// Line and minutes, with a ring that empties in the last ten minutes.
fn next_tram(c, ctx) {
    let trams = coming(ctx);
    c.color("white");
    if trams.is_empty() {
        // no data yet, or the last one has left
        c.text("–", 64, 64, 50);
        return;
    }
    let seconds = trams[0].at - ctx.now.unix;
    c.text(`${trams[0].line}`, 64, 30, 18);
    c.text(`${seconds / 60}`, 64, 64, 48);
    c.text("min", 64, 98, 16);
    c.color("white", 0.25);
    c.arc(64, 64, 49, 0, 360, 4);
    c.color("white");
    c.arc(64, 64, 49, 0, clamp(seconds / 600.0, 0, 1) * 360, 4);
}

fn icon(c, ctx) {
    next_tram(c, ctx);
}

fn widget(c, ctx) {
    c.gradient(0, 0, 0, ctx.height, "#2fb47c", "#14805a");
    c.fill_rect(0, 0, ctx.width, ctx.height, 0);

    // the same as the icon, at the left
    c.save();
    c.translate(16, 16);
    next_tram(c, ctx);
    c.restore();

    if ctx.size == "medium" {
        let y = 34;
        let trams = coming(ctx);
        for tram in trams.extract(0, 3) {
            c.color("white", 0.15);
            c.fill_rect(164, y - 14, 156, 28, 9);
            c.color("white");
            c.label(`Line ${tram.line}`, 174, y, 70, 14, "Cantarell Bold");
            c.label(`${(tram.at - ctx.now.unix) / 60} min`, 252, y, 60, 14);
            // press: the app opens with this line
            c.action("show-line", tram.line, 164, y - 14, 156, 28);
            y += 34;
        }
        c.color("white", 0.8);
        c.label("Refresh", 174, 140, 60, 13);
        // larger than the text: it has to be easy to hit
        c.action("refresh", 164, 124, 156, 32);
    }
}
