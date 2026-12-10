-- Try GitUI alongside Neogit. The gitui executable is found through PATH.
return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>gu",
        function()
          Snacks.terminal({ "gitui" }, { cwd = LazyVim.root.git() or LazyVim.root() })
        end,
        desc = "GitUI (Project Root)",
      },
      {
        "<leader>gU",
        function()
          Snacks.terminal({ "gitui" }, { cwd = vim.fn.getcwd() })
        end,
        desc = "GitUI (Current Directory)",
      },
    },
  },
}
