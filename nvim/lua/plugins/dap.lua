return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "mfussenegger/nvim-dap-python",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      local dap_python = require("dap-python")

      -- Setup dap-ui
      dapui.setup()

      -- Auto open/close dap-ui
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      -- Setup Python adapter
      dap_python.setup()
      dap_python.test_runner = "pytest"

      -- 🔑 Core DAP keymaps
      vim.keymap.set("n", "<F5>", dap.continue, { desc = "DAP: Continue" })
      vim.keymap.set("n", "<F10>", dap.step_over, { desc = "DAP: Step Over" })
      vim.keymap.set("n", "<F11>", dap.step_into, { desc = "DAP: Step Into" })
      vim.keymap.set("n", "<F12>", dap.step_out, { desc = "DAP: Step Out" })
      vim.keymap.set("n", "<Leader>db", dap.toggle_breakpoint, { desc = "DAP: Toggle Breakpoint" })
      vim.keymap.set("n", "<Leader>dB", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, { desc = "DAP: Set Conditional Breakpoint" })
      vim.keymap.set("n", "<Leader>dl", function()
        dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
      end, { desc = "DAP: Log Point" })
      vim.keymap.set("n", "<Leader>dr", dap.repl.open, { desc = "DAP: Open REPL" })
      vim.keymap.set("n", "<Leader>dc", dap.run_to_cursor, { desc = "DAP: Run to Cursor" })
      vim.keymap.set("n", "<Leader>du", dapui.toggle, { desc = "DAP-UI: Toggle" })
      vim.keymap.set("n", "<Leader>dx", dap.terminate, { desc = "DAP: Terminate" })

      -- ✅ 🧪 Pytest test debugging keymaps (safe way)
      vim.keymap.set("n", "<Leader>dt", function()
        require("dap-python").test_method()
      end, { desc = "DAP: Debug Test Method" })

      vim.keymap.set("n", "<Leader>df", function()
        require("dap-python").test_class()
      end, { desc = "DAP: Debug Test Class (File)" })

      vim.keymap.set("n", "<Leader>dd", function()
        require("dap-python").debug_last()
      end, { desc = "DAP: Debug Last Test" })
    end,
  },
}

