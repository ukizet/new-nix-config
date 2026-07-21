{self, ...}: {
  flake.nixosModules.tmux = {pkgs, ...}: {
    programs.tmux = {
      enable = true;
      baseIndex = 1;
      clock24 = true;
      historyLimit = 5000;
      keyMode = "vi";
      newSession = true;
    };
  };
}
