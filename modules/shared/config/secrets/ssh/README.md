# Local SSH key pairs

Use `github/<account>`, `gitlab/<account>` and `remote/<host>` under this
directory. Each local private key has a matching public key with the suffix
`.pub`. Keep directories at 0700 and both files at 0600. Keep both files out
of Git and the Nix store. Retain recovery copies in 1Password.

An SSH client configured with a public key still needs its signing agent.
Moving a key pair here does not change which identity a client uses. Keep
older public-key references in place until each client has switched.
Verify each pair locally by comparing the public key derived by `ssh-keygen -y`
with the adjacent public key, ignoring comments. Never log key material.
