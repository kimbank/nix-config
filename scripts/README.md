# Local Setup Scripts

For `config`, `nvim`, or `all` mirror publishing, use the [workflow helper](../.github/scripts/README.md#dot-config-mirror), not a local setup script.

`scripts/` contains repo-local helper scripts that are meant to be run by a person on their own machine. These scripts handle local setup, bootstrap, and one-off maintenance tasks that should stay outside the Nix module layer.

This directory is organized by task, not by file type. Prefer a task-specific subdirectory when a script needs companion files such as `.env.example`, fixtures, or helper notes.

Current conventions:

- Put each task under its own subdirectory when it has setup inputs or is likely to grow.
- Keep tracked templates such as `.env.example` next to the script they belong to.
- Keep real local secrets out of git. For task directories, prefer `.env` as the local copy name.
- Add a task-local `README.md` only when the subdirectory grows enough that the top-level index is no longer sufficient.

## adb-shutter-sound-off

`adb-shutter-sound-off/` contains a small local helper to disable Samsung's forced camera shutter sound setting over ADB.

Files:

- `adb-shutter-sound-off/adb-shutter-sound-off.sh`: waits for an authorized device, writes the setting, then stops the local ADB server on exit

```sh
bash ./scripts/adb-shutter-sound-off/adb-shutter-sound-off.sh
```

If the phone shows an `Allow USB debugging` prompt, approve it and the script will continue automatically.
