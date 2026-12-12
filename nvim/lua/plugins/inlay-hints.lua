return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      require("config.current_line_hints").setup()
    end,
  },
}
