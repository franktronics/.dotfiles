return {
  { 'j-hui/fidget.nvim', opts = {} },

  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'saghen/blink.cmp',
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/documentHighlight', event.buf) then
            local group = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, { buffer = event.buf, group = group, callback = vim.lsp.buf.document_highlight })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, { buffer = event.buf, group = group, callback = vim.lsp.buf.clear_references })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(args)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = args.buf }
              end,
            })
          end

          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Pyright does not auto-detect project venvs: without an explicit
      -- interpreter it falls back to the system python and reports project
      -- imports as unresolved. Search upward from the project root instead.
      local function find_venv_python(root)
        if not root then return nil end
        local candidates = vim.fs.find({ '.venv/bin/python', 'venv/bin/python' }, { upward = true, path = root })
        return candidates[1]
      end

      local servers = {
        bashls = {},
        clangd = {},
        cssls = {},
        dockerls = {},
        docker_compose_language_service = {},
        eslint = {},
        html = {},
        jsonls = {},
        lua_ls = {
          on_init = function(client)
            client.server_capabilities.documentFormattingProvider = false

            if client.workspace_folders then
              local path = client.workspace_folders[1].name
              if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
            end

            client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
              runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
              workspace = {
                checkThirdParty = false,
                library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), { '${3rd}/luv/library', '${3rd}/busted/library' }),
              },
            })
          end,
          settings = { Lua = { format = { enable = false } } },
        },
        marksman = {},
        pyright = {
          -- Mutate settings in place: the client snapshots `config.settings`
          -- before before_init runs, so replacing the table would not reach it.
          before_init = function(_, config)
            local python = find_venv_python(config.root_dir)
            if python then config.settings.python = vim.tbl_deep_extend('force', config.settings.python or {}, { pythonPath = python }) end
          end,
        },
        ruff = {},
        tailwindcss = {},
        terraformls = {},
        vtsls = {},
        yamlls = {},
      }

      require('mason').setup {}
      -- Mason installs live outside this repository, so everything the config
      -- relies on must be listed here to be installed on every machine.
      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, { 'clang-format', 'prettier', 'shellcheck', 'shfmt', 'stylua' })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      local capabilities = require('blink.cmp').get_lsp_capabilities()

      for name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },
}
