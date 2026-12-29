{ username, ... }:

{
  home-manager.users.${username}.programs.nvf.settings.vim = {
    theme = {
      enable = true;

      default = "catppuccin";
      themes.catppuccin = {
        enable = true;
        setupOpts.flavour = "auto";
      };

      catppuccin.integrations = {
        alpha.enable = true;
        bufferline.enable = true;
        fidget.enable = true;
        gitsigns.enable = true;
        hop.enable = true;
        leap.enable = true;
        navic.enable = true;
        noice.enable = true;
        notify.enable = true;
        telescope.enable = true;
        treesitter_context.enable = true;
        which_key.enable = true;
      };
    };
  };
}
