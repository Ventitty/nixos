{
  flake.modules.nixos.power = { pkgs, ... }:
  {
    services.power-profiles-daemon.enable = true;
    services.thermald.enable = pkgs.stdenv.hostPlatform.isx86;
  };
}
