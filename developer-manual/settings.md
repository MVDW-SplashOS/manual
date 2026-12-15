# Settings

Your app can put its settings in the Settings app of SplashOS, under **Apps**,
next to Wi-Fi, Sound and the rest. The user finds everything in one place, and
your app needs no preferences window of its own.

![The settings of the tram example in Settings](images/settings.png)

## How it works

1. Your app installs a file that says which settings it has:

   ```
   /app/share/splashos/settings/<app id>.json
   ```

   That it is there is enough; there is nothing to register. Settings shows a
   page for every app that has one.

2. When the user changes something, Settings writes it to a file of your app:

   ```
   $XDG_CONFIG_HOME/splashos/settings/<app id>.json
   ```

   In a Flatpak, `XDG_CONFIG_HOME` is the app's own folder
   (`~/.var/app/<app id>/config`), which it can always read. Settings knows
   where that is. Only what the user changed is in that file.

3. Your app reads that file, and takes the default from its own declaration
   for everything that is not in it.

Your app does not have to run for any of this. It needs no entry in
`finish-args`, except to [open Settings itself](#a-button-for-settings-in-your-app).

## Settings for the tram

This gives the [tram example](examples/tram) a choice of line, the minutes to
walk to the stop, and a button that asks the timetable again. Do the
[widgets](widgets.md) page first, or start from the finished example.

### 1. The declaration

Make `com.example.Tram.settings.json`:

```json
{
  "api": 1,
  "changed_action": "settings-changed",
  "groups": [
    {
      "title": "Departures",
      "description": "What the icon and the widget show",
      "settings": [
        {
          "key": "line",
          "type": "choice",
          "title": "Line",
          "default": "all",
          "choices": [
            { "value": "all", "title": "All Lines" },
            { "value": "12", "title": "Line 12" },
            { "value": "3", "title": "Line 3" }
          ]
        },
        {
          "key": "walk",
          "type": "number",
          "title": "Walk to the Stop",
          "subtitle": "Minutes. Trams that leave before you can be there are left out",
          "min": 0,
          "max": 30,
          "default": 0
        }
      ]
    },
    {
      "title": "Timetable",
      "settings": [
        {
          "type": "action",
          "title": "Departures Now",
          "subtitle": "Ask the timetable again",
          "action": "refresh",
          "button": "Refresh"
        }
      ]
    }
  ]
}
```

- `const API = 1` in a script, `"api": 1` here: the version of this manual the
  file is made for. It must be there.
- Settings are in **groups**, shown as boxes with a title, as on the other
  pages of Settings.
- The **key** is the name in the file your app reads. Never change a key
  later: the user's choice would be lost.
- **Always give a default.** Your app reads it too.
- An **action** is a button. It runs an action of your app, the same as a
  [widget action](widgets.md). Here it is `refresh`, which the app has
  already.
- `changed_action` comes in [step 4](#4-hear-about-changes).

All types and fields are in the [reference](#reference) below.

### 2. Install it

One line more in the manifest. The name of the file must be the app id:

```yaml
      # its settings, in Settings
      - install -Dm644 com.example.Tram.settings.json /app/share/splashos/settings/com.example.Tram.json
```

### 3. Read the values

The defaults from the declaration, with the user's choices on top. In Python:

```python
ID = "com.example.Tram"
DECLARATION = f"/app/share/splashos/settings/{ID}.json"


def settings():
    """The defaults of the declaration, with the user's choices on top."""
    with open(DECLARATION) as f:
        declared = [s for g in json.load(f)["groups"] for s in g["settings"] if "key" in s]
    values = {s["key"]: s["default"] for s in declared}
    path = os.path.join(GLib.get_user_config_dir(), "splashos", "settings", ID + ".json")
    try:
        with open(path) as f:
            chosen = json.load(f)
    except (OSError, ValueError):
        chosen = {}
    for key, default in values.items():
        # the file can be changed by hand: only take what fits
        if type(chosen.get(key)) is type(default):
            values[key] = chosen[key]
    return values
```

- Without a file, or with a broken one, these are the defaults. That is how
  your app starts the first time.
- The file belongs to the user, who can change it by hand. Check what you
  read: a number may be out of range, a choice may not exist.

The tram uses them when it writes the data for its icon and widget. The line
leaves out departures; the minutes to walk go to the script, which leaves out
the trams you can no longer catch as time goes by:

```python
    chosen = settings()
    if chosen["line"] != "all":
        departures = [d for d in departures if d["line"] == chosen["line"]]
    ...
    json.dumps({"departures": departures, "walk": chosen["walk"]})
```

### 4. Hear about changes

The user changes a setting while your app is closed, or while it runs. There
are two ways to hear about it:

- **`changed_action`** in the declaration: Settings runs this action of your
  app after every change, with the key as its target (a string). If the app
  is not running, D-Bus starts it, as for a widget action. For that, the app
  needs a D-Bus service file and `DBusActivatable=true` in its desktop file:
  see [widgets](widgets.md). The tram writes its data again:

  ```python
  # Settings runs this after every change, with the key that changed
  changed = Gio.SimpleAction.new("settings-changed", GLib.VariantType.new("s"))
  changed.connect("activate", lambda *_: write_data())
  self.add_action(changed)
  ```

  Use this when something outside your window must follow the setting at
  once, like an icon, a widget or a background service.

- **Watch the file** while your app runs, and read it when it starts. That
  is enough when the setting only matters while a window is open:

  ```python
  path = os.path.join(GLib.get_user_config_dir(), "splashos", "settings", ID + ".json")
  os.makedirs(os.path.dirname(path), exist_ok=True)
  self.monitor = Gio.File.new_for_path(path).monitor_file(Gio.FileMonitorFlags.WATCH_MOVES, None)
  self.monitor.connect("changed", lambda *_: self.apply(settings()))
  ```

  Settings writes a new file and renames it over the old one, so you never
  read half a file. Watch with `WATCH_MOVES`, keep the monitor in a variable
  (Python drops it otherwise), and make the folder first: a missing folder
  cannot be watched.

### 5. A button for Settings in your app

A button or menu item that opens your page in Settings, over D-Bus. Settings
starts if it is not running:

```python
def open_settings(*_):
    bus = Gio.bus_get_sync(Gio.BusType.SESSION)
    bus.call("com.splashos.Settings", "/com/splashos/Settings",
             "org.freedesktop.Application", "ActivateAction",
             GLib.Variant("(sava{sv})", ("show-panel", [GLib.Variant("s", f"app/{ID}")], {})),
             None, Gio.DBusCallFlags.NONE, -1, None, None)
```

A Flatpak may only talk to Settings with this in its `finish-args`:

```yaml
  - --talk-name=com.splashos.Settings
```

From a terminal it is `splash-settings app/com.example.Tram`.

### 6. Try it

```sh
flatpak run org.flatpak.Builder --user --install --force-clean build com.example.Tram.yml
```

Open Settings, and Tram is under **Apps**. Choose a line: the widget follows
within two seconds.

To try a change of the declaration without building, Settings looks in your
home directory first:

```sh
mkdir -p ~/.local/share/splashos/settings
cp com.example.Tram.settings.json ~/.local/share/splashos/settings/com.example.Tram.json
```

Settings reads it again every time you open the page; an app that was not
under Apps yet appears when Settings starts again. Start `splash-settings`
in a terminal to see what is wrong with it. When you are done, **remove that
file**, or it stays in front of the installed one. Your app still reads the
installed declaration for its defaults.

## Good manners

- **Few settings.** Only what people really want to change. A good default is
  better than a setting.
- **Not the system's.** Dark style, accent colour, language and time are in
  Settings already, for every app. Follow them.
- **Titles like the rest of SplashOS**: short, with capitals ("Walk to the
  Stop"). Say what a setting does in its subtitle, not in its title.
- **Keys are forever.** Add new keys; do not rename old ones.
- **Settings is not storage.** Accounts, passwords and lists belong in your
  app. A password does not belong in this file at all: use the
  [Secret portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.Secret.html).

## Reference

### The declaration

`/app/share/splashos/settings/<app id>.json` (for an app of the system:
`/usr/share/splashos/settings/<app id>.json`).

| Field | | |
|---|---|---|
| `api` | required | `1` |
| `groups` | required | the groups, in order |
| `changed_action` | | an action of the app, run after every change with the key as target |

A **group**:

| Field | | |
|---|---|---|
| `title` | | a [text](#texts-in-more-languages) |
| `description` | | a text under the title |
| `settings` | required | the settings, in order |

A **setting**:

| Field | | |
|---|---|---|
| `type` | required | `switch`, `choice`, `text`, `lines`, `password`, `number` or `action` |
| `key` | required, not for `action` | `a`-`z`, `0`-`9`, `-`, `_` and `.`, at most 64; one setting per key |
| `title` | required | a text |
| `subtitle` | | a text under the title. A `text` setting shows it when the pointer is on it |
| `default` | | the value without a choice of the user |
| `enabled_when` | | the setting can only be changed while other settings have these values: `{"notify": true}` |

The **types**, and what they put in the file:

| Type | Shown as | Value | Fields |
|---|---|---|---|
| `switch` | a switch | `true` or `false` | default `false` |
| `choice` | a list to choose from | the `value` of the choice | `choices`: `[{"value": "12", "title": "Line 12"}, ...]`, at most 50; default the first |
| `text` | a line to type in, saved with ✓ or Enter | a string | default `""` |
| `lines` | a box for several lines, under a row that opens it; saved a moment after typing stops | a string, lines separated by `\n`, at most 32 KiB | default `""`, `monospace`: `true` for code-like text (rules, lists of addresses), `placeholder`: a text under the box that says what goes in it |
| `password` | like `text`, shown as dots | a string | no `default` (it is ignored). The values file is written readable by the user only (0600), but it is not encrypted: SplashOS has no keyring yet |
| `number` | a number with − and + | a number | `min` (0), `max` (100), `step` (1), `digits` after the point (0); whole numbers without `digits` are saved without `.0` |
| `action` | a button | nothing | `action` (required), `target` (a string for the action), `button` (its label; the title without one), `style`: `"destructive"` for a red button, `confirm`: a question to ask first |

An action without `confirm` runs at once. With it, Settings asks with the
title as the button:

```json
{ "type": "action", "title": "Forget Stops", "action": "forget",
  "style": "destructive", "confirm": "Your saved stops are removed." }
```

### Texts in more languages

Every text can also be an object of languages. Settings shows the user's
language, else `en`:

```json
"title": { "en": "Walk to the Stop", "nl": "Lopen naar de halte", "de": "Weg zur Haltestelle" }
```

A language can also have a country: `pt_BR` goes before `pt`.

### The values file

`$XDG_CONFIG_HOME/splashos/settings/<app id>.json`, as your app sees it: one
JSON object with the keys the user changed.

```json
{
  "line": "12",
  "walk": 5
}
```

- Settings only adds and changes keys. It never removes a key, also not one
  your app wrote.
- Your app may write the file too, for a setting it also has in its own
  window. Settings shows the change while its page is open. Write a new file
  and rename it (`GLib.file_set_contents` does), and keep the keys you do not
  change.

### Limits

What does not fit is left out; the rest of the page still works. Start
`splash-settings` in a terminal to see what was left out and why.

| | |
|---|---|
| The declaration | at most 64 KiB, at most 100 settings |
| The values file | at most 64 KiB; bigger is read as empty |
| Texts | at most 300 characters; never markup (`<b>` is shown as it is) |
| Choices | at most 50 |

### When it does not work

| What you see | What to do |
|---|---|
| Your app is not under Apps | Is the name of the file exactly the app id, and is the app id that of the desktop file? Look with `flatpak run --command=ls com.example.Tram /app/share/splashos/settings` |
| "The settings of … cannot be shown" | The file is not JSON, or `api` is missing; the page says which |
| A setting is missing | Start `splash-settings` in a terminal: it says why it left it out |
| Your app does not follow a change | Does it read the file from `GLib.get_user_config_dir()`? Look at `~/.var/app/<app id>/config/splashos/settings/` |
| A button or `changed_action` does nothing ("… did not respond") | The action must exist in the app, and the app must be D-Bus activatable: see [widgets](widgets.md) |
| Your button for Settings does nothing | `--talk-name=com.splashos.Settings` in `finish-args` |

Next: back to the [overview](README.md).
