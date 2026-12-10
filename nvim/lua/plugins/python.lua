return {
  -- Ensure tools are installed
  {
    "mason-org/mason.nvim",
    lazy = false, -- Expose Mason tools before Treesitter health checks and updates.
    opts = {
      ensure_installed = { "python-lsp-server", "ruff" },
    },
  },

  -- Saved pylsp + Rope setup. Select it with vim.g.python_lsp = "pylsp".
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pylsp = {
          enabled = vim.g.python_lsp == "pylsp",
          before_init = function(_, config)
            local root = config.root_dir
            if not root then return end
            -- A separate cache avoids old entries indexed from virtualenv folders.
            local folder = ".ropeproject/nvim"
            local template = vim.fn.stdpath("config") .. "/rope/config.py"
            vim.fn.mkdir(root .. "/" .. folder, "p")
            vim.fn.writefile(vim.fn.readfile(template), root .. "/" .. folder .. "/config.py")
            config.settings.pylsp.rope = vim.tbl_deep_extend(
              "force", config.settings.pylsp.rope or {}, { ropeFolder = folder }
            )
          end,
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
