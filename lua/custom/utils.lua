local M = {}

function M.prefers_prettier(source)
  local root = vim.fs.root(source, 'node_modules')
  if not root then return false end
  local bin = vim.fs.joinpath(root, 'node_modules', '.bin')
  local function has(name) return vim.uv.fs_stat(vim.fs.joinpath(bin, name)) ~= nil end
  return has 'prettier' and not has 'oxfmt' and not has 'oxlint'
end

return M
