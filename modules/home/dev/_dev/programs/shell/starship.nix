{
  programs.starship = {
    enable = true;

    settings = {
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[✗](bold red)";
      };

      python = {
        format = "[$symbol $pyenv_prefix($version )(\\($virtualenv\\))]($style) ";
        symbol = "";
        version_format = "$raw";
        style = "bold yellow";
      };

      nix_shell = {
        format = "[$symbol$state]($style) ";
        symbol = "❄️";
      };

      # Avoid gitoxide and untracked-file scans, which are slow in large repositories.
      # https://github.com/starship/starship/issues/6519
      git_status = {
        use_git_executable = true;
        untracked = "";
      };
    };
  };
}
