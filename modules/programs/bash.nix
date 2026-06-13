{self, ...}: {
  flake.nixosModules.bash = {
    home-manager.users.${self.user}.imports = [
      {
        # programs.bash = {
        #   enable = true;
        #   bashrcExtra = ''
        #     PS1='\n\[\033[1;36m\][\[\e]0;\u@\h: \w\a\]\u@\h:\w]\$\[\033[0m\] '
        #   '';
        #   shellAliases = {
        #     # nrb = "sudo nixos-rebuild boot --flake ~/.nixos";
        #     # nrs = "sudo nixos-rebuild switch --flake ~/.nixos";
        #     # nrt = "sudo nixos-rebuild test --flake ~/.nixos";
        #   };
        # };
      }
    ];
    programs.zsh = {
      enable = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      shellAliases = {
        nixclean = "
            sudo nix-collect-garbage -d &&
            sudo nix-store --gc &&
            sudo nix-store --optimise &&
            nix-collect-garbage -d
          ";
        gs = "git status";
        gcam = "git commit -am";
        gpush = "git push";
        gpull = "git pull";
        gad = "git add .";
        scmd = "steamcmd";
        rclientbisync = "
            cd ~/Documents/Vault &&
            ~/Documents/repos/rclone_scripts/rclient.sh bisync
          ";
        hm = "home-manager switch --flake $FLAKE";
        sw = "nh os switch";
        oldsw = "
            cd ~/nix-config/ &&
            sudo nixos-rebuild boot --flake .
          ";
        oldup = "
            cd ~/nix-config/ &&
            nix flake update &&
            sudo nixos-rebuild boot --flake .
          ";
        up = "nh os boot -u";
        dv = "devenv shell";
        ys = "yabridgectl sync --prune";
        en = "cd ~/new-nix-config && nvim";
        ec = "cd ~/.config && nvim";
        lam = "llama-server -m ~/models/Qwen2.5-Coder-3B-Instruct-Q4_K_M.gguf -dev Vulkan0,Vulkan1 -ngl all --flash-attn on --cache-type-k q4_0 --cache-type-v q4_0 -np 1 -c 65536 --jinja -t 4 -b 256 -ub 128 --host 127.0.0.1 --port 8033";
        zerod = "zeroclaw daemon";
      };
      # ohMyZsh = {
      #   enable = true;
      #   theme = "agnoster";
      # };
    };
  };
}
