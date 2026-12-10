return {
  -- Ensure tools are installed
  {
    "mason-org/mason.nvim",
    lazy = false, -- Expose Mason tools before Treesitter health checks and updates.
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

  -- Use Conform's built-in Darker integration.
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        darker = {
          command = function(self, ctx)
            local paths = {
              ".venv-core/bin/darker",
              ".venv/bin/darker",
              "venv/bin/darker",
            }
            if vim.env.VIRTUAL_ENV then
              table.insert(paths, 1, vim.env.VIRTUAL_ENV .. "/bin/darker")
            end
            return require("conform.util").find_executable(paths, "darker")(self, ctx)
          end,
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
