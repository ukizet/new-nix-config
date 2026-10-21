{self, ...}: {
  flake.nixosModules.gaming = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      lutris
      pulseaudio
      mangohud
    ];

    programs = {
      gamemode.enable = true;
      steam = {
        enable = true;
        package = pkgs.steam.override {
          extraArgs = "-cef-disable-gpu-compositing";
          extraEnv = {
            MANGOHUD = true;
          };
        };
        extraPackages = with pkgs; [
          gamescope
        ];
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        gamescopeSession.enable = true;
      };
      gamescope.enable = true;
    };
  };
}
