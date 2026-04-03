{ config, lib, pkgs, ... }:

{
  imports = [
    (import <mobile-nixos/lib/configuration.nix> { device = "pine64-pinephone"; })
    ./hardware-configuration.nix
    <mobile-nixos/examples/phosh/phosh.nix>
  ];

   systemd.services.phosh = {
     serviceConfig.ExecStartPre = [
       "-${pkgs.kbd}/bin/chvt 1"
     ];
   };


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


time.timeZone = "America/Los_Angeles";

  environment.systemPackages = with pkgs; [ vim ]; 
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = "mobile-nixos";
  services.openssh.enable = true;
  services.tailscale.enable = true;
  programs.firefox.enable = true; 
  services.seatd.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  #mobile.boot.stage-1.ssh.enable = true;
  #mobile.boot.stage-1.networking.enable = true;
  #
  # Opinionated defaults
  #
  
  # Use Network Manager
  #networking.wireless.enable = false;
  networking.networkmanager.enable = true;
  
  # Use PulseAudio
  #hardware.pulseaudio.enable = true;
  
  # Enable Bluetooth
  #hardware.bluetooth.enable = true;
  
  # Bluetooth audio
  #hardware.pulseaudio.package = pkgs.pulseaudioFull;
  
  # Enable power management options
  #powerManagement.enable = true;
  
  # It's recommended to keep enabled on these constrained devices
  zramSwap.enable = true;

  # Auto-login for phosh
  services.xserver.desktopManager.phosh = {
    user = "nandi";
  };

  #
  # User configuration
  #
  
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
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?
}
