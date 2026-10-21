{self, ...}: {
  flake.nixosModules.git = {
    programs.git = {
      enable = true;
      config = {
        init = {
          defaultBranch = "develop";
        };
        user = {
          name = "ukizet";
          email = "ukikatuki@gmail.com";
        };
        core = {
          editor = "nvim";
        };
        alias = {
          acp = ''!f() { git add . && git commit -m "$1" && git push; }; f'';
        };
      };
    };
  };
}
