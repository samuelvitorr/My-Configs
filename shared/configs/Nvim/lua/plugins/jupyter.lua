return {
    {
        "benlubas/molten-nvim",
        build = ":UpdateRemotePlugins",
        ft = { "python", "markdown" },
        dependencies = { "3rd/image.nvim", "nvim-treesitter/nvim-treesitter" },
        init = function()
            if not LazyVim.is_win() then
                vim.g.molten_image_provider = "image.nvim"
            end
            vim.g.molten_output_win_max_height = 20
            vim.g.molten_virt_text_output = true
            vim.g.molten_auto_open_output = true
        end,
        keys = {
            { "<localleader>mi", "<Cmd>MoltenInit<CR>", desc = "Molten: init kernel" },
            { "<localleader>e", "<Cmd>MoltenEvaluateOperator<CR>", desc = "Molten: eval operator" },
            { "<localleader>rl", "<Cmd>MoltenEvaluateLine<CR>", desc = "Molten: eval line" },
            { "<localleader>rr", "<Cmd>MoltenReevaluateCell<CR>", desc = "Molten: re-eval cell" },
            { "<localleader>rd", "<Cmd>MoltenDelete<CR>", desc = "Molten: delete cell" },
            { "<localleader>os", "<Cmd>noautocmd MoltenEnterOutput<CR>", desc = "Molten: enter output" },
            { "<localleader>oh", "<Cmd>MoltenHideOutput<CR>", desc = "Molten: hide output" },
            { "<localleader>op", "<Cmd>MoltenImagePopup<CR>", desc = "Molten: popup image" },
            { "<localleader>ri", "<Cmd>MoltenInterrupt<CR>", desc = "Molten: interrupt kernel" },
            { "<localleader>rt", "<Cmd>MoltenRestart<CR>", desc = "Molten: restart kernel" },
            { "<localleader>os", "<Cmd>MoltenExportOutput<CR>", desc = "Molten: export outputs to .ipynb" },
        },
    },
    {
        "GCBallesteros/NotebookNavigator.nvim",
        ft = { "python", "markdown" },
        dependencies = { "benlubas/molten-nvim", "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("notebook-navigator").setup({ activate_molten = true })
        end,
        keys = {
            { "<leader>xr", "<Cmd>NotebookNavigatorRunCell<CR>", desc = "Notebook: run cell" },
            { "<leader>xR", "<Cmd>NotebookNavigatorRunAll<CR>", desc = "Notebook: run all cells" },
            { "<leader>xm", "<Cmd>NotebookNavigatorRunCell<CR>", desc = "Notebook: run cell (visual)", mode = "v" },
            { "<leader>xl", "<Cmd>NotebookNavigatorMoveCellDown<CR>", desc = "Notebook: move cell down" },
            { "<leader>xL", "<Cmd>NotebookNavigatorMoveCellUp<CR>", desc = "Notebook: move cell up" },
            { "<leader>xp", "<Cmd>NotebookNavigatorSaveAndClose<CR>", desc = "Notebook: save & close" },
        },
    },
    {
        "ajbucci/ipynb.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter", "neovim/nvim-lspconfig" },
        init = function()
            -- Windows fix: the kernel bridge reads stdin as cp1252 by default,
            -- mangling UTF-8 (�� -> "ǟ��" -> SyntaxError). Force UTF-8 on all
            -- Python child processes of nvim (including the bridge).
            vim.env.PYTHONIOENCODING = "utf-8"

            -- ipynb nao tem parser treesitter; desliga TS/highlight nesse ft para evitar erro
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "ipynb",
                callback = function(args)
                    pcall(vim.treesitter.stop, args.buf)
                    vim.bo[args.buf].syntax = ""
                end,
            })
        end,
        opts = {},
    },
    {
        "goerz/jupytext.nvim",
        version = "0.2.0",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("jupytext").setup({})
            for _, au in ipairs(vim.api.nvim_get_autocmds({ group = "JupytextPlugin", event = "BufReadCmd" })) do
                if au.pattern == "*.ipynb" then
                    vim.api.nvim_del_autocmd(au.id)
                end
            end
        end,
    },
}
