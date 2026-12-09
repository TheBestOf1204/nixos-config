{ pkgs, ... }:
let
  nvimTools = with pkgs; [
    tree-sitter gcc                   # treesitter parser builds

    lua-language-server               # core
    nil                               # lang.nix
    pyright ruff                      # lang.python
    vtsls                             # lang.typescript
    vscode-langservers-extracted      # jsonls, html, cssls
    roslyn-ls                         # roslyn-ls for dotnet and unity specifc
    jdt-language-server               # lang.java
    sqls                              # lsp.lua
    marksman                          # lang.markdown
    bash-language-server shellcheck   # util.dot
    yaml-language-server              # lang.yaml

    stylua shfmt nixfmt statix
    prettierd csharpier
    markdownlint-cli2 markdown-toc
    sqlfluff

    python3Packages.jupytext # needed by jupytext.nvim
  ];

  nvimWithPython = pkgs.wrapNeovim pkgs.neovim-unwrapped {
      withPython3 = true;
      extraPython3Packages = ps: with ps; [
        pynvim jupyter-client # molten, required
        nbformat              # import/export outputs to .ipynb
        pillow                # :MoltenImagePopup (plots)
      ];
    };
in
{
  environment.systemPackages = [
    (pkgs.symlinkJoin {
      name = "nvim";
      paths = [ nvimWithPython ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/nvim --suffix PATH : ${pkgs.lib.makeBinPath nvimTools}
      '';
    })
  ];
}
