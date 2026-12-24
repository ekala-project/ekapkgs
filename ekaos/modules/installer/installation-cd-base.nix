# Base configuration for EkaOS live/installation media
#
# Extends installation-cd-minimal.nix (ISO, initrd, root login, SSH,
# partitioning tools) with:
# - NetworkManager
# - Live user with passwordless sudo and polkit
# - Hardware inspection and convenience tools
#
# This module is imported directly by ISO configurations —
# it is NOT registered in module-list.nix.
{
  lib,
  pkgs,
  ...
}:

with lib;

{
  imports = [ ./installation-cd-minimal.nix ];

  # Networking
  networking.networkmanager.enable = mkDefault true;

  # Live user
  users.users.nixos = {
    isNormalUser = true;
    initialPassword = "";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
    description = "Live User";
  };

  # Passwordless sudo for the live environment
  security.sudo.enable = mkDefault true;
  security.sudo.wheelNeedsPassword = false;

  # Polkit — allow wheel group to do anything (needed for installers)
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';

  # Additional packages (partitioning tools come from the minimal profile)
  environment.systemPackages = with pkgs; [
    # Hardware inspection
    pciutils

    # Utilities
    jq
    unzip
    zip
    rsync
    socat
  ];

  # Git for convenience
  programs.git.enable = mkDefault true;
}
