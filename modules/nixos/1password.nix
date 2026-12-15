{ ... }:
{
  # 1Password CLI (`op`), installed with the setgid wrapper for app integration.
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "cbrst" ];
  };
}
