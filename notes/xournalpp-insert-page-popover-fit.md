# xournalpp: keep the insert-page popover within the screen

## Base version

- Upstream release: Xournal++ 1.3.8 (tag `v1.3.8`, commit `938bdb8`, "Release 1.3.8")
- Source: https://github.com/xournalpp/xournalpp
- Distribution used for building: Ubuntu 22.04 (jammy), amd64

## Problem

Clicking the small triangle next to the "Insert page" toolbar button opens the
page-type selection popover. Its height is the natural height of its content:
page-type previews, special page types, paper format controls and two action
buttons. On smaller screens (or when `pagetemplates.ini` defines additional page
types) the popover grows taller than the screen and its lower part cannot be
reached.

## Root cause

`PageTypeSelectionPopover::createPopover()` assembles the content in a plain
vertical `GtkBox` and sets it directly as the popover child. `GtkPopover` does
not add scrolling by itself in GTK 3, so the popover is allocated at the full
natural height of that box. There is no upper bound and every extra page type
makes the popover taller.

## Fix

`src/core/gui/menus/popoverMenus/PageTypeSelectionPopover.cpp`:

- The content box is wrapped in a `GtkScrolledWindow` (vertical scrollbar
  automatic, horizontal disabled).
- `max-content-height` is set every time the popover is shown, based on the
  work area of the monitor the popover's toolbar button is on:
  `max(300, workarea_height - 160)`. Leaving 160px free accounts for the
  toolbar and the popover's own padding/tail, so the whole popover fits on
  screen while still showing most of the page-type previews.
- The limit is recomputed on every show, so moving the window to a monitor
  with a different height is handled.
- No change is made to the content itself; when the content is smaller than
  the limit (typical desktop monitors) no scrollbar appears.

Only `PageTypeSelectionPopover.cpp` is touched (`+41/-3` lines).

## Verification

Patch applies cleanly to a pristine v1.3.8 checkout:

```
git archive 938bdb8 | tar -x -C <clean-dir>
git apply --check patches/xournalpp-insert-page-popover-fit.patch
```

Manual check after installing the built package:

1. Start Xournal++ and open a document.
2. Click the triangle next to the "Insert page" toolbar button.
3. On a 768px-high screen the popover stays inside the screen, a vertical
   scrollbar appears when needed and the action buttons at the bottom remain
   reachable by scrolling.
4. On a large screen no scrollbar appears and the popover looks as before.
5. Select a page type, change paper format/orientation and use "Apply to
   current page" / "Apply to all pages" to confirm the popover still works.

The code was compiled as part of the Debian package build. The app itself is
not run by the automation; manual verification is done by the user after
installation.

## Package

Built together with the fullscreen/Escape and About-dialog fixes as `1.3.8-4`
(Debian) and `1.3.8-with-fixes` (AppImage):

- `packages/xournalpp_1.3.8-4_amd64.deb`
- `packages/xournalpp-1.3.8-with-fixes-x86_64.AppImage`

Install with:

```
sudo apt install ./packages/xournalpp_1.3.8-4_amd64.deb
```
