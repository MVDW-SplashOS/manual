# Setup

SplashOS has no package manager for the system, and its system files cannot be
changed. **Every app is a Flatpak**, and so are the tools to make one. You need
nothing else, and nothing here needs root.

## 1. Install the tools

Flathub is already set up on SplashOS. In a terminal (`Ctrl+Alt+T`):

```sh
flatpak install flathub org.flatpak.Builder org.gnome.Platform//51 org.gnome.Sdk//51
```

| | |
|---|---|
| `org.gnome.Platform` | What your app runs on: GTK 4, libadwaita, Python and more |
| `org.gnome.Sdk` | The same with compilers, to build it |
| `org.flatpak.Builder` | Builds an app from a manifest |

Together they take about 4 GB. `51` is a version of the GNOME platform. Use a
newer one when there is, also in your manifest.

## 2. The files of an app

```
com.example.Sun.yml        the manifest: how to build and install
com.example.Sun.desktop    the name, the icon, what to start
com.example.Sun.svg        the normal icon
sun                        the program
live/                      the adaptive icon and the widget
  main.rhai                  the script
  face.svg                   pictures it uses
```

Choose an id like `com.example.Sun` (a domain of yours, backwards) and use it
everywhere: file names, icon, and the id in your code. Flatpak only passes on
files to the system that begin with it.

This is the manifest of the [sun example](examples/sun):

```yaml
id: com.example.Sun
runtime: org.gnome.Platform
runtime-version: "51"
sdk: org.gnome.Sdk
command: sun
finish-args:
  - --socket=wayland
  - --device=dri
modules:
  - name: sun
    buildsystem: simple
    build-commands:
      - install -Dm755 sun /app/bin/sun
      - install -Dm644 com.example.Sun.desktop -t /app/share/applications
      - install -Dm644 com.example.Sun.svg -t /app/share/icons/hicolor/scalable/apps
      # the adaptive icon
      - install -Dm644 live/* -t /app/share/splashos/live/com.example.Sun
    sources:
      - type: dir
        path: .
```

The last `install` line is all that SplashOS adds. An adaptive icon or widget
needs no entry in `finish-args`.

## 3. Build and install it

In the folder of the app:

```sh
flatpak run org.flatpak.Builder --user --install --force-clean build com.example.Sun.yml
flatpak run com.example.Sun
```

Run the first line again after every change. `build` and `.flatpak-builder` are
made by it; leave them out of your repository.

The app is in the app grid (`Super+A`). If this is the first app you installed
with `--user`, log out and in once: the session looks for the folder of your
own apps when it starts.

Remove it with `flatpak uninstall --user com.example.Sun`.

## 4. Change the script without building

Building again for every little change of a script is slow. The shell looks in
your home directory first:

```sh
mkdir -p ~/.local/share/splashos/live
cp -r live ~/.local/share/splashos/live/com.example.Sun
```

Now edit the files there. A widget on the desktop follows within two seconds;
an icon when you open the overview again. When you are done, copy them back to
`live/` and **remove that folder**, or it stays in front of the installed one.

To see one frame as a picture, with the mistakes in the terminal:

```sh
splash-shell --preview live/main.rhai out.png
```

## 5. Share it

As one file that others can open or install with `flatpak install`:

```sh
flatpak run org.flatpak.Builder --repo=repo --force-clean build com.example.Sun.yml
flatpak build-bundle repo sun.flatpak com.example.Sun
```

For everyone, with updates: [publish it on Flathub](https://docs.flathub.org/docs/for-app-authors/submission).
On other systems the `live` folder does nothing, so the same Flatpak works
everywhere.

Next: [your first adaptive icon](adaptive-icons.md).
