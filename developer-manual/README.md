# Developer manual

![Widgets on the desktop](images/desktop.png)

1. [Setup](setup.md) - build, install and share an app. SplashOS apps are
   Flatpaks.
2. [Adaptive icons](adaptive-icons.md) - an app icon that moves, or shows what
   is going on. Start here after the setup.
3. [Widgets](widgets.md) - the same on the desktop, with parts to press,
   pictures, what the system knows, and frames that your app draws itself.
4. [Settings](settings.md) - your app's settings in the Settings app, also
   when your app is not running.
5. [Accounts](accounts.md) - use the Google account the user signed in to in
   Settings.
6. [Reference](reference.md) - everything a script can do, the limits, and
   what to do when it does not work.

## Examples

| | |
|---|---|
| [`examples/sun`](examples/sun) | An adaptive icon. The app of the tutorial |
| [`examples/tram`](examples/tram) | Icon and widget with data of the app, actions, and settings |
| [`examples/globe`](examples/globe) | A widget that the app draws itself |
| [`examples/scripts`](examples/scripts) | Only scripts: a clock, water, and what the system knows |

The first three are complete apps. `examples/render.sh` draws the pictures in
`images/` from them (not `desktop.png`, a screenshot), so run it after
changing an example.
