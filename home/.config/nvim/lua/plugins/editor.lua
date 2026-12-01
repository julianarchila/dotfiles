return {
	{
		"sainnhe/gruvbox-material",
		lazy = false,
		priority = 1000,
		config = function()
			vim.g.gruvbox_material_foreground = "mix"
			vim.g.gruvbox_material_background = "hard"
			vim.g.gruvbox_material_ui_contrast = "high"
			vim.g.gruvbox_material_float_style = "bright"
			vim.g.gruvbox_material_statusline_style = "material"
			vim.g.gruvbox_material_colors_override = { bg0 = "#16181A" }
			vim.g.gruvbox_material_better_performance = 1
			vim.cmd.colorscheme("gruvbox-material")
		end,
	},

	{
		"ibhagwan/fzf-lua",
		cmd = "FzfLua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		init = function()
			-- Route vim.ui.select through fzf-lua, loading it on first use.
			---@diagnostic disable-next-line: duplicate-set-field
			vim.ui.select = function(...)
				require("fzf-lua").register_ui_select()
				return vim.ui.select(...)
			end
		end,
		keys = {
			{ "<C-p>", "<cmd>FzfLua files<cr>", desc = "Find files" },
			{ "<C-b>", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
			{ "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Live grep" },
			{ "<leader>xx", "<cmd>FzfLua diagnostics_workspace<cr>", desc = "Diagnostics" },
		},
		opts = {
			grep = {
				-- Search hidden files, but not .git.
				rg_opts = "--hidden --glob=!.git/ --column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
			},
		},
	},

	{
		"nvim-tree/nvim-tree.lua",
		-- Loaded at startup so `nvim <dir>` opens the tree instead of netrw.
		lazy = false,
		keys = { { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "File tree" } },
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			actions = {
				use_system_clipboard = true,
				open_file = { quit_on_open = true },
			},
			filters = { dotfiles = false, git_ignored = false },
		},
	},

	{ "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

	-- Auto-close and rename JSX/HTML tags.
	{
		"windwp/nvim-ts-autotag",
		ft = { "html", "javascriptreact", "typescriptreact", "markdown" },
		opts = {},
	},
}
