-- Give notifications enough time to read before they disappear.
return {
  {
    "folke/snacks.nvim",
    opts = {
      notifier = { timeout = 5000 },
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      views = {
        mini = { timeout = 5000 },
      },
    },
  },
}
