-- A small native statusline: mode, branch, path, diagnostics, filetype,
-- progress and location. Replaces lualine.

local modes = {
	n = "NORMAL",
	no = "O-PENDING",
	v = "VISUAL",
	V = "V-LINE",
	["\22"] = "V-BLOCK",
	s = "SELECT",
	S = "S-LINE",
	["\19"] = "S-BLOCK",
	i = "INSERT",
	R = "REPLACE",
	c = "COMMAND",
	r = "PROMPT",
	["!"] = "SHELL",
	t = "TERMINAL",
}

local mode_hl = {
	n = "StlNormal",
	i = "StlInsert",
	v = "StlVisual",
	V = "StlVisual",
	["\22"] = "StlVisual",
	R = "StlReplace",
	c = "StlCommand",
	t = "StlInsert",
}

local function set_hl()
	local function fg(name)
		return vim.api.nvim_get_hl(0, { name = name, link = false }).fg
	end
	local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
	local groups = {
		StlNormal = "Function",
		StlInsert = "String",
		StlVisual = "Statement",
		StlReplace = "Error",
		StlCommand = "Type",
	}
	for group, source in pairs(groups) do
		vim.api.nvim_set_hl(0, group, { fg = bg, bg = fg(source), bold = true })
	end
end

set_hl()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("user-statusline", { clear = true }),
	callback = set_hl,
})

local M = {}

function M.render()
	local m = vim.api.nvim_get_mode().mode
	local key = m:sub(1, 1)
	local mode = ("%%#%s# %s %%*"):format(mode_hl[m] or mode_hl[key] or "StlNormal", modes[m] or modes[key] or m)

	local branch = vim.b.gitsigns_head
	branch = (branch and branch ~= "") and ("  \u{e0a0} " .. branch) or ""

	local diagnostics = vim.diagnostic.status()
	diagnostics = diagnostics ~= "" and (" " .. diagnostics .. " ") or ""

	return table.concat({
		mode,
		branch,
		" %<%f %h%m%r",
		"%=",
		diagnostics,
		" %y ",
		" %P ",
		" %l:%c ",
	})
end

_G.Statusline = M
vim.o.statusline = "%!v:lua.Statusline.render()"

return M
