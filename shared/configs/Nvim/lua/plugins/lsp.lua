-- nvim/lua/plugins/lsp.lua
return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason-org/mason-lspconfig.nvim",
      {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
          library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
        },
      },
    },
    config = function()
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
      if ok_cmp then
        capabilities = cmp_lsp.default_capabilities(capabilities)
      end
      local ok_blink, blink = pcall(require, "blink.cmp")
      if ok_blink and blink.get_lsp_capabilities then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end

      local on_attach = function(_, bufnr)
        local map = vim.keymap.set
        local opts = { buffer = bufnr, noremap = true, silent = true }

        map("n", "gd", vim.lsp.buf.definition, opts)
        map("n", "K", vim.lsp.buf.hover, opts)
        map("n", "<leader>rn", vim.lsp.buf.rename, opts)
        map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
      end

      -- keymaps on LspAttach (handlers do mason-lspconfig nao rodam mais nesta versao)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          on_attach(nil, args.buf)
        end,
      })

      -- settings extras do ruff (merge no config padrao do nvim-lspconfig)
      vim.lsp.config("ruff", {
        settings = {
          ruff = {
            lint = {
              select = { "E", "F", "W", "I", "N", "UP", "B", "A", "C4", "C9", "ISC", "RUF", "PIE" },
              ignore = { "E501" },
            },
            format = {
              select = { "isort", "black" },
            },
          },
        },
      })

      require("mason-lspconfig").setup({
        -- automatic_enable liga TUDO que esta instalado no mason via vim.lsp.enable;
        -- exclude dos servidores python extras (so pyright + ruff no buffer python)
        automatic_enable = {
          exclude = { "djls", "pylsp", "pylyzer", "pytest_language_server" },
        },
        ensure_installed = {
          "ruff",
          "taplo",
          "lua_ls",
          "ts_ls",
          "pyright",
          "rust_analyzer",
          "clangd",
          "html",
          "cssls",
          "jsonls",
          "yamlls",
          "svelte",
        },
      })
    end,
  },
}
