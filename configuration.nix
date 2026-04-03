{ config, lib, pkgs, ... }:

{
  imports = [
    (import <mobile-nixos/lib/configuration.nix> { device = "pine64-pinephone"; })
    ./hardware-configuration.nix
  ];

  # SSH config for nixbuild.net
  programs.ssh.extraConfig = ''
    Host eu.nixbuild.net
      User nandi
      PubkeyAcceptedKeyTypes ssh-ed25519
      ServerAliveInterval 60
      IPQoS throughput
      IdentityFile /home/nandi/.ssh/id_ed25519
  '';

  programs.ssh.knownHosts.nixbuild = {
    hostNames = [ "eu.nixbuild.net" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
  };

  # Remote builder: nixbuild.net (aarch64-linux for PinePhone)
  nix.distributedBuilds = true;
  nix.buildMachines = [
    {
      hostName = "eu.nixbuild.net";
      sshUser = "nandi";
      system = "aarch64-linux";
      maxJobs = 100;
      supportedFeatures = [ "benchmark" "big-parallel" ];
    }
  ];

  # Timezone
  time.timeZone = "America/Los_Angeles";

  # Sxmo - Suckless Mobile environment
  # Lightweight tiling window manager for mobile
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    windowManager.sxmo.enable = true;
  };

  # Auto-login for sxmo
  services.displayManager.autoLogin = {
    enable = true;
    user = "nandi";
  };

  # Sxmo packages
  environment.systemPackages = with pkgs; [ 
    vim
    sxmo-utils        # Core sxmo utilities
    sxmo-dwm          # Tiling window manager
    sxmo-dmenu        # Application launcher
    svkbd             # On-screen keyboard
    lisgd             # Touch gesture daemon
    clickclack        # Haptic feedback
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = "mobile-nixos";
  services.openssh.enable = true;
  services.tailscale.enable = true;
  programs.firefox.enable = true; 
  services.seatd.enable = true;
  
  # Use Network Manager
  networking.networkmanager.enable = true;
  
  # ZRAM for low memory devices
  zramSwap.enable = true;

  # User configuration
  users.users."nandi" = {
    isNormalUser = true;
    description = "nandi";
    hashedPassword = "$6$nS6RZVoeXc/AZ5eZ$lIwMwKZrIq71.dNHQ5tBDwtK0o.Ayy0p3aUh8SDH5WYuTC.8YjyoLsFTTUGaFdMvStH.pEz/v.dPZAg4zFjUw/";
    extraGroups = [
      "dialout"
      "feedbackd"
      "networkmanager"
      "video"
      "wheel"
      "seatd"
      "input"      # Required for sxmo touch gestures
    ];
  };

  system.stateVersion = "24.05";
}
