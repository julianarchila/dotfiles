return {
	-- Server configs (lsp/*.lua). Enabled in lua/config/lsp.lua.
	{ "neovim/nvim-lspconfig", lazy = false },

	{
		"mason-org/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
		opts = {},
	},

	-- Installs everything Mason manages, a moment after startup.
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = {
				-- LSP
				"tsc",
				"oxlint",
				"tailwindcss-language-server",
				"html-lsp",
				"json-lsp",
				"lua-language-server",
				"clangd",
				"cmake-language-server",
				"glsl_analyzer",
				"gopls",
				"pyright",
				"phpactor",
				-- Formatters
				"stylua",
				"prettierd",
				"oxfmt",
				"clang-format",
				"goimports",
				-- Debug adapters
				"codelldb",
				"delve",
			},
		},
	},

	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

	{
		"saghen/blink.cmp",
		version = "1.*",
		-- Load before the first buffer's FileType so LSP clients start with
		-- blink's completion capabilities.
		event = { "BufReadPre", "BufNewFile", "InsertEnter" },
		dependencies = { "rafamadriz/friendly-snippets" },
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = { preset = "default" },
			appearance = { nerd_font_variant = "mono" },
			completion = { documentation = { auto_show = true } },
			signature = { enabled = true },
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				per_filetype = {
					lua = { inherit_defaults = true, "lazydev" },
				},
				providers = {
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						score_offset = 100,
					},
				},
			},
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
	},

	{
		"stevearc/conform.nvim",
		cmd = "ConformInfo",
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({ async = true, lsp_format = "fallback", timeout_ms = 2000 })
				end,
				mode = { "n", "v" },
				desc = "Format buffer",
			},
		},
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				javascript = { "oxfmt" },
				javascriptreact = { "oxfmt" },
				typescript = { "oxfmt" },
				typescriptreact = { "oxfmt" },
				json = { "oxfmt" },
				jsonc = { "oxfmt" },
				css = { "prettierd" },
				scss = { "prettierd" },
				html = { "prettierd" },
				yaml = { "prettierd" },
				markdown = { "prettierd" },
				c = { "clang_format" },
				cpp = { "clang_format" },
				go = { "goimports", "gofmt" },
			},
		},
	},
}
