# Adaptive icons

An adaptive icon is an app icon that is drawn while you look at it. It can
move, show the time, or show something the app knows. It is in the dash and
in the app grid.

![A sun that turns](images/sun.png)
![A clock](images/clock.png)
![Water that moves](images/water.png)
![Minutes to the next tram](images/tram.png)

The first picture of each row is the app's normal icon, the others are frames
of the adaptive one.

## How it works

Your app installs a folder with a script:

```
/app/share/splashos/live/<app id>/main.rhai
```

That it is there is enough; there is nothing to register. The shell calls the
function `icon` in it for every frame, and the function draws that frame.

An adaptive icon usually has two layers:

1. **The face**: a picture with everything that stands still, such as the
   background and the dial of a clock.
2. **The drawing**: what the script paints on top, such as the hands.

The face is optional. Without one, the script draws the whole icon.

Your app also keeps its **normal icon**. It is used everywhere else, and in the
overview if the script has a mistake.

Your app does not have to run. The shell runs the script, and only while the
icon can be seen: when the overview is closed, it costs nothing.

## Your first adaptive icon

This makes the sun at the top of this page. Do the [setup](setup.md) first. The
finished app is in [`examples/sun`](examples/sun).

### 1. The normal icon

Make `com.example.Sun.svg`, 128 by 128, as for any app. The icons of SplashOS
itself are a rounded square from 8 to 120 with corners of 23.6, lit from the top
left, without an outline or a shadow around it.

### 2. The face

Copy it to `live/face.svg` and remove everything that will move. For the sun,
that leaves only the blue background:

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
  <defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4aa8f0"/><stop offset="1" stop-color="#1c6fd0"/></linearGradient></defs>
  <rect x="8" y="10" width="112" height="112" rx="26" fill="#000" opacity=".18"/>
  <rect x="8" y="8" width="112" height="112" rx="26" fill="url(#g)"/>
  <rect x="8.75" y="8.75" width="110.5" height="110.5" rx="25.25" fill="none" stroke="#fff" stroke-opacity=".22" stroke-width="1.5"/>
</svg>
```

### 3. The script

Make `live/main.rhai`. The language is [Rhai](https://rhai.rs/book/), which
looks like a mix of JavaScript and Rust.

```rust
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
```

- `const API = 1` says for which version of this manual the script is made. It
  must be there.
- `c` is the canvas. For an icon it is always 128 by 128, with 0,0 at the top
  left, whatever the size on the screen. These are the same numbers as in your
  SVG.
- `ctx` is what the script gets to know. `ctx.t` is the number of seconds
  since the icon came into view.
- `cycle` and `wave` turn time into movement: `cycle` goes from 0 to 1 and
  starts again, `wave` goes smoothly from 0 to 1 and back.
- To turn something around the middle, move the canvas there (`translate`),
  turn it (`rotate`) and draw around 0,0. `save` and `restore` undo that for
  the next ray.

**A script remembers nothing between frames.** Do not think "move it a bit
further", but "where is it at time `t`?". That is also why the movement stays
smooth when a frame is skipped.

### 4. Look at it

```sh
splash-shell --preview live/main.rhai out.png --time 2
```

This draws the frame at 2 seconds. `print(...)` in the script shows up in the
terminal here; it does nothing in the real shell.

### 5. Install it

```sh
flatpak run org.flatpak.Builder --user --install --force-clean build com.example.Sun.yml
```

Open the app grid with `Super+A`. For quick changes after this, see
[change the script without building](setup.md#4-change-the-script-without-building).

## Showing what your app knows

A script cannot read files or use the network. Your app writes what the icon
needs to a file, and the script finds it in `ctx.data`:

```
$XDG_DATA_HOME/splashos/live/<app id>/data.json
```

In a Flatpak, `XDG_DATA_HOME` is the app's own folder, which it can always
write to. The shell knows where that is. In Python:

```python
folder = os.path.join(GLib.get_user_data_dir(), "splashos", "live", "com.example.Tram")
os.makedirs(folder, exist_ok=True)
GLib.file_set_contents(os.path.join(folder, "data.json"), json.dumps(data).encode())
```

- `GLib.file_set_contents` writes another file and renames it, so the shell
  never sees half a file. Without GLib, do that yourself.
- Write only when something changed. The shell sees a new file by itself.
- Without a file, or with a broken one, `ctx.data` is `()`. The script must
  handle that: it is how the icon looks before your app has run.
- Anyone who sees the screen sees the icon. Leave private things out.

### Write the future, not only the present

Your app does not run all the time, but the icon is there all day. So give it
what is coming, with times, and let the script pick what is right *now*. The
[tram example](examples/tram) has the departures of the coming hours:

```json
{ "departures": [ { "line": "12", "at": 1797090000 }, { "line": "3", "at": 1797090600 } ] }
```

```rust
// The departures that are still to come.
fn coming(ctx) {
    if ctx.data == () || ctx.data.departures == () {
        return [];
    }
    let unix = ctx.now.unix;
    ctx.data.departures.filter(|d| d.at > unix)
}
```

With `ctx.now.unix` the script counts down by itself, and goes on to the next
tram while the app is closed.

Try it with a file of your own: `--data test.json`.

## Good manners

- **Animations off.** For someone who turned animations off, `ctx.t` stays 0
  and the icon is drawn once a second. So make sure that the frame at `t = 0`
  is complete. It is best when it looks like your normal icon.
- **Small.** The icon can be a lot smaller than 128. Look at it at 48.
- **Calm.** It is one of many icons on the screen. Do not blink.
- **Few frames.** A clock with a ticking hand needs 1 a second; 20 to 24 is
  enough for smooth movement.

Next: [widgets](widgets.md), or the [reference](reference.md).
