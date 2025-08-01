return {
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",         -- Required
      "sindrets/diffview.nvim",        -- Optional: diff integration
      "nvim-telescope/telescope.nvim", -- Optional: telescope picker integration
    },
    cmd = "Neogit",
    keys = {
      { "<leader>gg", "<cmd>Neogit<cr>", desc = "Open Neogit" },
    },
    config = function()
      local neogit = require("neogit")
      neogit.setup({
        integrations = {
          diffview = true, -- enable if using diffview
        },
      })
    end,
  },
}

