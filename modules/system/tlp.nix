# Gestion d'énergie par TLP, avec les profils de KDE (Économie / Équilibré /
# Performances) via tlp-pd. Remplace la fonctionnalité `power` : à utiliser
# quand power-profiles-daemon n'a pas de pilote matériel (Mac Apple Silicon…),
# car KDE masque alors les profils.
{
  flake.modules.nixos.tlp =
    { lib, ... }:
    {
      services.power-profiles-daemon.enable = lib.mkForce false;

      services.tlp = {
        enable = true;
        pd.enable = true;
      };
    };
}
