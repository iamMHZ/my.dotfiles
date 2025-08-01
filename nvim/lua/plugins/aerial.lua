return {
  "stevearc/aerial.nvim",
  opts = {
    backends = { "lsp", "treesitter", "markdown" },
    layout = {
      min_width = 28,
      default_direction = "right",
    },
    show_guides = true,
    auto_jump = false,
  },
  keys = {
    { "<leader>o", "<cmd>AerialToggle<CR>", desc = "Toggle Aerial Outline" },
  },
  config = function(_, opts)
    require("aerial").setup(opts)
  end,
}

