{
  programs = {
    git = {
      enable = true;

      settings = {
        user = {
          email = "gaetan@glepage.com";
          name = "Gaetan Lepage";
        };

        core.editor = "nvim";
        github.user = "GaetanLepage";
        mergetool.prompt = false;
        pull.rebase = false;
        init.defaultBranch = "master";
      };
    };

    gh = {
      enable = true;

      settings = {
        git_protocol = "ssh";
      };
    };

    lazygit = {
      enable = true;
      settings = {
        gui = {
          showDivergenceFromBaseBranch = "none";
          theme = {
            activeBorderColor = [
              "blue"
              "bold"
            ];
            selectedLineBgColor = [ "white" ];
          };
        };
        git = {
          fetchAll = false;
          localBranchSortOrder = "alphabetical";
          remoteBranchSortOrder = "alphabetical";
          log = {
            showWholeGraph = false;
            wholeGraphBranches = "upstream";
          };
        };
        update.method = "never";
      };
    };
  };

  home.shellAliases = {
    lg = "lazygit";

    gs = "git switch";
    gsc = "git switch -c";
    gfu = "git fetch upstream";
    gfo = "git fetch origin";
    gpc = "gh pr checkout";

    gwl = "git worktree list";
    gwr = "git worktree remove";
  };

  programs.fish.shellAbbrs = {
    B = "git checkout master || git checkout main && git pull && git checkout -b";
  };
}
