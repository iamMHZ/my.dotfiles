-- Alternative to pylsp + Rope. Only the selected Python server is enabled.
-- Ruff still supplies lint fixes; Conform still formats Python with Darker.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ty = {
          enabled = vim.g.python_lsp ~= "pylsp",
          -- Installed with: uv tool install ty==1.3.0
          mason = false,
          cmd = { "ty", "server" }, -- Find the executable through PATH.
          before_init = function(_, config)
            local environment = require("config.python_env").find(config.root_dir)
            if environment then
              config.settings.ty.configuration.environment = { python = environment }
            end
          end,
          settings = {
            ty = {
              diagnosticMode = "openFilesOnly", -- Keep background diagnostics limited.
              completions = { autoImport = true },
              configuration = {},
            },
          },
        },
        ruff = {}, -- Keep Ruff enabled with either choice of Python server.
      },
    },
  },
}
