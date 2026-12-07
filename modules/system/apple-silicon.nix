{ inputs, ... }:
let
  unstableSrc = inputs.apple-silicon.inputs.nixpkgs;
  fromUnstable = final: path: final.callPackage "${unstableSrc}/pkgs/by-name/${path}/package.nix" { };
in
{
  flake.modules.nixos.apple-silicon = {
    imports = [ inputs.apple-silicon.nixosModules.apple-silicon-support ];
    hardware.asahi.enable = true;

    nixpkgs.overlays = [
      (final: prev: {
        avd-fw = prev.avd-fw or (fromUnstable final "av/avd-fw");
        asahi-va-driver = prev.asahi-va-driver or (fromUnstable final "as/asahi-va-driver");
      })
    ];

    networking.networkmanager.wifi.backend = "iwd";
  };
}
