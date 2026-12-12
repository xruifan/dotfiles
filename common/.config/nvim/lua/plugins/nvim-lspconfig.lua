return { -- LSP Configuration & Plugins
  'neovim/nvim-lspconfig',
  dependencies = {
    'folke/lazydev.nvim',
    'williamboman/mason.nvim',
    'williamboman/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    { -- Extensible UI for Neovim notifications
      'j-hui/fidget.nvim',
      opts = {},
    },
  },
  config = function()
    require('lazydev').setup()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc)
          -- `buf` renamed from deprecated `buffer` in Nvim 0.12.
          local opts = { desc = 'LSP: ' .. desc }
          if vim.fn.has 'nvim-0.12' == 1 then
            opts.buf = event.buf
          else
            opts.buffer = event.buf
          end
          vim.keymap.set('n', keys, func, opts)
        end

        map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
        map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
        map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
        map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
        map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
        map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
        map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
        map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
        map('K', vim.lsp.buf.hover, 'Hover Documentation')
        -- Goto Declaration
        map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
        -- Clear references when cursor moves
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.server_capabilities.documentHighlightProvider then
          -- `buf` renamed from deprecated `buffer` in Nvim 0.13.
          local buf_opt = vim.fn.has 'nvim-0.13' == 1 and { buf = event.buf } or { buffer = event.buf }
          vim.api.nvim_create_autocmd(
            { 'CursorHold', 'CursorHoldI' },
            vim.tbl_extend('force', buf_opt, {
              callback = vim.lsp.buf.document_highlight,
            })
          )

          vim.api.nvim_create_autocmd(
            { 'CursorMoved', 'CursorMovedI' },
            vim.tbl_extend('force', buf_opt, {
              callback = vim.lsp.buf.clear_references,
            })
          )
        end
      end,
    })

    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

    local servers = {
      lua_ls = {
        settings = {
          Lua = {
            runtime = { version = 'LuaJIT' },
            workspace = {
              checkThirdParty = false,
              library = {
                '${3rd}/luv/library',
                unpack(vim.api.nvim_get_runtime_file('', true)),
              },
            },
            completion = {
              callSnippet = 'Replace',
            },
          },
        },
      },
    }

    require('mason').setup()

    local ensure_installed = vim.tbl_keys(servers or {})
    vim.list_extend(ensure_installed, {
      'stylua',
      'tree-sitter-cli', -- required by nvim-treesitter main to build parsers
    })
    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    -- mason-lspconfig v2 removed the `handlers` option (it was silently
    -- ignored, so custom server settings/capabilities never applied).
    -- Configure servers directly and let mason-lspconfig auto-enable
    -- Mason-installed servers.
    for server_name, server in pairs(servers) do
      server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
      vim.lsp.config(server_name, server)
      vim.lsp.enable(server_name)
    end
    require('mason-lspconfig').setup {}
  end,
}
