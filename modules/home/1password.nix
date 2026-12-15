{
  config,
  lib,
  pkgs,
  ...
}:
{
  # The CLI is installed system-wide by modules/nixos/1password.nix
  # (programs._1password), which provides the setgid wrapper the desktop
  # app integration needs. It is intentionally not installed on macOS.
  home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";

  programs.ssh = {
    enable = true;
    settings."*".IdentityAgent = "~/.1password/agent.sock";
  };

  programs.firefox.profiles.default.extensions.packages = lib.mkIf config.programs.firefox.enable [
    pkgs.nur.repos.rycee.firefox-addons.onepassword-password-manager
  ];
}
