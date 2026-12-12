# Mac Apple Silicon sous NixOS (Asahi) : noyau, GPU, son, firmware chargé au
# démarrage depuis la partition EFI. Le noyau Asahi n'a pas de cache binaire :
# il est compilé sur la machine à l'installation et à chaque mise à jour.
{ inputs, ... }:

let
  # nixpkgs-unstable suivi par nixos-apple-silicon (seule sa source est utilisée)
  unstableSrc = inputs.apple-silicon.inputs.nixpkgs;
  fromUnstable = final: path: final.callPackage "${unstableSrc}/pkgs/by-name/${path}/package.nix" { };
in
{
  flake.modules.nixos.apple-silicon = {
    imports = [ inputs.apple-silicon.nixosModules.apple-silicon-support ];

    hardware.asahi.enable = true;

    # Le module Asahi a besoin de deux paquets absents de nixpkgs 26.05 : on les
    # construit avec notre nixpkgs à partir des recettes d'unstable. Dès que
    # nixpkgs les fournit (26.11), ce sont ses versions qui sont utilisées.
    nixpkgs.overlays = [
      (final: prev: {
        avd-fw = prev.avd-fw or (fromUnstable final "av/avd-fw");
        asahi-va-driver = prev.asahi-va-driver or (fromUnstable final "as/asahi-va-driver");
      })
    ];

    # Wi-Fi Broadcom des Mac : iwd gère WPA3, contrairement à wpa_supplicant
    networking.networkmanager.wifi.backend = "iwd";
    # C'est NetworkManager, et non iwd, qui gère la connexion automatique :
    # sinon les deux se disputent la carte au démarrage
    # (« Unexpected connection related event -- is another supplicant running? »)
    networking.networkmanager.settings.device."wifi.iwd.autoconnect" = false;

    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
    };
  };
}
