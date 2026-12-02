# Local Setup Scripts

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

## ssh-tresor-from-1password

`ssh-tresor-from-1password/` contains an interactive helper that reads a secret
from the 1Password CLI and encrypts it for a selected SSH-agent key. It always
uses ssh-tresor's armored text format and writes a new destination with mode
`0600`.

```sh
./scripts/ssh-tresor-from-1password/main.sh
```

The helper prompts for an `op://` reference and accepts the surrounding single
or double quotes included by some copy flows. It then lists the keys currently
exposed by the SSH agent and prompts for a `SHA256:...` fingerprint.

For output, enter only a file name to write it under
`~/.config/secrets/tresor`; a missing `.tresor` suffix is added automatically.
Press Enter at the file-name prompt to provide an absolute path instead. The
helper encrypts to a temporary file in the destination directory and only
replaces the final path after the pipeline succeeds.

The prompts can also be supplied as options:

```sh
./scripts/ssh-tresor-from-1password/main.sh \
  --op-reference 'op://vault/item/field' \
  --fingerprint 'SHA256:REPLACE_ME' \
  --name 'github-token'
```

Use `--output '/absolute/path/to/secret.tresor'` instead of `--name` when the
destination should live outside `~/.config/secrets/tresor`. The two options are
mutually exclusive.

Use `--force` only when an existing destination should be replaced without an
interactive confirmation. The secret itself is streamed from `op read` to
`ssh-tresor`; it is not accepted as an argument or stored in a shell variable.
