# Project guidelines: app fixes / patches

This repository holds patch work for third-party or upstream applications.
Edit the generated `AGENTS.md` freely; it is read at the start of every session.

## Purpose

Produce small, reviewable patches that fix a specific bug without changing
unrelated behavior. Every patch must be reproducible and documented.

## Layout
- `patches/`: one patch per fix, named `<app>-<short-slug>.patch`
- `Info.txt`: documents every patch (root cause, upstream version, verification)
- `packages/`: built `.deb` and `.AppImage` artifacts (not committed)
- `build-deb.sh`, `build-appimage.sh`: build scripts used by `build.sh`
- `sources/`: pristine upstream checkouts used to build and test patches

Never edit files under `sources/` as the deliverable. Changes there are only a
scratch space for producing a diff.

## Rules

- One patch = one concern. Do not mix refactors, formatting, or dependency
  bumps into a bug fix.
- Touch as few lines as possible. Match the existing code style even if it is
  not your preference.
- Do not modify generated, vendored, minified, or lock files unless the fix
  genuinely requires it; say so explicitly if it does.
- Record the exact base version (tag, commit, or release) the patch applies to.
- Never commit secrets, tokens, customer data, or license keys.
- If a fix requires an API change, a data migration, or a dependency upgrade,
  stop and ask before implementing it.
- Do not silently drop or rename public functions, config keys, or CLI flags.
- Do not create hidden folders or hidden files inside the working directory.
- Do not make any changes outside the working directory.
- Do not install the packages, since sudo permission is needed; the user
  installs the built packages.
- Do not test the actual app; the user tests it manually after installation.
- If any change is made to a patch, keep a versioned copy of the previous
  version until the change has been verified.

## Workflow

1. Reproduce the bug and write down the steps.
2. Identify the root cause; state it before editing anything.
3. Apply the minimal fix.
4. Build and run the relevant tests or a manual verification.
5. Generate the diff with `git diff --binary` (or `diff -u`) into `patches/`.
6. Update `Info.txt` with root cause, base version, and how to verify.

## Verification (required before reporting done)

- The patch applies cleanly to a fresh copy of the recorded base version.
- The reported bug no longer reproduces.
- Existing tests still pass, or you explain why they cannot be run.
- The diff contains no unrelated hunks (check with `git diff --stat`).

## Reporting

State what changed, why, which files, how it was verified, and any remaining
risk or follow-up. Do not claim a fix works if it was not actually run.
