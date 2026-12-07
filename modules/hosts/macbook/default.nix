# La machine : la liste des fonctionnalités qu'elle active, et ce qui lui est propre.
{ config, inputs, ... }:

{
  flake.nixosConfigurations.macbook = inputs.nixpkgs.lib.nixosSystem {
    modules = with config.flake.modules.nixos; [
      # Système
      apple-silicon
      boot
      locale_asahi
      network
      nix
      sound

      # Bureau
      kde
      theme
      alacritty

      # Applications
      embedded
      esp32
      tools

      # Utilisateurs
      home-manager
      lyre

      # Spécifique à cette machine
      ./_hardware-configuration.nix
      {
        networking.hostName = "macbook";

        system.stateVersion = "26.05"; # Ne pas modifier : voir `man configuration.nix`
      }
    ];
  };
}
