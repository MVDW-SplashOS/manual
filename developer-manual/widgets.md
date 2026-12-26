# Widgets

A widget is the same script, on the desktop. It is larger than an icon, is
always there, and parts of it can be pressed.

![Widgets on the desktop](images/desktop.png)

People add one with the right mouse button on the desktop, **Add Widget**. They
drag it to another place, and change its size or remove it with the right
button. Your app is in that list when its script has a function `widget`.

This page builds on [adaptive icons](adaptive-icons.md): the canvas, time and
data work the same.

- [Your first widget](#your-first-widget)
- [Something to press](#something-to-press)
- [Pictures](#pictures)
- [What the system knows](#what-the-system-knows)
- [Draw it yourself](#draw-it-yourself)

## Your first widget

Add this to `live/main.rhai`. A script can have `icon`, `widget`, or both.

```rust
const API = 1;
const WIDGET_SIZES = ["small", "medium"];

fn widget(c, ctx) {
    c.gradient(0, 0, 0, ctx.height, "#2fb47c", "#14805a");
    c.fill_rect(0, 0, ctx.width, ctx.height, 0);
    c.color("white");
    c.text(ctx.now.format("%H:%M"), ctx.width / 2, ctx.height / 2, 40);
}
```

| Size | `ctx.size` | `ctx.width` x `ctx.height` |
|---|---|---|
| Small | `"small"` | 160 x 160 |
| Medium | `"medium"` | 336 x 160 |
| Large | `"large"` | 336 x 336 |

- Fill the whole canvas. The shell cuts off the corners (a radius of 24), so
  keep text 16 from the edge.
- Offer only sizes that show something more. Use `ctx.size` to decide what.
- `FACE` is only for the icon.

Look at it with

```sh
splash-shell --preview live/main.rhai out.png --widget medium
```

A widget is drawn all day, so a low `FPS` matters more than for an icon. It
stands still behind a maximized or fullscreen window. When it only sometimes
needs a high one, a function `fps(ctx)` says how many frames it wants now:

```rust
fn fps(ctx) { if ctx.data != () && ctx.data.smooth == true { 30 } else { 1 } }
```

## Something to press

![The widget of the tram example](images/tram-widget.png)

`c.action(name, x, y, width, height)` makes a part of the widget do something.
It draws nothing: draw the button yourself.

```rust
c.label("Refresh", 174, 140, 60, 13);
c.action("refresh", 164, 124, 156, 32);
```

The name is an action of your app. One text can go with it, before the
numbers:

```rust
c.action("show-line", tram.line, 164, y - 14, 156, 28);
```

In the app, these are normal `GAction`s of the application:

```python
refresh = Gio.SimpleAction.new("refresh", None)
refresh.connect("activate", lambda *_: write_data())
self.add_action(refresh)

show_line = Gio.SimpleAction.new("show-line", GLib.VariantType.new("s"))
show_line.connect("activate", lambda _, line: self.show(line.get_string()))
self.add_action(show_line)
```

A press starts the app when it does not run. For that, it must be possible to
start it over D-Bus. Two things are needed:

1. In the desktop file: `DBusActivatable=true`
2. A file `com.example.Tram.service`:

   ```ini
   [D-BUS Service]
   Name=com.example.Tram
   Exec=/app/bin/tram --gapplication-service
   ```

   with this in the manifest:

   ```yaml
   - install -Dm644 com.example.Tram.service -t /app/share/dbus-1/services
   ```

The app's id (`application_id`) must be the Flatpak's. An action that only
changes data opens no window, and the app ends by itself after it.

A press anywhere else opens the app. Where two actions overlap, the last one
wins. `--preview` prints the actions and where they are. The
[tram example](examples/tram) has all of this.

## Pictures

```rust
if !c.image("cover.png", 16, 16, 128, 128, 12) {
    // not there, or still being read: draw something else
}
```

The last number is the radius of the corners. The picture fills the rectangle,
and what does not fit is cut off. The shell looks for it in two places:

1. `$XDG_DATA_HOME/splashos/live/<app id>/`, next to `data.json`: what your app
   wrote
2. `/app/share/splashos/live/<app id>/`, next to `main.rhai`: what came with it

It is read again when the file changes. Write it under another name and rename
it, as with the data. Only a name, no folders and no links; PNG, JPEG, SVG and
such, up to 8 MB; 16 pictures for a script. `--preview` only looks next to the
script.

This works for icons as well.

## What the system knows

![Battery and music](images/system-widget.png)

Ask for it with `NEEDS`, and find it in `ctx.system`:

```rust
const NEEDS = ["battery", "media"];

fn widget(c, ctx) {
    let battery = ctx.system.battery;
    if battery != () {
        c.text(`${(battery.level * 100).round().to_int()}%`, 80, 80, 24);
    }
}
```

| Name | Fields | `()` when |
|---|---|---|
| `battery` | `level` (0 to 1), `charging`, `full` | There is no battery |
| `volume` | `level` (0 to 1), `muted` | There is no sound |
| `network` | `kind` (`"wired"`, `"wifi"`, `"none"`), `signal` (0 to 1, or `()`) | Not known yet |
| `media` (private) | `title`, `artist`, `playing`, `app` | Nothing plays, or not allowed |

Always check for `()`. A name that the shell does not know is also `()`, so a
script for a newer shell still works on an older one.

A **private** one says something about the user. The shell asks when the widget
is added, and the answer can be changed in its menu (for an icon: in the menu of
the app). Until then the field is `()`, and the widget must be useful without.

Try it with `--system test.json`; there is one in
[`examples/scripts/system`](examples/scripts/system).

## Draw it yourself

When the canvas is not enough (3D, a map, video, a chart library), your app can
draw the frames. They are made in a process of your app, with any language and
library, in its own sandbox. The shell starts it when the widget comes into
view. The [globe example](examples/globe) does this in Python.

Use this only if you need it. A script costs almost nothing; this keeps a
process of yours running.

### In the script

```rust
const API = 1;
const FPS = 24;
const RENDERER = "com.example.Globe.Renderer";
const WIDGET_SIZES = ["small", "large"];

fn widget(c, ctx) {
    if !c.frame(0, 0, ctx.width, ctx.height, 0) {
        // no frame yet, or the renderer failed
        c.color("#101a33");
        c.fill_rect(0, 0, ctx.width, ctx.height, 0);
    }
    // draw over it as usual
}
```

`c.frame` draws the newest frame in a rectangle, like `c.image`. `RENDERER` is a
D-Bus name: your app's id, or that with a dot and something after it.

### In the app

Own that name on the session bus, with an object at the path that goes with it
(`/com/example/Globe/Renderer`; a `-` becomes `_`), that has this interface:

```xml
<interface name="com.splashos.Renderer1">
  <method name="Render">
    <arg type="a{sv}" name="request" direction="in"/>
    <arg type="h" name="pixels" direction="out"/>
    <arg type="a{sv}" name="about" direction="out"/>
  </method>
  <method name="Stop">
    <arg type="u" name="id" direction="in"/>
  </method>
</interface>
```

`Render` gets:

| `request` | Type | |
|---|---|---|
| `id` | `u` | Which icon or widget: there can be more at the same time |
| `surface`, `size` | `s` | As `ctx.surface` and `ctx.size` |
| `width`, `height` | `i` | The size to draw, in pixels of the screen. At most 2048 |
| `time` | `d` | `ctx.t` |

It answers with a file descriptor of a memfd (or a normal file) with the
pixels, and in `about` the `stride`, an `i`: the bytes from one row to the next.
Without it, that is `width * 4`. The pixels are 4 bytes each, blue, green, red,
alpha, with the colours multiplied by alpha. This is cairo's `ARGB32`. From
OpenGL, use `glReadPixels`.

- The shell asks for the next frame when it draws, one at a time. Nothing is
  asked while the widget cannot be seen.
- The shell has copied a frame when it asks for the next with the same `id`. So
  use one buffer for each `id` again and again.
- Answer within 2 seconds. The first frame, and one after a pause of more than
  5 seconds, may take 20, since your app has to start.
- After a failure the shell shows what the script draws, and tries again after
  10 seconds.
- `Stop` says that an `id` is gone: free its buffer.
- **Quit when nothing was asked for 30 seconds.** The shell starts you again
  when it needs a frame. Do not count on `Stop` for this.

### In the Flatpak

A file `com.example.Globe.Renderer.service` starts it:

```ini
[D-BUS Service]
Name=com.example.Globe.Renderer
Exec=/app/bin/globe-renderer
```

```yaml
- install -Dm755 globe globe-renderer -t /app/bin
- install -Dm644 com.example.Globe.Renderer.service -t /app/share/dbus-1/services
```

An app may always use its own id and names that begin with it, so `finish-args`
needs nothing for this. For the GPU, it needs `--device=dri`.
