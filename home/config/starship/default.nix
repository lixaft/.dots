{flakeLib, ...}: let
  c = flakeLib.colors;
in {
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$jj_bookmark$nix_shell$status$character";

      character = {
        format = "[➜](${c.syntax.comment}) ";
      };
      directory = {
        truncation_symbol = "…/";
        style = "bold ${c.lavender}";
      };
      git_branch = {
        format = "[\\(](${c.syntax.comment})[$branch]($style)[\\)](${c.syntax.comment}) ";
        style = "${c.lavender2}";
      };
      jj_bookmark = {
        format = "[\\(](${c.syntax.comment})[$bookmark(@$remote)$diverged( \\(+$overflow_count others\\))]($style)[\\)](${c.syntax.comment}) ";
        style = "${c.syntax.comment}";
      };
      status = {
        disabled = false;
        format = "[\\[$status\\]]($style) ";
        style = "bold ${c.red}";
      };
      nix_shell = {
        format = "[\\[nix\\]]($style) ";
        style = "cyan";
      };
    };
  };
}
