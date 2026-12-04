{...}: {
  home.shellAliases = {
    j = "jj";
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "ftaxil";
        email = "ftaxil@stimstudio.com";
      };

      aliases = {
        update = ["rebase" "-b" "heads(all()) ~ immutable()" "-d" "main"];
      };

      ui = {
        default-command = ["log"];
        pager = ":builtin";
        streampager = {
          show-ruler = false;
        };
        merge-editor = "vimdiff";
      };

      templates = {
        log = "format_commit_summary_with_refs(self, bookmarks)";

        revert_description = ''
          concat(
            'revert "' ++ description.first_line() ++ '"' ++ "\n",
            "\n",
            "This reverts commit " ++ commit_id ++ ".\n",
          )
        '';
      };
    };
  };
}
