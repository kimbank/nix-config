# Local credentials

The working directory is `modules/shared/config/secrets` in the local
nix-config checkout. The existing Home Manager link at `~/.config/secrets`
still serves clients using the older paths.

| Directory | Local contents |
| --- | --- |
| [ssh](ssh/README.md) | SSH key pairs grouped by service or host |
| [direnv](direnv/README.md) | Environment files selected by project rules |

## Handling local files

Keep credential directories at 0700 and files at 0600. Unencrypted keys can
be used by any process with read access. Keep the originals in 1Password.
Only the ignore rules and guides are tracked. Never force-add local files.
Check `git ls-files -- modules/shared/config/secrets` from the repository root
before publishing. The config mirror includes tracked files.

Use the Git-backed flake from the checkout. Read credentials at runtime from
the checkout path. Do not use a `path:` flake, copy the checkout into the
Nix store, or interpolate the values into derivations. Ignoring files in Git
does not protect against these operations.

A fresh clone will lack these files. Before removing a checkout or cleaning
ignored files, verify the recovery copies. Git clean with `-x` or `-X`
can delete ignored credentials.
