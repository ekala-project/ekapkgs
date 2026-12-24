# Minimal configuration for EkaOS installation media
#
# The smallest bootable live system that can install EkaOS:
# - ISO image generation enabled
# - Initrd with storage, USB and VirtIO drivers for live boot
# - Root login on the console and over SSH (empty password)
# - DHCP networking and partitioning/filesystem tools
#
# It only uses core modules (no NetworkManager, polkit, sudo or broad
# firmware), so it doubles as a cheap end-to-end evaluation check of the
# EkaOS module set (see ci/ekaos-eval.sh).
#
# installation-cd-base.nix builds on this for the full installer.
#
# This module is imported directly by ISO configurations —
# it is NOT registered in module-list.nix.
{
  lib,
  pkgs,
  ...
}:

{
  # iso-image.nix is registered in module-list.nix and loaded for all
  # system evaluations (disabled by default).  We only need to flip the
  # enable flag here.
  isoImage.enable = true;

  # Boot configuration
  boot.initrd.compressor = "zstd";

  # Broad hardware support for installation media
  boot.initrd.includeDefaultModules = true;
  boot.initrd.availableKernelModules = [
    # Additional storage controllers
    "sata_nv"
    "sata_via"
    "sata_sis"
    "pata_via"
    "ahci"
    "nvme"
    # USB
    "xhci_pci"
    "ehci_pci"
    "uhci_hcd"
    "usb_storage"
    "usbhid"
    "sd_mod"
    "sr_mod"
    # VirtIO
    "virtio_blk"
    "virtio_pci"
    "virtio_scsi"
    "virtio_net"
  ];

  # Filesystem support
  boot.initrd.supportedFilesystems = [
    "ext4"
    "btrfs"
    "xfs"
    "vfat"
  ];

  # Kernel parameters for live boot
  boot.kernelParams = [
    "boot.shell_on_fail"
  ];

  # Networking: plain DHCP on every interface
  networking.useDHCP = lib.mkDefault true;

  # Allow root login without password
  users.users.root.initialPassword = lib.mkDefault "";

  # Essential packages
  environment.systemPackages = with pkgs; [
    # Partitioning and filesystem tools
    parted
    gptfdisk
    e2fsprogs
    dosfstools
    cryptsetup

    # Editors
    nano
  ];

  # Enable SSH for headless installs
  services.openssh.enable = lib.mkDefault true;

  # Tell the Nix evaluator to garbage collect aggressively in low-memory
  # environments that don't have swap.
  environment.variables.GC_INITIAL_HEAP_SIZE = "1M";

  # Allow overcommit — installation processes fork heavily.
  boot.kernel.sysctl."vm.overcommit_memory" = lib.mkDefault "1";
}
