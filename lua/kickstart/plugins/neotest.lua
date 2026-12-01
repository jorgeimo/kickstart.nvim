vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-neotest/nvim-nio',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/nvim-neotest/neotest',
  'https://github.com/rcasia/neotest-java',
  'https://github.com/nvim-neotest/neotest-python',
  'https://github.com/mfussenegger/nvim-dap-python',
}
-- Java parser for treesitter (nvim-treesitter "main" branch API)
require('nvim-treesitter').install { 'java' }

require('neotest').setup {
  adapters = {
    require 'neotest-java' {},
    require 'neotest-python' {
      runner = 'unittest',
      dap = { justMyCode = false },
    },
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
