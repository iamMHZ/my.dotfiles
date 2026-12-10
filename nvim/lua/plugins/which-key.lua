return {
  {
    "folke/which-key.nvim",
    opts = {
      preset = "modern",
      win = {
        -- Use most of the editor width instead of a narrow corner popup.
        width = 0.95,
        height = { min = 18, max = 0.85 },
        no_overlap = false,
        padding = { 1, 2 },
      },
      layout = {
        width = { min = 30, max = 50 },
      },
    },
  },
}
