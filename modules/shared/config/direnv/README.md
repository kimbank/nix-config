# Project environments

Only this guide and the ignore policy belong in Git. Rules and their filenames
are local to each machine. After cloning, create the `github/` directory here
and add a rule for each local checkout group that needs one.

Load the rule from the group's local `.envrc`. Replace the example path with
the actual path on the machine.

```bash
source_env "$HOME/path/to/nix-config/modules/shared/config/direnv/github/example.envrc"
```

Review both files before running `direnv allow .` in the group directory.
[direnv sources the rule](https://direnv.net/man/direnv-stdlib.1.html)
without a second approval. Only use a trusted checkout.

Paths in a rule resolve from its own directory. A rule can select an AWS
profile or load a [local dotenv file](../secrets/direnv/README.md). Keep
credentials in the dotenv file. Git selects its SSH identity separately
through conditional includes.

To verify a token is present in a checkout without displaying its value, run

```bash
direnv exec . sh -c 'test -n "$GH_TOKEN"'
```
