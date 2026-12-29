# Blood desktop browser

The desktop browser uses Blood's native UI library and the Blood Browser engine.
Each tab has its own page, navigation history, and live viewport. Use the
address bar to enter a URL or search DuckDuckGo. The toolbar provides back,
forward, reload, and stop. Use the three-dot menu to reorder the selected tab
or open Bookmarks or History.

The active tab displays the engine's rendered pixels through a private shared
buffer as HTML, styles, and images load. Older engine builds use a live PNG
stream for compatibility. Window controls appear in the tab strip on Wayland
when the compositor leaves decorations to the app. Other desktops provide
the controls in their native title bar.

| Shortcut | Action |
|---|---|
| Ctrl+L | Focus the address bar |
| Ctrl+T / Ctrl+W | Open / close a tab |
| Ctrl+Tab / Ctrl+Shift+Tab | Next / previous tab |
| Ctrl+Shift+Page Up / Page Down | Move the selected tab left / right |
| Alt+Left / Alt+Right | Back / forward |
| Ctrl+R or F5 / Esc | Reload / stop loading |
| Ctrl+D | Toggle bookmark |
| Ctrl+H | Open browsing history |

Use the star to save or remove a bookmark. The Bookmarks and History views
let you reopen pages, remove bookmarks, or clear browsing history. On restart,
Blood restores the order of open tabs, their last committed addresses, and the
selected tab. Restored pages load again, so form contents and each tab's
back/forward stack start fresh. The profile also holds the engine's cookies and
local storage. It lives under `$XDG_DATA_HOME/blood-desktop` or
`~/.local/share/blood-desktop`. Set `BLOOD_DESKTOP_PROFILE` to an absolute
directory to use a separate profile.

## Extensions

Select the puzzle-piece button to open **Extensions**. Enter the absolute path
to an unpacked Chrome Manifest V3 extension folder containing `manifest.json`,
then choose **Load unpacked**.
Select an installed extension's name to run its action. If it has a popup,
Blood opens it in a tab. Use **Remove** to uninstall it. Installed extensions
are loaded again from their original directories on startup.

Compatibility depends on the APIs the Blood engine implements, including
content scripts, background workers, and extension actions. Chrome Web Store
installation, packed CRX files, and the full Chrome extension API are
unsupported.

## Build and run

Install Blood 0.0.25 for the desktop app, along with Git and the dependencies in the
[Blood UI documentation](https://github.com/anomalyco/blood/tree/v0.0.25/pkg/ui).
On Linux, these include Clang 19 or newer, Vulkan, wgpu-native v29, and the
Wayland, XCB, xkbcommon, FreeType, HarfBuzz, and Fontconfig development files.
Build the engine from the same checkout with its Blood 0.0.21 pin to enable
the shared viewport. The launcher also supports an engine on `PATH`.
From the repository root, run:

```sh
mkdir -p apps/desktop/native/.blood/bin
BLOOD_TOOLCHAIN=0.0.21 blood build app.main -o apps/desktop/native/.blood/bin/blood-browser
sh apps/desktop/native/build.sh
sh apps/desktop/native/run.sh
```

The build script checks out the pinned Blood source in a temporary directory.
It applies the Wayland window-controls patch before building.
Set `BLOOD_SOURCE_REPO` to a local Git repository containing the v0.0.25 tag
to avoid another download.
The desktop build finds `clang`, `clang-21`, `clang-20`, or `clang-19` on
`PATH`. Set `BLOOD_CC` to the executable path if you use a custom Clang
installation. Set it for the engine build as well if `clang` is unavailable
on `PATH`.

The engine build can use several GiB of RAM. If the system terminates it under
memory pressure, free memory before retrying. You can build and run the desktop
with an existing engine on `PATH` while preparing the matching engine build.

Blood's page processes are not a security sandbox for untrusted content. See
[SECURITY.md](../../SECURITY.md).
