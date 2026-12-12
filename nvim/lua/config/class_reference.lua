local M = {}

local function package_directory(directory)
  return vim.fn.filereadable(directory .. "/__init__.py") == 1
    or vim.fn.filereadable(directory .. "/__init__.pyi") == 1
end

-- Resolve a definition's file to its regular Python package/module name.
local function module_name(path, workspace)
  local name = vim.fn.fnamemodify(path, ":t:r")
  local parts = name == "__init__" and {} or { name }
  local directory = vim.fs.dirname(path)
  while package_directory(directory) do
    table.insert(parts, 1, vim.fs.basename(directory))
    directory = vim.fs.dirname(directory)
  end
  if workspace then
    local relative = vim.fs.relpath(workspace, directory)
    local marked_root = vim.fn.filereadable(directory .. "/pyproject.toml") == 1
      or vim.fn.filereadable(directory .. "/setup.py") == 1
    assert(
      not relative or relative == "" or relative == "." or relative == "src" or marked_root,
      "Cannot infer this namespace package's import root"
    )
  end
  for _, part in ipairs(parts) do
    assert(part:match("^[%a_][%w_]*$"), "Cannot determine a valid Python module path")
  end
  assert(#parts > 0, "Cannot determine the package name")
  return table.concat(parts, ".")
end

-- Read an existing buffer when possible so unsaved class definitions are respected.
function M.reference(buf, row, column, workspace)
  local path = vim.api.nvim_buf_get_name(buf)
  assert(path:match("%.pyi?$"), "Class references currently support Python files only")
  local parser = vim.treesitter.get_parser(buf, "python")
  assert(parser, "The Python Treesitter parser is not available")
  local tree = parser:parse()[1]
  local node = tree:root():named_descendant_for_range(row, column, row, column)
  while node and node:type() ~= "class_definition" do
    node = node:parent()
  end
  assert(node, "The definition is not inside a Python class")

  local names = {}
  while node do
    if node:type() == "function_definition" then
      error("Classes defined inside functions do not have an importable reference")
    end
    if node:type() == "class_definition" then
      local name = node:field("name")[1]
      table.insert(names, 1, vim.treesitter.get_node_text(name, buf))
    end
    node = node:parent()
  end
  return module_name(path, workspace) .. "." .. table.concat(names, ".")
end

local function copy_definition(location, encoding, workspace)
  local uri = location.targetUri or location.uri
  assert(uri and uri:match("^file:"), "The language server did not return a local definition file")
  local range = location.targetSelectionRange or location.range
  local buf = vim.uri_to_bufnr(uri)
  vim.fn.bufload(buf)
  local row = range.start.line
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
  local column = vim.str_byteindex(line, encoding, range.start.character, false)
  local reference = M.reference(buf, row, column, workspace)
  vim.fn.setreg("+", reference)
  vim.notify("Copied: " .. reference)
end

function M.copy()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= "python" then
    vim.notify("Class references currently support Python files only", vim.log.levels.WARN)
    return
  end
  local clients = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/definition" })
  if #clients == 0 then
    vim.notify("No Python definition provider is attached", vim.log.levels.WARN)
    return
  end
  table.sort(clients, function(a, b)
    if (a.name == "ty") ~= (b.name == "ty") then return a.name == "ty" end
    return a.id < b.id
  end)
  local client = clients[1]
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("textDocument/definition", params, function(err, result)
    if err or not result or vim.tbl_isempty(result) then
      vim.notify("No class definition found under the cursor", vim.log.levels.WARN)
      return
    end
    local locations = (result.uri or result.targetUri) and { result } or result
    local function choose(location)
      if not location then return end
      local ok, message = pcall(copy_definition, location, client.offset_encoding, client.config.root_dir)
      if not ok then vim.notify(tostring(message), vim.log.levels.WARN) end
    end
    if #locations == 1 then
      choose(locations[1])
    else
      vim.ui.select(locations, {
        prompt = "Choose the class definition",
        format_item = function(location)
          return location.targetUri or location.uri
        end,
      }, choose)
    end
  end, buf)
end

return M
