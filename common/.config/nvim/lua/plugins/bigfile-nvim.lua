return { -- disable features for big files
  'LunarVim/bigfile.nvim',
  config = function()
    -- bigfile.nvim still calls the deprecated table form of vim.validate
    -- (vim.validate { name = { value, type } }); translate it to the new
    -- per-parameter form until upstream updates.
    local validate = vim.validate
    vim.validate = function(...)
      local params = { ... }
      if #params == 1 and type(params[1]) == 'table' then
        for name, spec in pairs(params[1]) do
          validate(name, spec[1], spec[2], spec[3], spec[4])
        end
        return true
      end
      return validate(...)
    end

    require('bigfile').setup {
      filesize = 1, -- in MB
      pattern = { '*' },
      features = {
        'indent_blankline',
        'lsp',
        'syntax',
        'treesitter',
      },
    }
  end,
}
