# xournalpp: exit fullscreen mode with Escape

## Base version

- Upstream release: Xournal++ 1.3.8 (tag `v1.3.8`, commit `938bdb8`, "Release 1.3.8")
- Source: https://github.com/xournalpp/xournalpp
- Distribution used for building: Ubuntu 22.04 (jammy), amd64

## Problem

In fullscreen mode (View -> Toggle fullscreen, or F11) the only way to leave
fullscreen is to press F11 again or use the View menu. Pressing Escape does
nothing.

## Root cause

Xournal++ installs a `key-press-event` handler on the main window in
`MainWindow::MainWindow()` whose only job is to propagate the event to the
focused widget (`gtk_window_propagate_key_event()`). When the focused widget
does not consume Escape, the handler returns `FALSE` and the event is simply
dropped; there is no code path that converts Escape into "leave fullscreen".
The `Action::FULLSCREEN` action only exists in its toggle form.

## Fix

`src/core/gui/MainWindow.cpp`:

- The window key handler now first propagates the event to the focused widget
  (unchanged behaviour, so text editing, selection clearing, spline cancel,
  etc. keep priority on Escape).
- If the event was not consumed, it is a plain Escape press, the application
  is in fullscreen mode and not in presentation mode, the handler leaves
  fullscreen the same way the fullscreen toggle does: it loads the default
  view mode and synchronises the `FULLSCREEN` action state so toolbar/menu
  toggles stay consistent.

Presentations mode is deliberately left alone, and Escape keeps its existing
meaning while a text editor or a selection is active.

Files touched: `src/core/gui/MainWindow.cpp` only (`+22/-5` lines).

## Verification

Patch applies cleanly to a pristine v1.3.8 checkout:

```
git archive 938bdb8 | tar -x -C <clean-dir>
git apply --check patches/xournalpp-esc-exits-fullscreen.patch
```

Manual check after installing the built package:

1. Start Xournal++, open a document.
2. Press F11 (or View -> Toggle fullscreen). The window enters fullscreen.
3. Press Escape. The window leaves fullscreen and the View menu entry/toolbar
   button shows fullscreen as disabled.
4. Enter fullscreen again, start editing a text box and press Escape once: only
   the text editor is left, the window stays fullscreen. Press Escape again to
   leave fullscreen.
5. Enter presentation mode (F5): Escape does not leave presentation mode
   (unchanged behaviour).

The fix was compiled as part of the Debian package build; the app itself was
not run by the automation (manual verification is done by the user after
installation).

## Package

Built with the upstream `debian/` packaging (debhelper) as version `1.3.8-4`
for Ubuntu 22.04 (jammy), amd64. This release also contains the insert-page
popover fix and the "with fixes" version label in the About dialog:

- `packages/xournalpp_1.3.8-4_amd64.deb`
- `packages/xournalpp-1.3.8-with-fixes-x86_64.AppImage`

The build dependencies were not installed system-wide (no root access in the
build environment); they were extracted to a local sysroot and the build was
run with `dpkg-buildpackage -b -us -uc -d` plus `PKG_CONFIG_*`, `CMAKE_*` and
`LIBRARY_PATH` pointing at that sysroot. The resulting binary has no RPATH and
`ldd` resolves all libraries against the system packages listed in the
package's `Depends`.

Install with:

```
sudo apt install ./packages/xournalpp_1.3.8-4_amd64.deb
```

### Checks performed

- `git apply --check` against a pristine v1.3.8 tree: OK.
- Full package build (`dpkg-buildpackage`) succeeded.
- `ldd` on the built `xournalpp` binary: no missing libraries.
- The generated debug info contains `xournalpp::propagateKeyEvent`-style symbol
  `wrap_impl<&(propagateKeyEvent(...))>` and line records for the new code,
  confirming the patched `MainWindow.cpp` is in the artifact.
- Unit tests were not run: the test suite needs GoogleTest, which is not
  available in this offline build sysroot and is disabled by default
  (`GTEST enabled: OFF`).
