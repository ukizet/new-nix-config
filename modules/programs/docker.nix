{self, ...}: {
  flake.nixosModules.docker = {
    config,
    lib,
    ...
  }: {
    virtualisation.docker.enable = true;
  };
}
