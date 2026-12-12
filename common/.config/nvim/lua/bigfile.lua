-- Big-file handling: disable treesitter, syntax, indent-blankline and LSP
-- for files over the threshold. Replaces LunarVim/bigfile.nvim (unmaintained
-- since 2023; its treesitter/indent features silently no-op against current
-- nvim-treesitter main and indent-blankline v3, and it still calls the
-- deprecated table form of vim.validate).
local M = {}

local FILESIZE_BYTES = 1 * 1024 * 1024 -- 1 MiB

-- `buf` renamed from deprecated `buffer` for autocmds in Nvim 0.13.
local function buffer_local_opts(bufnr, extra)
  local opts = extra or {}
  if vim.fn.has 'nvim-0.13' == 1 then
    opts.buf = bufnr
  else
    opts.buffer = bufnr
  end
  return opts
end

local function on_bigfile(bufnr)
  vim.b[bufnr].bigfile = true

  -- Deferred to BufReadPost: filetype/syntax detection (and runtime
  -- ftplugins for lua/markdown/help/query, which call
  -- vim.treesitter.start() themselves in Nvim 0.13) runs during
  -- BufReadPost, so clear syntax and stop treesitter only after that.
  vim.api.nvim_create_autocmd(
    'BufReadPost',
    buffer_local_opts(bufnr, {
      once = true,
      desc = 'Bigfile: disable syntax and treesitter highlighting',
      callback = function()
        -- Scheduled so this runs after the whole BufReadPost/FileType
        -- chain (ftplugins re-set syntax/treesitter synchronously there).
        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(bufnr) then
            return
          end
          -- Stop treesitter first: destroy() resets 'syntax' to '',
          -- which would otherwise reload syntax-by-filetype afterwards.
          if vim.treesitter.highlighter.active[bufnr] then
            vim.treesitter.stop(bufnr)
          end
          vim.bo[bufnr].syntax = 'OFF'
        end)
      end,
    })
  )

  -- Detach any LSP client that attaches to this buffer. Scheduled:
  -- detaching synchronously inside LspAttach does not take effect.
  vim.api.nvim_create_autocmd(
    'LspAttach',
    buffer_local_opts(bufnr, {
      desc = 'Bigfile: detach LSP clients',
      callback = function(args)
        local client_id = args.data.client_id
        vim.schedule(function()
          vim.lsp.buf_detach_client(bufnr, client_id)
        end)
      end,
    })
  )
end

function M.setup()
  local group = vim.api.nvim_create_augroup('bigfile', { clear = true })
  vim.api.nvim_create_autocmd('BufReadPre', {
    group = group,
    pattern = '*',
    desc = 'Bigfile: mark buffers larger than 1 MiB',
    callback = function(args)
      local name = vim.api.nvim_buf_get_name(args.buf)
      if name == '' then
        return
      end
      local stat = vim.uv.fs_stat(name)
      if stat and stat.size > FILESIZE_BYTES then
        on_bigfile(args.buf)
      end
    end,
  })
end

return M
