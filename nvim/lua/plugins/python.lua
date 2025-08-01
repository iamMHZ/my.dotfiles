return {
  -- Ensure tools are installed
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = { "python-lsp-server", "ruff" },
    },
  },

  -- Configure pylsp
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pylsp = {
          settings = {
            pylsp = {
              configurationSources = { "pycodestyle" },
              plugins = {
                pycodestyle = {
                  enabled = true,
                  maxLineLength = 120,
                },

                rope_completion = { enabled = true },
                rope_autoimport = { enabled = true },

                pyflakes = { enabled = false },
                pylint = { enabled = false },
                flake8 = { enabled = false },
                ruff = { enabled = false },
                mccabe = { enabled = false },
                rope = { enabled = false },
                yapf = { enabled = false },
                autopep8 = { enabled = false },
                black = { enabled = false },
              },
            },
          },
        },
      },
    },
  },

  -- Formatter setup: darker + ruff
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        darker = {
          command = "darker",
          args = { "--stdout", "-" },
          stdin = true,
        },
      },
      formatters_by_ft = {
        python = { "darker" },
      },
    },
  },

  -- pytest integration via vim-test
  {
    "vim-test/vim-test",
    keys = {
      { "<leader>Tn", "<cmd>TestNearest<cr>", desc = "Test Nearest" },
      { "<leader>Tf", "<cmd>TestFile<cr>", desc = "Test File" },
      { "<leader>Ta", "<cmd>TestSuite<cr>", desc = "Test All" },
      { "<leader>Tl", "<cmd>TestLast<cr>", desc = "Test Last" },
      { "<leader>Tv", "<cmd>TestVisit<cr>", desc = "Test Visit" },
    },
    config = function()
      vim.cmd([[
      let test#python#runner = 'pytest'
      let test#strategy = 'neovim'
    ]])
    end,
  },
}
