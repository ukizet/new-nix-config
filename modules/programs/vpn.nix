{
  flake.nixosModules.vpn = {pkgs, ...}: {
    services.tailscale = {
      enable = true;
      extraSetFlags = ["--operator=sas"];
      openFirewall = true;
    };
  };
}
