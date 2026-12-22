# Accounts

People sign in to Google once, in **Settings → Accounts**. Your app can ask
for that account instead of having a sign-in page of its own. The first time
it asks, SplashOS asks the user; they can take it back in Settings.

There is one service: `youtube`. What you get is the YouTube session, the
cookies a browser would send to youtube.com. It is not an API key and gives no
access to mail or other Google data.

Your Flatpak needs this in `finish-args`:

```yaml
- --talk-name=com.splashos.Accounts
```

## Asking

The service is `com.splashos.Accounts` on the session bus, object
`/com/splashos/Accounts`, interface `com.splashos.Accounts1`.

| Method | What |
|---|---|
| `ListAccounts() → as` | What is signed in: `['youtube']` or empty. Asks nobody |
| `GetSession(s service) → s` | The cookies, in Netscape's format, as curl and yt-dlp read it |
| `RenewSession(s service, s cookies)` | Hands renewed cookies back |

```python
from gi.repository import Gio, GLib

bus = Gio.bus_get_sync(Gio.BusType.SESSION)

def accounts(method, args, reply, done):
    bus.call("com.splashos.Accounts", "/com/splashos/Accounts", "com.splashos.Accounts1",
             method, args, GLib.VariantType(reply), Gio.DBusCallFlags.NONE,
             GLib.MAXINT, None, done)   # no time limit: the user may be thinking

def got(bus, result):
    try:
        cookies, = bus.call_finish(result).unpack()
    except GLib.Error as e:
        print(Gio.DBusError.get_remote_error(e))   # see below
        return
    ...

accounts("GetSession", GLib.Variant("(s)", ("youtube",)), "(s)", got)
```

- Ask when the user does something that needs the account, not when your app
  starts: they then know what the question is about.
- YouTube renews cookies in its answers. Give the new ones back with
  `RenewSession`, or the session ends one day for every app.
- Do not keep the cookies. Ask again; an app that is allowed gets them at
  once. A file for curl belongs in `$XDG_RUNTIME_DIR`, readable for the user
  only, and is deleted after use.

| Error (`com.splashos.Accounts.Error.…`) | What to do |
|---|---|
| `NotSignedIn` | Point to Settings: the action `show-panel` with `accounts`, as for [settings](settings.md) |
| `Denied` | The user said no. Go on without the account, and do not ask again by yourself |
| `Unknown` | There is no such service |
| `Failed` | What you gave to `RenewSession` is no signed-in YouTube session |

Next: [reference](reference.md).
