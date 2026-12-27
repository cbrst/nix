{
  inputs,
  lib,
  pkgs,
  defaultSettings,
  settings,
  configLib,
  ...
}:
{
  _module.args.settings = lib.recursiveUpdate defaultSettings {
    gaming.vrrOutput = "PNP(AOC) AG276QZD2 1322131231233";
  };

  nix.settings = {
    extra-substituters = [ "https://cache.forall.systems" ];
    extra-trusted-public-keys = [
      "cache.forall.systems:5PmD7QO4MSF8YgyRZtkSGXRDo96H3bybIf2SsQh8ScI="
    ];
  };

  # A profile is a named group of reusable NixOS modules.
  imports = [
    ./hardware-configuration.nix
    ./peripheral-battery.nix
    ../../../modules/nixos/secure-boot.nix
    ../../../modules/nixos/gaming.nix
    ../../../modules/nixos/media-center.nix
    ../../../modules/nixos/vm-host.nix
    ../../../profiles/nixos/desktop.nix
    ../../../profiles/nixos/development.nix
  ];

  # This value is specific to this computer.
  networking.hostName = "asgard";

  # Bridge the wired NIC for libvirt guests (Home Assistant OS). Keep eno1's
  # MAC on br0 so the router still hands out the same address.
  vmHost.bridge = {
    interface = "eno1";
    macAddress = "e0:d5:5e:0c:07:4d";
  };

  # Steam Deck-style Jellyfin session, picked in the greeter. The server
  # address lives in ~/.config/media-center/url, not in this repository.
  programs.media-center.enable = true;

  # set tailscale operator
  services.tailscale.extraSetFlags = [ "--operator=cbrst" ];

  # Set timezone
  time.timeZone = "Europe/Berlin";

  # The onboard BCM43602 Wi-Fi is unused (wired eno1). brcmfmac fails to
  # enter D3 (-EIO), which aborts suspend, and repeated aborted S3 cycles
  # leave the Navi 31 GPU's SMU unable to resume.
  boot.blacklistedKernelModules = [ "brcmfmac" ];

  # Let the logged-in user open the VIA keyboard's hidraw node, which
  # WebHID (usevia.app) needs to configure it from the browser. This must
  # sort before 73-seat-late.rules, which turns the uaccess tag into an ACL;
  # services.udev.extraRules lands in 99-local.rules, which is too late.
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "via-keyboard-udev-rules";
      destination = "/etc/udev/rules.d/60-via-keyboard.rules";
      text = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="320f", TAG+="uaccess"
      '';
    })
  ];

  # At 1440p the kernel defaults to its 16x32 console font. Use the built-in
  # 8x16 VGA font instead, which matches Limine's font at 1x1 scale.
  boot.kernelParams = [ "fbcon=font:VGA8x16" ];

  # This defines the bootloader used by the system.
  # Since Secure Boot is required, import profiles/nixos/secure-boot.nix
  # for the required toolchain
  boot.loader.limine = {
    enable = true;
    # Change this to true after enrolling the keys from Secure Boot Setup mode
    secureBoot.enable = true;
    maxGenerations = 10;
    extraEntries = ''
      /Windows
        protocol: efi_boot_entry
        entry: Windows Boot Manager
    '';
    resolution = "2560x1440x32";
    style = {
      backdrop = "171616";
      wallpapers = [ ];
      interface = {
        branding = "";
        resolution = "2560x1440";
        helpColor = "96bddf";
        helpColorBright = "96bddf";
      };
      graphicalTerminal = {
        font.scale = "1x1";
        foreground = "e2e0df";
        background = "171616";
        brightBackground = "454240";
        palette = "454240;e99696;98cdaa;dfd286;96bddf;eaa4c9;96d8e3;b1ada9";
      };
    };
  };

  # NixOS owns the account itself. Home Manager below owns files and packages
  # inside that account's home directory.
  users.users.cbrst = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "gamemode"
      "libvirtd"
    ];
    shell = pkgs.zsh;
  };

  # Home Manager runs as part of this NixOS configuration. It uses the
  # system's package set and installs packages into the named user's account.
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs settings configLib; };
    users.cbrst = {
      imports = [
        ../../../users/cbrst/home.nix
        ../../../profiles/home/development.nix
        ../../../profiles/home/desktop-linux.nix
        ../../../profiles/home/gaming.nix
        ../../../profiles/home/cad.nix
        ../../../modules/home/squeezelite.nix
      ];
      programs.nixie.flake = "/etc/nix-config";

      # Music Assistant runs on the "homeassistant" tailnet machine.
      services.squeezelite-client = {
        enable = true;
        server = "100.117.183.9";
        name = "asgard";
      };
    };
  };
}
