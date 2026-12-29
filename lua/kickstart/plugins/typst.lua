-- Typst PDF preview in Darkline (the LSP, tinymist, is configured in init.lua)

-- tinymist exports the PDF on every save and Darkline reloads it automatically
local function open_pdf()
  local pdf = vim.fn.expand '%:p:r' .. '.pdf'
  if not vim.uv.fs_stat(pdf) then
    vim.notify('No PDF yet, save the file first', vim.log.levels.WARN)
    return
  end
  -- `-g` keeps the focus in the editor
  vim.system({ 'open', '-g', '-a', 'Darkline', pdf }, { text = true }, function(res)
    if res.code ~= 0 then vim.schedule(function() vim.notify(res.stderr, vim.log.levels.ERROR) end) end
  end)
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'typst',
  callback = function(ev) vim.keymap.set('n', '<leader>tp', open_pdf, { buf = ev.buf, desc = 'Typst [P]DF in Darkline' }) end,
})
