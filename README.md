# Xournal++ 1.3.8 with local fixes

This repository contains Xournal++ 1.3.8 (upstream tag `v1.3.8`, commit
`938bdb8`) together with a small set of local fixes. The pristine upstream
source is kept in [`sources/xournalpp-1.3.8`](sources/xournalpp-1.3.8); the fixes are kept
as separate patches in [`patches`](patches).

## Fixes

| Patch | Note | What it does |
| --- | --- | --- |
| `xournalpp-about-with-fixes.patch` | [`notes/xournalpp-about-with-fixes.md`](notes/xournalpp-about-with-fixes.md) | Shows `1.3.8 (with fixes)` in Help -> About. |
| `xournalpp-esc-exits-fullscreen.patch` | [`notes/xournalpp-esc-exits-fullscreen.md`](notes/xournalpp-esc-exits-fullscreen.md) | Escape leaves fullscreen mode when the focused widget does not use the key. |
| `xournalpp-insert-page-popover-fit.patch` | [`notes/xournalpp-insert-page-popover-fit.md`](notes/xournalpp-insert-page-popover-fit.md) | Keeps the insert-page popover inside the screen on small displays. |

Each note records the upstream base version, the root cause, the change and
manual verification steps.

## Packages

The current build is based on `v1.3.8` and carries Debian version `1.3.8-4`
or AppImage version `1.3.8-with-fixes`:

- `xournalpp_1.3.8-4_amd64.deb`
- `xournalpp-1.3.8-with-fixes-x86_64.AppImage`

They are attached to the GitHub release of this repository.

### Install the Debian package

```
sudo apt install ./xournalpp_1.3.8-4_amd64.deb
```

### Run the AppImage

```
chmod +x xournalpp-1.3.8-with-fixes-x86_64.AppImage
./xournalpp-1.3.8-with-fixes-x86_64.AppImage
```

## Building from source

The patches are applied on top of a fresh copy of the pristine source; the
source tree in `sources/` is never modified.

```
sudo apt install build-essential cmake debhelper help2man git \
    libgtk-3-dev libpoppler-glib-dev libxml2-dev portaudio19-dev \
    libsndfile1-dev liblua5.3-dev libzip-dev librsvg2-dev \
    libgtksourceview-4-dev libqpdf-dev
bash build.sh
```

`build.sh` creates `build/src` from `sources/xournalpp-1.3.8`, applies every patch
in lexical order, builds the Debian package into `packages/`, and then packages
the same files as an AppImage.

The build was performed on Ubuntu 22.04 (jammy), amd64.

## Upstream

Xournal++ is distributed under the GNU GPL v2 or later. See
[`sources/xournalpp-1.3.8/LICENSE`](sources/xournalpp-1.3.8/LICENSE) and
[`sources/xournalpp-1.3.8/AUTHORS`](sources/xournalpp-1.3.8/AUTHORS).

- Project: https://github.com/xournalpp/xournalpp
- Website: https://xournalpp.github.io
