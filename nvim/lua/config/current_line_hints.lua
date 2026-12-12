local M = {}

function M.setup()
  if M.configured then
    return
  end
  M.configured = true

  local method = "textDocument/inlayHint"
  local original = vim.lsp.handlers[method]
  local cache = {}
  local previous_buffer
  local scheduled = false

  -- Keep the complete server response, but give Neovim only the active line.
  -- Copies are important: Neovim converts hint positions to byte offsets.
  local function display(entry)
    local hints = {}
    if entry.context.bufnr == vim.api.nvim_get_current_buf() then
      local row = vim.api.nvim_win_get_cursor(0)[1] - 1
      for _, hint in ipairs(entry.hints) do
        if hint.position.line == row then
          hints[#hints + 1] = hint
        end
      end
    end
    original(nil, vim.deepcopy(hints), entry.context)
  end

  vim.lsp.handlers[method] = function(err, hints, context)
    if err then
      return original(err, hints, context)
    end
    local buf = context.bufnr
    if not buf or not vim.api.nvim_buf_is_loaded(buf) then
      return
    end
    if context.version ~= vim.lsp.util.buf_versions[buf] then
      return
    end
    cache[buf] = cache[buf] or {}
    local entry = { hints = vim.deepcopy(hints or {}), context = vim.deepcopy(context) }
    cache[buf][context.client_id] = entry
    display(entry)
  end

  local group = vim.api.nvim_create_augroup("current_line_inlay_hints", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufEnter", "WinEnter", "BufLeave", "WinLeave" }, {
    group = group,
    callback = function()
      if scheduled then
        return
      end
      scheduled = true
      vim.schedule(function()
        scheduled = false
        local current = vim.api.nvim_get_current_buf()
        for buf, entries in pairs(cache) do
          if (buf == current or buf == previous_buffer) and vim.api.nvim_buf_is_loaded(buf) then
            for _, entry in pairs(entries) do
              display(entry)
            end
          end
        end
        previous_buffer = current
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event)
      cache[event.buf] = nil
    end,
  })
  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    callback = function(event)
      if cache[event.buf] then
        cache[event.buf][event.data.client_id] = nil
      end
    end,
  })
end

return M
