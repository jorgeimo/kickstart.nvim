vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-neotest/nvim-nio',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/nvim-neotest/neotest',
  'https://github.com/rcasia/neotest-java',
  'https://github.com/nvim-neotest/neotest-python',
  'https://github.com/marilari88/neotest-vitest',
  'https://github.com/nvim-neotest/neotest-jest',
  'https://github.com/mfussenegger/nvim-dap-python',
}
-- Java parser for treesitter (nvim-treesitter "main" branch API)
require('nvim-treesitter').install { 'java', 'javascript', 'typescript', 'tsx' }

local function angular_spec(spec, path)
  local root = vim.fs.root(path, 'angular.json')
  if not spec or not root then return spec end
  local command = { vim.fs.joinpath(root, 'node_modules', '.bin', 'ng'), 'test', '--watch=false', '--reporters=default' }
  for _, arg in ipairs(spec.command) do
    local key, value = arg:match '^%-%-(%w+)=(.*)$'
    if key == 'reporter' and value == 'json' then
      table.insert(command, '--reporters=json')
    elseif key == 'outputFile' then
      table.insert(command, '--output-file=' .. value)
    elseif key == 'testNamePattern' then
      table.insert(command, '--filter=' .. value)
    end
  end
  table.insert(command, '--include=' .. path)
  spec.command = command
  spec.cwd = root
  return spec
end

local java = require 'neotest-java' {}
local java_root = java.root
local java_build_files = { 'pom.xml', 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts', 'mvnw', 'gradlew' }
java.root = function(dir)
  local root = java_root(dir)
  if not root then return nil end
  for _, name in ipairs(java_build_files) do
    if vim.uv.fs_stat(vim.fs.joinpath(root, name)) then return root end
  end
end

local vitest = require 'neotest-vitest' {}
local vitest_build_spec = vitest.build_spec
vitest.build_spec = function(args) return angular_spec(vitest_build_spec(args), args.tree:data().path) end

require('neotest').setup {
  adapters = {
    java,
    require 'neotest-python' {
      runner = 'unittest',
      dap = { justMyCode = false },
    },
    vitest,
    require 'neotest-jest' {},
  },
}

local nt = require 'neotest'
local map = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end

map('<leader>tn', function() nt.run.run() end, 'Test nearest')
map('<leader>tf', function() nt.run.run(vim.fn.expand '%') end, 'Test file')
map('<leader>tl', function() nt.run.run_last() end, 'Rerun last')
map('<leader>td', function() nt.run.run { strategy = 'dap' } end, 'Debug nearest')
map('<leader>ts', function() nt.summary.toggle() end, 'Test summary tree')
map('<leader>to', function() nt.output.open { enter = true } end, 'Test output')
map('<leader>tO', function() nt.output_panel.toggle() end, 'Output panel')
map('<leader>tw', function() nt.watch.toggle(vim.fn.expand '%') end, 'Watch file')
