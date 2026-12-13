# OCI profiles

| CLI path or setting | Storage |
| --- | --- |
| `~/.oci/config` | Symlink to this directory's local `config` |
| `key_file` | Absolute path to the corresponding private PEM file here |
| `~/.oci/sessions/` | Local directory in the home directory |

Keep this directory at 0700 and its local config and PEM files at 0600.
Restore the profile file and key pairs from a trusted backup on a new
machine. Update each `key_file` path if the checkout location changes.
[Home Manager](../../files.nix) manages the config link. Check for conflicts
before switching. If OCI warns about permissions on macOS, check the target
file's mode and the link's own mode. To set the link mode manually, run
`/bin/chmod -h 0600 "$HOME/.oci/config"` after confirming it is a symlink.
See [local credential handling](../secrets/README.md).

Use `oci os ns get --profile <profile>` to verify authentication for a
profile with access to its Object Storage namespace.
