# Reference

Everything a script can do, for API 1. [Adaptive icons](adaptive-icons.md) and
[widgets](widgets.md) explain how to use it.

## Files

| | |
|---|---|
| `/app/share/splashos/live/<app id>/main.rhai` | The script |
| next to it | Pictures that come with the app |
| `$XDG_DATA_HOME/splashos/live/<app id>/data.json` | What the app knows |
| next to it | Pictures that the app made |
| `~/.local/share/splashos/live/<app id>/` | Wins from the installed folder, to try things out |

`<app id>` is the name of the desktop file without `.desktop`.

## Settings

Constants at the top of the script. Write the value itself: `const FPS = 20 + 4;`
is not seen.

| Constant | Meaning | Without it |
|---|---|---|
| `API` | The version of this reference that the script is made for: `1` | An error |
| `FPS` | Frames a second, a whole number from 1 to 30 | 1 |
| `FACE` | The picture next to the script that the icon is drawn on, such as `"face.svg"` | No face: the script draws everything |
| `WIDGET_SIZES` | A list of `"small"`, `"medium"`, `"large"` | `["small"]` |
| `NEEDS` | What of the system the script wants to know: `["battery"]` | Nothing |
| `RENDERER` | The D-Bus name that draws frames for `c.frame` | None |

## Functions you write

| | |
|---|---|
| `fn icon(c, ctx)` | Draws a frame of the app's icon |
| `fn widget(c, ctx)` | Draws a frame of a widget |
| `fn fps(ctx)` | Optional: how many frames a second it wants now, instead of `FPS`. Asked again after every frame. This `ctx` has `data`, `surface`, `size`, `width` and `height`. It counts with animations off as well, where `FPS` does not: ask for more than 1 there only when the user chose that for your app. A shell from before December 2026 does not call it |

At least one of the first two. You can have any other functions next to them.

## `ctx`

| Field | |
|---|---|
| `ctx.t` | Seconds since it came into view, with a fraction. Can start again at 0 at any moment |
| `ctx.now` | The local date and time, see below |
| `ctx.data` | What the app wrote, or `()` |
| `ctx.system` | What was asked for with `NEEDS`, see [widgets](widgets.md#what-the-system-knows) |
| `ctx.surface` | Where this is drawn: `"icon"` or `"desktop"` |
| `ctx.size` | `"small"`, `"medium"` or `"large"`. `""` for an icon |
| `ctx.width`, `ctx.height` | The size of the canvas |

`ctx.now`:

| Field | |
|---|---|
| `year`, `month`, `day` | `month` and `day` from 1 |
| `weekday` | 1 is Monday, 7 is Sunday |
| `hour`, `minute` | 0 to 23, 0 to 59 |
| `second` | With a fraction. `.second.floor()` for whole ones |
| `unix` | Whole seconds since 1970, to compare with times in your data |
| `format(text)` | As text in the user's language: `format("%H:%M")`, `format("%a")`, `format("%b")`. The codes are those of [GDateTime](https://docs.gtk.org/glib/method.DateTime.format.html) |

## Colours

| | |
|---|---|
| `c.color("#ff5d4f")` | For everything after it. Also `"red"`, `"rgb(255,93,79)"`, `"rgba(255,93,79,0.5)"` |
| `c.color("#ff5d4f", alpha)` | The same, `alpha` from 0 (invisible) to 1 |
| `c.gradient(x1, y1, x2, y2, from, to)` | From one colour at `x1,y1` to another at `x2,y2` |

Every frame starts with black.

## Shapes and text

| | |
|---|---|
| `c.fill_circle(x, y, radius)` | `x,y` is the middle |
| `c.fill_rect(x, y, width, height, corner)` | `corner` is the radius of the corners, 0 for none |
| `c.fill_path(svg)` | The `d` of an SVG `<path>`: `"M10 10h20v20z"` |
| `c.stroke_path(svg, width)` | The line of such a path |
| `c.line(x1, y1, x2, y2, width)` | With round ends |
| `c.arc(x, y, radius, from, to, width)` | Part of a ring, in degrees clockwise from the top. 0 to 360 is the whole ring |
| `c.text(text, x, y, size)` | `x,y` is the middle of the text. Becomes smaller when it does not fit |
| `c.label(text, x, y, width, size)` | One line that begins at `x`, with `y` at half its height. Cut off with … when it is wider than `width` |

`text` and `label` can have a font at the end: `"Cantarell Heavy"`. Without it,
`text` is bold and `label` is not.

## Pictures, frames and actions

| | |
|---|---|
| `c.image(name, x, y, width, height, corner)` | A [picture](widgets.md#pictures). `false` when there is none (yet) |
| `c.frame(x, y, width, height, corner)` | The newest [frame of the app](widgets.md#draw-it-yourself). `false` when there is none (yet) |
| `c.action(name, x, y, width, height)` | [Something to press](widgets.md#something-to-press), in a widget |
| `c.action(name, text, x, y, width, height)` | The same, with a text for the app |

## Moving and cutting

| | |
|---|---|
| `c.translate(x, y)` | Move 0,0 |
| `c.rotate(degrees)` | Clockwise around 0,0 |
| `c.scale(by)`, `c.scale(x, y)` | Larger or smaller, from 0,0 |
| `c.clip_rect(x, y, width, height, corner)` | From here on, draw only inside this |
| `c.clip_circle(x, y, radius)` | The same with a circle |
| `c.save()`, `c.restore()` | Remember and bring back all of the above, and the colour |

## Time and numbers

| | |
|---|---|
| `cycle(t, period)` | 0 to 1 in `period` seconds, then again from 0 |
| `wave(t, period)` | 0 to 1 and back in `period` seconds, smoothly |
| `ease(x)` | 0 to 1 with a soft start and end. `ease(ctx.t / 0.5)` for something that happens once, in half a second |
| `lerp(a, b, x)` | `a` when `x` is 0, `b` when it is 1, between them otherwise |
| `clamp(x, low, high)` | `x`, but not outside `low` to `high` |

Rhai has the usual mathematics too: `.floor()`, `.round()`, `.abs()`, `sin(x)`,
`cos(x)`, `sqrt(x)`, `PI()`. `sin` and `cos` use radians and need a number with
a fraction.

### Surprises in Rhai

- `7 / 2` is `3`. For a fraction, one side must have one: `7 / 2.0`.
- A function does not see variables outside it. It does see constants, as
  `global::NAME`. Give the rest as arguments.
- Nothing is `()`. A field that is not there is also `()`, but a field *of*
  `()` is an error: check `ctx.data != ()` first.
- Text with values in it: `` `${minutes} min` ``.

## Limits

Scripts run inside the shell, so a script can do nothing but draw.

| | |
|---|---|
| Files, network, other programs, `import`, `eval`, `sleep` | Not available |
| `main.rhai`, `data.json` | 64 KiB each |
| Operations in a frame | 20,000 |
| Shapes, texts, pictures, clips and actions in a frame | 300 |
| `save` without `restore` | 16 |
| Text in `c.text`, in `c.label` | 32, 256 characters |
| Text in a variable | 4096 bytes |
| List, map | 512 items, 128 fields |
| Pictures | 16 for a script, 8 MB each |

## `splash-shell --preview`

```
splash-shell --preview SCRIPT OUT.png [options]
```

| | |
|---|---|
| `--widget small` | The widget in this size. Without it: the icon |
| `--time 2.5` | `ctx.t` |
| `--data file.json` | `ctx.data` |
| `--system file.json` | What `ctx.system` gets its fields from |

It prints what the script prints, its actions, and its mistakes. `c.frame` is
always `false` here.

## When it does not work

If anything is wrong, the app shows its normal icon and the shell says why:

```sh
journalctl -b -t splash-shell | grep 'live icon'
```

| | |
|---|---|
| Nothing there, normal icon | The script is not found. Is the name of the folder exactly that of the desktop file? Look with `flatpak run --command=ls com.example.Sun /app/share/splashos/live` |
| The app is not there at all | The program in `Exec` does not exist. Or log out and in, once |
| An old version is shown | Is there still a folder in `~/.local/share/splashos/live`? |
| `no const API` | Add `const API = 1;` |
| `this is for API ...` | The shell is older than the script |
| `no function ...` | `icon` and `widget` need exactly two arguments |
| `there is no picture ...` | The file in `FACE` is not next to the script |
| `Too many operations` | A loop that does not end, or is too long |
| `Function not found: ... (Canvas, ...)` | The name, or the number of arguments, is wrong |
| `Variable not found` | Often a constant without `global::`, or a variable from outside the function |
| `renderer ...` | Start it yourself to see its errors: `flatpak run --command=globe-renderer com.example.Globe` |
| It moves in steps | Set `FPS`. Or animations are off: then only `fn fps(ctx)` counts |

A press that does nothing says why under `action`:

```sh
journalctl -b -t splash-shell | grep action
```

After a mistake, an icon is tried again when the overview is opened, and a
widget when the script changes.

## What stays the same

A script for API 1 keeps working on later versions of SplashOS. New things are
added as new fields, functions, constants and places. Anything else gets a new
API number.
