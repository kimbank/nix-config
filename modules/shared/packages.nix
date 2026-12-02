{ pkgs }:

with pkgs;
[
  # A
  android-tools
  ast-grep
  awscli2

  # B
  bash-completion
  bat
  btop

  # C
  cargo
  cliamp
  cloudflared
  clippy
  cmake
  coreutils
  curl

  # D
  direnv
  docker

  # F
  fd
  ffmpeg
  fzf

  # G
  git
  git-lfs
  glab
  go
  google-cloud-sdk

  # I
  iftop
  iperf3
  (callPackage ./pkgs/im-select.nix { })

  # J
  jdk17_headless
  jq

  # K
  k9s
  kubectl
  kubeseal
  kubernetes-helm

  # N
  nixd
  nixfmt

  # O
  oci-cli
  opus

  # P
  (callPackage ./pkgs/pnpm-for-host.nix { })
  poppler-utils
  postgresql_18
  pkg-config

  # R
  ratune
  rclone
  (callPackage ./pkgs/resume-texlive.nix { })
  ripgrep
  rustc
  rustfmt

  # S
  sherpa-onnx
  ssh-tresor

  # T
  terraform
  terragrunt
  tmux
  tree

  # U
  unzip
  uv

  # W
  wget
  whisper-cpp
  witr
  worktrunk

  # Y
  (callPackage ./pkgs/ytsurf.nix { })

  # Z
  zip
]
