return { -- Indentation
  'lukas-reineke/indent-blankline.nvim',
  main = 'ibl',

  config = function()
    require('ibl').setup {
      exclude = {
        filetypes = {
          'dashboard',
        },
      },
      scope = {
        show_start = false,
        show_end = false,
      },
    }

    -- Disable indent guides in big files (see lua/bigfile.lua).
    local hooks = require 'ibl.hooks'
    hooks.register(hooks.type.ACTIVE, function(bufnr)
      return not vim.b[bufnr].bigfile
    end)
  end,
}
