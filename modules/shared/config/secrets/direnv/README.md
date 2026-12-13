# Local environment files

Store per-account and per-project dotenv files here. Keep the directory at
mode 0700 and each file at 0600. Only this guide belongs in Git.
Project rules can use `dotenv` with the absolute path to a file in this checkout.
Keep variable values out of the rules, Nix expressions, shell history and logs.
