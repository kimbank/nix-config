# AWS profiles

| CLI path | Storage |
| --- | --- |
| `~/.aws/config` | Symlink to this directory's local `config` |
| `~/.aws/credentials` | Symlink to this directory's local `credentials` |
| `~/.aws/login/`, `~/.aws/cli/` | Local directories in the home directory |

Edit the source files here. Keep this directory at 0700 and both files at
0600. Restore them from a trusted backup before activating a fresh checkout.
[Home Manager](../../files.nix) manages each link separately. Check for
conflicting files and links before switching. See [local credential handling](../secrets/README.md).

Project rules can select a profile with `AWS_PROFILE`. When removing a
profile, also remove its selector from the [local rules](../direnv/README.md).
Static credentials come from the shared credentials file.
List configured profiles with `aws configure list-profiles`.
Verify access with `aws sts get-caller-identity --profile <profile>`.
