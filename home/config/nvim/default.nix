{
  flakeLib,
  pkgs,
  ...
}: {
  xdg.configFile = {
    "nvim/after".source = ./after;
    "nvim/colors".source = ./colors;
    "nvim/init.lua".source = ./init.lua;
    "nvim/plugin".source = ./plugin;
    "nvim/snippets".source = ./snippets;
    "nvim/lua/flake".source = ./lua/flake;
    "nvim/lua/conform".source = ./lua/conform;
    "nvim/lua/_flake_colors.lua".text =
      # lua
      ''
        return vim.json.decode([[${builtins.toJSON flakeLib.colors}]])
      '';
  };

  programs.neovim = {
    enable = true;

    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    withNodeJs = true;
    withPython3 = true;
    withRuby = true;

    # Required by rust-analyzer (a project devShell takes precedence).
    extraWrapperArgs = [
      "--set-default"
      "RUST_SRC_PATH"
      "${pkgs.rustPlatform.rustLibSrc}"
    ];

    extraPackages = with pkgs; [
      # Dependencies.
      cargo # Required by rust-analyzer.
      chafa # Required by fzf-lua.
      clippy # Required by rust-analyzer.
      delta # Required by fzf-lua.
      fd # Required by fzf-lua.
      fswatch # Required by nvim.
      fzf # Required by fzf-lua.
      postgresql # Required by dadbod.
      python3Packages.pylatexenc # Required by render-markdown.
      ripgrep # Required by fzf-lua.
      rustc # Required by rust-analyzer.
      sqlite # Required by dadbod.
      tree-sitter # Required by nvim.
      ueberzugpp # Required by fzf-lua.
      viu # Required by fzf-lua.
      zig # Required by zls.

      # LSP.
      bash-language-server
      clang-tools
      cmake-language-server
      gopls
      lua-language-server
      nil
      nushell
      pyright
      ruff
      rust-analyzer
      ty
      typos-lsp
      vtsls
      zls

      # Formatter & Linters.
      alejandra
      meson
      mypy
      prettier
      rustfmt
      shfmt
      stylua
    ];

    plugins = with pkgs.vimPlugins; [
      blink-cmp
      conform-nvim
      dial-nvim
      fzf-lua
      gitsigns-nvim
      indent-o-matic
      lazydev-nvim
      marks-nvim
      nvim-colorizer-lua
      nvim-treesitter
      nvim-treesitter-context
      nvim-treesitter-textobjects
      nvim-treesitter.withAllGrammars
      nvim-web-devicons
      oil-nvim
      quicker-nvim
      render-markdown-nvim
      treesj
      undotree
      vim-better-whitespace
      vim-dadbod
      vim-dadbod-completion
      vim-dadbod-ui
      vim-fugitive
      vim-illuminate
      virt-column-nvim
    ];
  };
}
