{
  config,
  repoRoot ? null,
  ...
}:

let
  configPath =
    name:
    if repoRoot == null then
      ./config + "/${name}"
    else
      config.lib.file.mkOutOfStoreSymlink "${repoRoot}/modules/shared/config/${name}";
in
{
  ".aws/config".source = configPath "aws/config";
  ".aws/credentials".source = configPath "aws/credentials";
  ".config/1Password".source = configPath "1Password";
  ".config/btop".source = configPath "btop";
  ".config/cmux".source = configPath "cmux";
  ".config/dev-infra".source = configPath "dev-infra";
  ".config/git".source = configPath "git";
  ".config/ghostty".source = configPath "ghostty";
  ".config/nvim".source = configPath "nvim";
  ".config/secrets".source = configPath "secrets";
  ".config/ssh".source = configPath "ssh";
  ".config/wezterm".source = configPath "wezterm";
  ".config/worktrunk".source = configPath "worktrunk";
  ".oci/config".source = configPath "oci/config";
  # Prefer ` over won-sign in Korean input for Cocoa text-system apps.
  "Library/KeyBindings/DefaultKeyBinding.dict".text = ''
    {
      "₩" = ("insertText:", "`");
      "~₩" = ("insertText:", "₩");
    }
  '';
  "Library/Application Support/Code/User".source = configPath "vscode";
}
