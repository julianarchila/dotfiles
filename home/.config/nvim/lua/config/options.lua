local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.scrolloff = 10
opt.wrap = true
opt.termguicolors = true

opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

opt.swapfile = false
opt.backup = false
opt.undodir = vim.env.HOME .. "/.vim/undodir"
opt.undofile = true

opt.hlsearch = false
opt.incsearch = true
opt.isfname:append("@-@")

-- CursorHold (LSP document highlight) fires after this many ms.
opt.updatetime = 250

-- Indent guides without a plugin.
opt.list = true
opt.listchars = { tab = "│ ", leadmultispace = "│ ", trail = "·", nbsp = "␣" }

-- Treesitter folds, all open by default.
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.fillchars = { eob = " ", fold = " ", foldsep = " ", foldopen = "▾", foldclose = "▸" }

-- Don't continue comments on o/O or <CR>.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user-formatoptions", { clear = true }),
	callback = function()
		vim.opt_local.formatoptions:remove({ "r", "o" })
	end,
})
