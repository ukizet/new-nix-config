{self, ...}: {
  flake.nixosModules.gaming = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      lutris
      pulseaudio
    ];

    programs = {
      steam = {
        enable = true;
        package = pkgs.steam.override {
          extraArgs = "-cef-disable-gpu-compositing";
        };
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        gamescopeSession.enable = true;
      };
      gamescope.enable = true;
    };
  };
}
