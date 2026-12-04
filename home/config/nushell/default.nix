{
  lib,
  config,
  flakeLib,
  pkgs,
  ...
}: let
  c = flakeLib.colors;

  zoxide_file = "${config.xdg.cacheHome}/zoxide_init.nu";

  # Native completions (`extern` definitions) generated from carapace's specs,
  # see `help generate completions`. Arguments they don't cover still go to the
  # carapace external completer.
  completionCommands = ["git" "jj" "nix" "tmux"];
  generatedCompletions =
    pkgs.runCommand "nushell-generated-completions" {
      nativeBuildInputs = [config.programs.nushell.package pkgs.carapace];
    } ''
      export HOME=$TMPDIR
      mkdir $out
      ${lib.concatMapStrings (cmd: ''
          nu -n -c "generate completions ${cmd} --source carapace" > $out/${cmd}-completions.nu
        '')
        completionCommands}
    '';
in {
  xdg.configFile."nushell/autoload" = {
    source = generatedCompletions;
    recursive = true;
  };

  programs.nushell = {
    enable = true;

    shellAliases = {
      cd = "smart-cd";
      fg = "job unfreeze";
    };

    loadSessionVariables = false;
    # I don't really know why, but they don't seem to be added automatically.
    environmentVariables = config.home.sessionVariables;

    extraEnv =
      # nu
      ''
        $env.PATH ++= [
        ${lib.concatStringsSep "\n" (
          map (x: "  \"${x}\"") config.home.sessionPath
        )}
        ]
      '';

    extraConfig =
      # nu
      ''
        # Cd into the store location of package.
        def --env cdp [
          pkg: string,  # The nix package to cd in.
        ] {
          nix eval --raw $"nixpkgs#($pkg)" | cd $in
        }

        # Start a new http server.
        def "http serve" [
          --address (-a): string,  # Bind to this address.
          --port (-p): string,  # Bind to this port.
          directory?: string,  # Serve at this directory.
        ] {
          (${lib.getExe pkgs.python3} -m http.server
            --bind ($address | default "127.0.0.1")
            --directory ($directory | default ".")
            ($port | default "8888")
          )
        }

        def --wrapped psql [...rest] {
          if "-c" in $rest or "--command" in $rest {
            return (${pkgs.postgresql}/bin/psql ...$rest --csv | from csv)
          } else {
            ${pkgs.postgresql}/bin/psql ...$rest
          }
        }

        ${lib.getExe pkgs.zoxide} init nushell | save -f "${zoxide_file}"
        source ${zoxide_file}

        # Wrap cd (and zoxide) to return inside the tmux session path.
        def --env smart-cd [
          path?: string,  # The directory to cd in.
        ] {
          if ($path == null and $env.TMUX? != null) {
            let session_path = tmux display-message -p "#{session_path}"
            z $session_path
          } else if ($path != null) {
            z $path
          } else {
            z
          }
        }

        $env.config = {
          show_banner: false
          table: {
            mode: "light"
          }
          explore: {
            status_bar_background: {
              fg: "${c.status.fg}"
              bg: "${c.status.bg}"
            }
            selected_cell: { bg: "${c.ui.selection}" }
          }

          color_config: {
            header: { fg: "${c.lavender}", attr: b },
            row_index: { fg: "${c.ui.dim}" },
            separator: { fg: "${c.ui.separator}" },

            shape_block: { fg: "${c.syntax.comment}" },
            shape_bool: { fg: "${c.syntax.boolean}" },
            shape_custom: { fg: "${c.red}" },
            shape_external: { fg: "${c.fg}" },
            shape_externalarg: { fg: "${c.gray}" },
            shape_flag: { fg: "${c.gray}" },
            shape_float: { fg: "${c.syntax.number}" },
            shape_garabage: { fg: "${c.fg}", bg: "${c.red}" },
            shape_globpattern: { fg: "${c.syntax.string}" },
            shape_int: { fg: "${c.syntax.number}" },
            shape_internalcall: { fg: "${c.syntax.keyword}", attr: b },
            shape_list: { fg: "${c.syntax.comment}" },
            shape_literal: { fg: "${c.red}" },
            shape_nothing: { fg: "${c.fg}" },
            shape_operator: { fg: "${c.syntax.operator}" },
            shape_path: { fg: "${c.syntax.string}" },
            shape_record: { fg: "${c.red}" },
            shape_signature: { fg: "${c.syntax.comment}" },
            shape_string: { fg: "${c.syntax.string}" },
            shape_string_interpolation: { fg: "${c.syntax.comment}" },
            shape_table: { fg: "${c.syntax.comment}" },
            shape_variable: { fg: "${c.fg}" },
          }
        }

        # Carapace external completer. Set here so carapace's own integration
        # keeps it: for commands with a generated extern, nushell passes the
        # subcommand as one word ("jj log"), which carapace's doesn't split.
        $env.config.completions.external.completer = {|place|
          let words = ($place.command | first | split row " ") ++ ($place.command | skip 1)
          if ($words | length) < 2 { return null }
          with-env {CARAPACE_SHELL: nushell} {
            ${lib.getExe pkgs.carapace} $words.0 nushell ...$words | from json
          }
        }

        # Append: assigning the list replaces the default ones (Tab completion...).
        $env.config.keybindings ++= [
          {
            name: tmux_sessionizer
            modifier: CONTROL
            keycode: Char_s
            mode: emacs
            event: {
              send: executehostcommand,
              cmd: "${../../bin/tmux-sessionizer}"
            }
          }
          {
            name: tmux_sessionizer_home
            modifier: CONTROL
            keycode: Char_h
            mode: emacs
            event: {
              send: executehostcommand,
              cmd: "${../../bin/tmux-sessionizer} ${config.home.homeDirectory}"
            }
          }
          {
            name: tmux_sessionizer_tmp
            modifier: CONTROL
            keycode: Char_t
            mode: emacs
            event: {
              send: executehostcommand,
              cmd: "${../../bin/tmux-sessionizer} /tmp"
            }
          }
          {
            name: tmux_sessionizer_todo
            modifier: CONTROL
            keycode: Char_g
            mode: emacs
            event: {
              send: executehostcommand,
              cmd: "${../../bin/tmux-sessionizer} ${config.home.homeDirectory}/todo.md"
            }
          }
        ]
      '';
  };
}
