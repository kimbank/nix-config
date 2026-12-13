# Kimbank Nix Config

macOS-first Nix configuration that follows the same high-level layout as the reference `nixos-config` repository.

## Layout

```text
.
├── flake.nix
├── apps/
│   └── aarch64-darwin/       # `nix run .#...` helper scripts
│       ├── apply
│       ├── build
│       ├── build-switch
│       ├── clean
│       ├── rollback
│       └── update-homebrew
├── hosts/
│   └── darwin/
│       └── default.nix       # Host-level nix-darwin entrypoint
├── modules/
│   ├── darwin/               # macOS-only packages, files, Dock, Homebrew
│   │   ├── casks.nix
│   │   ├── dock/
│   │   │   └── default.nix
│   │   ├── files.nix
│   │   ├── home-manager.nix
│   │   ├── pf.nix
│   │   └── packages.nix
│   └── shared/               # Shared packages, shell config, files
│       ├── config/           # App config trees tracked in this repo
│       │   ├── aws/          # Local profiles and credentials, file links from ~/.aws
│       │   ├── cmux/
│       │   ├── dev-infra/
│       │   │   ├── README.md
│       │   │   ├── compose.yml
│       │   │   ├── mysql/
│       │   │   │   └── Dockerfile
│       │   │   └── mysql-init/
│       │   │   │   └── 001-admin-superuser.sql
│       │   ├── direnv/       # Machine-local rules, shared guide and ignore policy
│       │   ├── ghostty/
│       │   ├── nvim/
│       │   ├── oci/          # ~/.oci/config links here, key_file uses direct paths
│       │   ├── secrets/
│       │   │   ├── README.md
│       │   │   ├── direnv/
│       │   │   │   └── README.md
│       │   │   └── ssh/
│       │   │       └── README.md
│       │   ├── vscode/
│       │   └── wezterm/
│       ├── pkgs/             # Small repo-local packages missing from nixpkgs
│       │   ├── im-select.nix
│       │   ├── pnpm-for-host.nix
│       │   ├── resume-texlive.nix
│       │   └── ytsurf.nix
│       ├── default.nix
│       ├── files.nix
│       ├── home-manager.nix
│       └── packages.nix
├── overlays/
│   └── README.md
└── scripts/                # Interactive setup and maintenance helpers
    ├── README.md
    └── adb-shutter-sound-off/
        └── adb-shutter-sound-off.sh
```

## For macOS

This repository currently targets Apple Silicon macOS with the Nix system string `aarch64-darwin`.

### 1. Install dependencies

```sh
xcode-select --install
```

### 2. Install Nix

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

Open a new terminal after installation so `nix` is available in your `PATH`.

### 3. Enable flakes and nix-command

Add this to `/etc/nix/nix.conf`:

```conf
experimental-features = nix-command flakes
```

Or use:

```sh
nix --extra-experimental-features 'nix-command flakes' <command>
# ex
# nix --extra-experimental-features 'nix-command flakes' run .#build-switch
```

troubleshoot: nix notfound

```sh
source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
nix --extra-experimental-features 'nix-command flakes' run .#build-switch
```

### 4. Clone this repository

The clone path is not special. Any location is fine as long as you run commands from the repository root.

Example:

```sh
cd ~
git clone https://github.com/kimbank/nix-config.git
# or ssh
# git clone git@github.com:kimbank/nix-config.git
cd nix-config
```

### 5. Set your git identity first

`nix run .#apply` reads your current `git user.name` and `git user.email` and writes them into this repository.

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

### 6. Run apply with the correct macOS login user

`apply` uses the current macOS login account from `whoami`.

- Log in as the actual macOS account you want to manage with Nix.
- Then run `apply` from the repository root.
- If your macOS account is `kimbank`, run it while logged in as `kimbank`.

```sh
nix run .#apply
```

What `apply` updates:

- macOS login username
- git user name
- git user email

### 7. Review packages

Search packages at [NixOS Search](https://search.nixos.org/packages).

Review these files:

- `modules/shared/packages.nix`
- `modules/darwin/packages.nix`
- `modules/darwin/casks.nix`

Current split:

- Shared CLI packages: `modules/shared/packages.nix`
- Home Manager-integrated programs such as GitHub CLI and mpv: `modules/shared/home-manager.nix`
- Small repo-local shared packages: `modules/shared/pkgs/`
- macOS-specific Nix packages: `modules/darwin/packages.nix`
- Upstream-flake CLI packages such as `ratune`: pin the input and wire its overlay through `upstreamOverlaysModule` in `flake.nix`, then list the package in `modules/shared/packages.nix`
- Homebrew formulae: `modules/darwin/home-manager.nix`
- Homebrew casks: `modules/darwin/casks.nix`
- Antigravity CLI (`agy`) is managed by the `antigravity-cli` Homebrew cask. Refresh its pin with `nix run .#update-homebrew` and apply it with `nix run .#build-switch`.
- Ghostty: `ghostty` Homebrew cask in `modules/darwin/casks.nix`
- Rectangle: `rectangle` Homebrew cask in `modules/darwin/casks.nix`; grant Accessibility permission on first launch for window shortcuts and drag-to-edge snapping. Keep its shortcuts distinct from Raycast's window commands.
- Claude Code CLI: `claude-code@latest` in `modules/darwin/casks.nix`
- macOS PF rules for Screen Sharing/VNC: `modules/darwin/pf.nix`
- JetBrains IDEs: install `jetbrains-toolbox` as a cask, then let Toolbox manage IDE installs and updates

### 8. Review shell configuration

This config manages your shell through Home Manager. Review:

- `modules/shared/home-manager.nix`
- `modules/darwin/home-manager.nix`
- `modules/shared/config/btop/btop.conf` for btop’s terminal palette and panel defaults. Edit this file to persist changes. In-session adjustments are discarded on exit.
- Ghostty, cmux, and WezTerm share the light and dark palettes in `modules/shared/config/ghostty/themes/kimbank-ashes-*`. WezTerm reads the palette matching the current macOS appearance.
- In WezTerm, press `Ctrl+A` followed within one second by `h`, `j`, `k`, or `l` to focus the pane to the left, below, above, or right. Press `Ctrl+A` then `r` to resize with those same keys one cell at a time. Press `Esc` or `Enter` to exit resize mode. Press `Ctrl+A` twice to send a single `Ctrl+A` to the shell.
- After `Ctrl+A`, press `\` to split to the right, `Shift+\` to split to the left, `-` to split below, or `Shift+-` to split above. The leader and pane shortcuts match physical key positions across keyboard layouts.
- Press `Ctrl+A` then `x` to close the focused pane after confirmation. Closing the pane can interrupt commands running in it.
- Press `Ctrl+A` then `z` to expand the focused pane to fill the tab or restore the split layout. Press `Ctrl+A` then `o` to rotate panes clockwise through the existing split positions.
- Ghostty, cmux, and WezTerm use Sarasa Term J at 14 pt for Latin, Korean, and Japanese terminal text, with Japanese regional forms for shared Han characters. WezTerm uses Symbols Nerd Font Mono from nix-darwin's `fonts.packages` as an icon fallback. nix-darwin also installs Monoplex CJK as an alternative through `fonts.packages`. Keep `modules/shared/config/ghostty/config` and `modules/shared/config/wezterm/wezterm.lua` in sync when changing the font or size.
- `modules/shared/config/cmux` for cmux-owned app settings, including stable workspace ordering when notifications arrive

Like the reference `nixos-config`, this setup assumes your Nix-managed shell config replaces the previous one. Bring over anything important before switching.

JetBrains Toolbox users can keep IDE launchers such as `webstorm` and `datagrip` on `PATH` by enabling Toolbox shell scripts. This repo includes the default Toolbox scripts directory in shell startup so aliases such as `we` and `dg` work in new shells once Toolbox has created those launchers.

JavaScript and TypeScript runtime switching is managed through Home Manager's `programs.mise` integration rather than fixed `nodejs_*`, `bun`, or `deno` packages in Nix. Home Manager writes the global defaults to `~/.config/mise/config.toml`, so they apply across new shells for this user. This repo keeps global fallbacks on moving channels such as Node `lts` and Bun/Deno `latest`, while project-local `.mise.toml` and `.tool-versions` files can pin exact versions when needed. `.nvmrc` or `.node-version` remain enabled for Node projects. After entering a project with one of those files, run `mise install` once if that version is not already present.

Go uses the nixpkgs toolchain as the machine-wide default. A project can override it with `go = "<version>"` in its local `mise.toml`; the existing mise zsh integration puts that project toolchain ahead of the Nix default while the project is active. Leave `GOPATH` unset to use Go's `$HOME/go` default. `$HOME/go/bin` is included in the Home Manager-managed PATH so commands installed with `go install package@version` are available in new shells.

`pnpm` global binaries use the Home Manager-managed `PNPM_HOME=~/Library/pnpm`, with command shims under `~/Library/pnpm/bin`. Manage global packages with `pnpm add --global` and `pnpm remove --global`. Run `pnpm update --global --latest --ignore-scripts` to update installed global packages with pnpm's normal release-age policy and lifecycle scripts disabled. Home Manager configures the shell environment, so skip `pnpm setup`. On Apple Silicon Darwin, the Nix pnpm package temporarily uses Node 22 internally to avoid the known nixpkgs Node 24 file-descriptor crash; the workaround is marked with a removal TODO in `modules/shared/pkgs/pnpm-for-host.nix`.

Android Studio itself is managed as a Homebrew cask, while Home Manager exports `ANDROID_HOME`, `ANDROID_SDK_ROOT`, and the Android SDK command-line paths for new shells. After installing the app, use Android Studio's SDK Manager to install the SDK contents under `~/Library/Android/sdk`, including the Android SDK Platform, Build-Tools, Platform-Tools, Command-line Tools, and side-by-side NDK needed for local Android or EAS builds.

For iOS work, real-device development or debugging normally only needs Xcode plus the project-local scripts such as `pnpm dev:ios` or `pnpm preflight`. This config also installs `fastlane` from nixpkgs for the narrower case where you really do want local EAS iOS builds on the machine, so prefer that declarative package over a one-off `brew install fastlane`.

Tracked app config under `modules/shared/config/` is linked back into the live app paths as writable symlinks when you use the helper commands from the repo root. That lets apps edit their own dotfiles while Git still sees the changes in this checkout. Directories that need selective tracking can keep a local `.gitignore`, while config trees you want backed up wholesale can just be tracked normally.

[`modules/shared/config/bettermouse/`](modules/shared/config/bettermouse/README.md) is a backup-only exception: it stores a BetterMouse settings export with manual restore instructions. Home Manager does not link or automatically import this backup.

[Project environment rules](modules/shared/config/direnv/README.md) are local to each machine. Each directory's `.envrc` loads its rule directly with `source_env`. Create these rules locally after cloning. Only the guide and ignore policy are shared through Git and the config mirror.

[AWS](modules/shared/config/aws/README.md) and [OCI](modules/shared/config/oci/README.md) keep their local profile files in the checkout. [Home Manager](modules/shared/files.nix) links `~/.aws/config`, `~/.aws/credentials` and `~/.oci/config` individually. Login sessions and caches stay in the home directory. Only the guides and ignore rules in these two trees belong in Git.

Restore the local files and review existing destinations before switching. Use the build helpers to supply the checkout path. Missing sources can leave dangling links, and builds without the checkout path can fail because the local files are excluded from Git.

[Local credentials](modules/shared/config/secrets/README.md) include SSH key pairs and dotenv files. The current Home Manager link exposes this directory at `~/.config/secrets`. The local files are excluded from Git and the config mirror. Keep private material out of the Nix store and retain recovery copies outside the checkout.

Multi-account Git configuration lives under [`modules/shared/config/git/`](modules/shared/config/git/README.md), which is linked to `~/.config/git`. Its shared `config`, documentation, and ignore policy are tracked, while account include files stay local so identities, checkout paths, and SSH key metadata do not enter Git or the `.config` mirror. Local account files select private keys directly and disable agent signing for Git SSH commands. The shared config enables `user.useConfigOnly` so a missing local account rule fails clearly instead of producing commits with a guessed identity. Git and Git LFS remain declarative packages, but Home Manager's `programs.git` module is intentionally disabled so it cannot inject a fallback identity that masks a missing account rule.

OpenSSH client configuration uses the tracked [`modules/shared/config/ssh/`](modules/shared/config/ssh/README.md) tree, linked to `~/.config/ssh`. Home Manager deliberately leaves `~/.ssh/config` unmanaged; opt in by adding `Include ~/.config/ssh/index.conf` there. Shared Colima and 1Password Agent defaults are tracked in `index.conf`, while host-specific names, addresses, users, and checkout paths stay in ignored local fragments. The entire `~/.ssh` directory, including `known_hosts`, remains outside the repo-backed link.

The optional 1Password SSH Agent configuration lives under [`modules/shared/config/1Password/`](modules/shared/config/1Password/README.md), linked to the official `~/.config/1Password` path. Its tracked `ssh/agent.toml` selects the `my.1password.com` account so eligible SSH keys from every vault are available without publishing individual vault or item names. Other local 1Password state remains ignored.

### 9. Stage the repo before building

Stage only the files intended for the Git-backed flake. Review filenames and
contents before building, including new files. For example, after changing
the shared link declarations, run

```sh
git add -- modules/shared/files.nix
git diff --cached
```

### 10. Verify the build

```sh
nix run .#build
```

This helper exports the current repo root and runs Nix with `--impure` so mutable links under `modules/shared/config/` resolve back to this checkout instead of the Nix store.

### 11. Apply the configuration

```sh
nix run .#build-switch
```

`build-switch` usually reaches a macOS `sudo` password prompt. If you changed shell configuration, refresh the session with:

```sh
exec zsh -l
```

## Updating After First Install

General workflow:

1. Edit the Nix files.
2. To update Nix packages, Home Manager, nix-darwin, and Ratune together, run `nix flake update nixpkgs home-manager darwin ratune`.
3. To update Ratune alone, run `nix flake update ratune`.
4. If you need newer Nix-managed Homebrew metadata, run `nix run .#update-homebrew` to refresh both `nix-homebrew` and the pinned official tap inputs in `flake.lock`.
5. Stage reviewed paths with `git add -- <paths>` and check `git diff --cached`.
6. Run `nix run .#build` to verify.
7. Run `nix run .#build-switch` to apply.

This repo manages both Homebrew itself and its taps through Nix. Add required taps as `flake = false` inputs in `flake.nix`, wire them through `nix-homebrew.taps` using Homebrew's on-disk tap directory names such as `owner/homebrew-name`, and use `nix run .#update-homebrew` instead of `brew update` when you want newer Homebrew package metadata.

The `nix-homebrew` input follows its upstream default branch. When updating Homebrew inputs, keep the runtime and tap pins compatible; a Nix build alone does not parse formula or cask definitions because `brew bundle` runs during activation.

CodexBar is installed from the pinned official `homebrew/cask` input. Its Sparkle auto-updater is disabled declaratively so app updates stay on the Nix/Homebrew path; interactive provider and credential preferences remain user-managed in CodexBar.

That also applies to `claude-code@latest`: this repo tracks the latest Homebrew cask channel declaratively, but new Claude Code releases still arrive through the pinned Homebrew metadata in `flake.lock`.

If `which claude` still points at an older native or npm install after switching, remove that copy so the Homebrew cask binary takes precedence on `PATH`.

`cliamp` is installed from the pinned nixpkgs package set for terminal access to Navidrome, YouTube Music, and local audio. Its Nix wrapper supplies `ffmpeg` and `yt-dlp`; use nixpkgs updates rather than `cliamp upgrade`. Ratune is available as a Navidrome-focused alternative from its upstream Nix flake. Updates follow the upstream default branch, with the selected revision recorded in `flake.lock`.

`mpv` is installed through Home Manager's `programs.mpv` module rather than Homebrew. Its configuration enables automatic hardware decoding and points the built-in `ytdl_hook` at the pinned nixpkgs `yt-dlp`, so URL playback uses the same executable whether mpv starts from a shell or its macOS app bundle.

For project-local Node, Bun, Deno, or Go versions, use `mise` to inspect or install runtime versions:

```sh
mise ls --current
mise install
```

When you add a new repo-backed dotfiles tree, the usual pattern is:

1. Create a directory under `modules/shared/config/<app>`.
2. If the app writes cache, lock, or secret files alongside the config, add a local `.gitignore` there to keep only the files you want tracked.
3. Check the existing mappings in `modules/shared/files.nix`. Use `configPath` for the directory or map individual files when caches and sessions must stay in the home directory.
4. Stage the reviewed paths, check `git diff --cached` and run `nix run .#build`.

## Standalone Config Mirrors

`nix-config` is the source of truth for the full [`modules/shared/config`](modules/shared/config) tree.

The standalone [`kimbank/.config`](https://github.com/kimbank/.config) repository is treated as a mirror output for environments that only need the config tree outside this full Nix repo.

This repository includes:

- `.github/scripts/dot-config-mirror/publish-config-mirrors.sh` for local manual publishing or workflow use
- `.github/workflows/publish-dot-config-mirror-repo.yml` for automatic publishing on pushes to `main`

The publish flow uses `git subtree split` on `modules/shared/config` and force-pushes the resulting history to the mirror repository branch. Do not make direct commits in the mirror repo unless you intentionally want them overwritten by the next publish.

### GitHub Actions setup

Create a secret in `nix-config` named `DOT_CONFIG_MIRROR_REPO_TOKEN`.

If you store it as an environment secret instead of a repository secret, attach it to the GitHub environment named `publish dot config mirror repo`, which is the environment used by the workflow.

Recommended scope:

- Fine-grained personal access token
- Repository access limited to `kimbank/.config`
- Repository permission `Contents: Read and write`

`GITHUB_TOKEN` from the `nix-config` Actions run is not intended for pushing to other repositories, so the workflow uses this separate secret for cross-repo publishing.

### Manual publish

```sh
export PUBLISH_GITHUB_TOKEN=YOUR_TOKEN
bash ./.github/scripts/dot-config-mirror/publish-config-mirrors.sh config
```

If you prefer the same repository over SSH locally, override the destination URL:

```sh
CONFIG_MIRROR_URL=git@github.com:kimbank/.config.git \
  bash ./.github/scripts/dot-config-mirror/publish-config-mirrors.sh config
```

The first successful publish after moving away from submodules will replace the target branch history in `kimbank/.config` with the subtree-derived history from this repo.

Examples:

- Add CLI tools in `modules/shared/packages.nix`
- Add small repo-local CLI packages in `modules/shared/pkgs/`
- Add Homebrew formulae in `modules/darwin/home-manager.nix`
- Add GUI apps in `modules/darwin/casks.nix`
- Add `jetbrains-toolbox` in `modules/darwin/casks.nix`, then manage WebStorm/DataGrip installs inside Toolbox
- Adjust the local Docker stack in `modules/shared/config/dev-infra/compose.yml`
- Adjust cmux app behavior in `modules/shared/config/cmux/cmux.json`
- Adjust Ghostty or `cmux` terminal appearance in `modules/shared/config/ghostty`
- Adjust Colima auto-start and Docker/Kubernetes profile settings in `modules/darwin/home-manager.nix`
- Adjust PF-based inbound VNC allowlists in `modules/darwin/pf.nix`
- Adjust the local MySQL image bootstrap in `modules/shared/config/dev-infra/mysql/Dockerfile`
- Adjust local PostgreSQL extensions in `modules/shared/config/dev-infra/postgres/Dockerfile`
- Adjust shell settings in `modules/shared/home-manager.nix`
- Adjust macOS defaults in `hosts/darwin/default.nix`

## Cloudflare Tunnel

`cloudflared` is installed from the pinned nixpkgs package set. Apply the configuration with `nix run .#build-switch`, start a new login shell, and verify it with:

```sh
cloudflared --version
```

For a short-lived external test, a Quick Tunnel is the simplest option. It does not require a Cloudflare login, account, or domain:

```sh
# Replace 3000 with the local service port.
cloudflared tunnel --url http://localhost:3000
```

The command prints a random `https://<random>.trycloudflare.com` URL. Keep the process running while testing and press `Ctrl-C` to close the tunnel. Anyone with that URL can reach the local service, so do not expose admin consoles, credentials, or sensitive test data without application-level authentication. Quick Tunnels are for development only: the URL changes whenever the process restarts, they have a 200 concurrent-request limit, and they do not support Server-Sent Events (SSE). If `~/.cloudflared/config.yaml` already exists, temporarily move it aside because Quick Tunnels do not support that file being present.

Use a named tunnel when the public hostname must remain stable. This CLI-managed flow requires a domain whose DNS is managed by Cloudflare:

```sh
# Opens a browser, asks you to choose the Cloudflare zone, and writes
# ~/.cloudflared/cert.pem.
cloudflared tunnel login

# Creates ~/.cloudflared/<TUNNEL-UUID>.json and prints its path.
cloudflared tunnel create local-test
cloudflared tunnel list
```

Create `~/.cloudflared/config.yml`, replacing the placeholders and using the absolute credentials path printed by `tunnel create`:

```yaml
tunnel: <TUNNEL-UUID>
credentials-file: /Users/<macOS-user>/.cloudflared/<TUNNEL-UUID>.json

ingress:
  - hostname: test.example.com
    service: http://localhost:3000
  - service: http_status:404
```

Then create the Cloudflare DNS route, validate the ingress rules, and open the tunnel:

```sh
cloudflared tunnel route dns local-test test.example.com
cloudflared tunnel ingress validate
cloudflared tunnel run local-test
```

Press `Ctrl-C` to stop the foreground tunnel. `cert.pem` grants account-wide tunnel-management access, while `<TUNNEL-UUID>.json` can run that specific tunnel. Keep both files under `~/.cloudflared`, never commit them to this repository, and do not paste their contents into issues or logs. Cloudflare recommends [dashboard-managed tunnels](https://developers.cloudflare.com/tunnel/setup/) for persistent deployments; the local CLI flow above is intended for development, testing, and legacy configurations. See the official [Quick Tunnel guide](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/trycloudflare/) and [locally managed tunnel guide](https://developers.cloudflare.com/tunnel/advanced/local-management/) for current details.

## Syncthing Over Tailscale

Home Manager runs Syncthing as a macOS user service. After `nix run .#build-switch`,
open the [local management UI](http://127.0.0.1:8384) and set a username and
password under **Settings → GUI**. Device pairing uses each peer's Syncthing
Device ID. Keep the GUI address on `127.0.0.1:8384`.

On each peer, register the other device and replace its `dynamic` address with
`tcp://<peer-tailscale-ip>:22000`. Under **Settings → Connections**, disable
Global Discovery, Local Discovery, Relaying, and NAT Traversal. Set **Sync
Protocol Listen Addresses** to `tcp4://<own-tailscale-ip>:22000` to listen on
the device's Tailscale IPv4 address. Then share the desired folder with the peer
and accept it on the receiving device. See the [Syncthing network settings](https://docs.syncthing.net/users/tuning.html)
and [Tailscale connection guide](https://tailscale.com/docs/how-to/connect-to-devices).

## Screen Sharing Over Tailscale

Inbound Screen Sharing/VNC filtering is managed declaratively in
`modules/darwin/pf.nix`.

After applying with `nix run .#build-switch`, inspect the loaded VNC rules with:

```sh
sudo pfctl -a org.nixos.vnc-screen-sharing -sr
```

The local Docker stack is intended to be run from the Home Manager-managed path `~/.config/dev-infra/compose.yml`. That path resolves back to this repo checkout when you build through the helper commands, so relative bind mounts can point at real working-tree files. Keep local secrets in ignored files such as `modules/shared/config/dev-infra/.env` instead of baking them into tracked Compose YAML.

## Docker On macOS

This repo installs Docker tooling with a split that matches the existing package layout:

- `modules/shared/packages.nix`: Docker CLI, `kubectl`, and Helm from nixpkgs
- `modules/darwin/home-manager.nix`: Colima login-time service plus the persistent default Docker and Kubernetes profile settings
- `modules/shared/config/dev-infra/compose.yml`: Portainer, MySQL, PostgreSQL, Redis, RustFS stack linked under `~/.config/dev-infra/`
- `modules/shared/config/dev-infra/postgres/Dockerfile`: PostgreSQL 18 image with `pg_bigm` preloaded through Compose
- `modules/shared/config/dev-infra/README.md`: detailed usage guide for the local stack

Typical first run after `nix run .#build-switch`:

```sh
kubectl get nodes
docker compose -f ~/.config/dev-infra/compose.yml up -d
```

Portainer will then be available at [https://localhost:9443](https://localhost:9443), [https://kimbank.local:9443](https://kimbank.local:9443), and [https://ehkim.local:9443](https://ehkim.local:9443). The initial certificate is self-signed, so the browser may show a warning the first time.
The local DB and object storage services publish ports `3306`, `5432`, `6379`, `9000`, and `9001` on `${DEV_INFRA_BIND_ADDRESS:-0.0.0.0}` so they work through `localhost`, `kimbank.local`, and `ehkim.local`; set `DEV_INFRA_BIND_ADDRESS=127.0.0.1` when you want a loopback-only run.
The default MySQL and PostgreSQL database name is `playground`. PostgreSQL uses `admin` as the superuser, the MySQL stack initializes both `root` and a local `admin` account with full privileges for local development, Portainer initializes the `admin` account with the password `adminadmin!!`, and RustFS exposes its S3 API on `http://127.0.0.1:9000`, `http://kimbank.local:9000`, and `http://ehkim.local:9000` plus the web console on `http://127.0.0.1:9001`, `http://kimbank.local:9001`, and `http://ehkim.local:9001` with `admin` / `adminadmin!!`. RustFS CORS defaults to `*` for local development.
Colima is configured to start automatically at user login through Home Manager's macOS `launchd` integration, and the default profile also enables its built-in k3s cluster for local Kubernetes testing. Home Manager writes a regular `~/.colima/default/colima.yaml` during activation so direct `colima start` commands can update the profile instead of failing on an immutable store symlink, but persistent changes still belong in `modules/darwin/home-manager.nix`. If Colima was already running before you switched to the new generation, restart it once with `colima stop && colima start` so the Kubernetes setting applies in the current session.
If you change the initial DB usernames, passwords, or database names later, remove the related Docker volumes before recreating the containers so the new initialization values can take effect.
For the full command reference and reset workflow, see [`modules/shared/config/dev-infra/README.md`](modules/shared/config/dev-infra/README.md).

## Notes

- The current target platform is `aarch64-darwin`, not `arm64-darwin`.
- `nix run .#apply` is for initial personalization of the template.
- `nix run .#update-homebrew` refreshes both the pinned Homebrew version and the official Homebrew tap pins stored in `flake.lock`.
- Day-to-day changes are applied with `nix run .#build-switch`.
- If you change repo structure, workflow, or user-visible behavior, update this README alongside the code so the documented layout and commands stay current.
- On a fresh Mac this should be straightforward. On an already-used Mac, existing `/etc` files, old Homebrew state, or existing shell dotfiles can still conflict during first activation.
