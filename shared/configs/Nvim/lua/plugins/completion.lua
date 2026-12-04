return {
  -- PRIMARY: Supermaven (ativo por padrao)
  {
    "supermaven-inc/supermaven-nvim",
    event = "InsertEnter",
    opts = {
      keymaps = {
        accept_suggestion = "<C-a>",
        clear_suggestion = "<C-x>",
        accept_word = "<C-q>",
      },
      ignore_filetypes = { cpp = true },
      color = {
        suggestion_color = "#FFC0CB",
        cterm = 244,
      },
    },
  },

  -- FALLBACK 1 (desativado): inline completion nativo do Neovim 0.12 + copilot-language-server
  -- Ativar: mude enabled = true (e desative o Supermaven se quiser evitar conflito)
  -- Requer: Neovim >= 0.12 e :LspInstall copilot (ou copilot-language-server no PATH)
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = function()
      if not vim.lsp.inline_completion then
        return
      end
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client:supports_method("textDocument/inlineCompletion") then
            vim.lsp.inline_completion.enable(true, { bufnr = args.buf })
            vim.keymap.set("i", "<M-l>", function()
              if not vim.lsp.inline_completion.get() then
                return "<M-l>"
              end
            end, { buffer = args.buf, expr = true, desc = "Accept inline completion" })
          end
        end,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        copilot = { enabled = false },
      },
    },
  },

  -- FALLBACK 2 (desativado): minuet-ai.nvim (backend flexivel: gemini/ollama/openai etc)
  -- Ativar: enabled = true e ajuste provider/api_key (env) conforme preferir
  {
    "milanglacier/minuet-ai.nvim",
    enabled = false,
    event = "InsertEnter",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      provider = "gemini",
      virtualtext = {
        auto_trigger_ft = {},
        keymap = {
          accept = "<A-a>",
          accept_line = "<A-l>",
          next = "<A-]>",
          prev = "<A-[>",
          dismiss = "<A-e>",
        },
      },
      provider_options = {
        gemini = {
          model = "gemini-2.0-flash",
          api_key = "GEMINI_API_KEY",
          stream = true,
        },
      },
    },
  },
}
