local M = {}

-- A virtualenv can have any name; identify it by its metadata and interpreter.
local function is_virtual_environment(path)
  return path ~= nil
    and vim.fn.filereadable(path .. "/pyvenv.cfg") == 1
    and vim.fn.executable(path .. "/bin/python") == 1
end

function M.find(root)
  -- Prefer the environment explicitly activated in the launching shell.
  if is_virtual_environment(vim.env.VIRTUAL_ENV) then
    return vim.env.VIRTUAL_ENV
  end
  if not root then
    return nil
  end

  -- Preferred project-local names. This project uses .venv-core.
  for _, name in ipairs({ ".venv-core", ".venv", "venv" }) do
    local path = root .. "/" .. name
    if is_virtual_environment(path) then
      return path
    end
  end
  -- Support arbitrary environment names without scanning their contents.
  local matches = {}
  for name, kind in vim.fs.dir(root) do
    local path = root .. "/" .. name
    if (kind == "directory" or kind == "link") and is_virtual_environment(path) then
      matches[#matches + 1] = path
    end
  end
  if #matches == 1 then
    return matches[1]
  end
  if #matches > 1 then
    vim.schedule(function()
      vim.notify(
        "Multiple Python environments found. Activate the desired one before starting Neovim.",
        vim.log.levels.WARN
      )
    end)
  end
  -- Without a unique choice, leave environment discovery to the language server.
end

return M
