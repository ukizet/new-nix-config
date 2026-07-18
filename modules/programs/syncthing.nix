{inputs, ...}: {
  flake.nixosModules.syncthing = {
    pkgs,
    lib,
    ...
  }: {
    services.syncthing = {
      enable = true;
      openDefaultPorts = true;
      user = "sas";
      group = "users";
      dataDir = "/home/sas"; # default folder locations relative to this
      configDir = "/home/sas/.config/syncthing";
    };
  };
}
