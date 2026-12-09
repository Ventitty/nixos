# Mac Apple Silicon (NixOS via Asahi)
{ config, inputs, ... }:

let
  inherit (config.my) username;

  # Échelle de l'écran intégré : 1.75 = taille par défaut de macOS sur un
  # MacBook Air 13" (1.5 = plus de place, 2 = plus gros)
  scale = "1.75";
in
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
      power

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

        # Utiliser aussi la bande de l'écran autour de l'encoche (2560x1664 au
        # lieu de 2560x1600). Ancien nom, avant le noyau 6.18 : apple_dcp.show_notch
        boot.kernelParams = [ "appledrm.show_notch=1" ];

        system.stateVersion = "26.05"; # Ne pas modifier : voir `man configuration.nix`
      }

      # Mise à l'échelle de l'écran intégré, appliquée à l'ouverture de session
      # (une fois, puis à chaque changement de `scale`)
      (
        { pkgs, ... }:
        {
          home-manager.users.${username}.programs.plasma.startup.startupScript.ecran-integre.text =
            let
              kscreen-doctor = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor";
              jq = "${pkgs.jq}/bin/jq";
            in
            ''
              ecran=$(${kscreen-doctor} -j | ${jq} -r '.outputs[] | select(.name | startswith("eDP")) | .name' | head -n1)
              [ -n "$ecran" ] || ecran=$(${kscreen-doctor} -j | ${jq} -r '.outputs[0].name')
              ${kscreen-doctor} "output.$ecran.scale.${scale}"
            '';
        }
      )
    ];
  };
}
