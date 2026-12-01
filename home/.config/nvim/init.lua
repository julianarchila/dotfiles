-- Cache compiled Lua modules (byte-code) across sessions.
vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Mason installs servers and tools here. Putting it on PATH up front lets LSP
-- and conform find them without loading mason.nvim at startup.
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

require("config.options")
require("config.keymaps")
require("config.statusline")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
	install = { colorscheme = { "gruvbox-material" } },
	change_detection = { notify = false },
	rocks = { enabled = false },
	performance = {
		rtp = {
			disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
		},
	},
})

require("config.lsp")
