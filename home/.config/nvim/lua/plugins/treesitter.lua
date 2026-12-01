local parsers = {
	"lua", "vim", "vimdoc", "query", "regex",
	"bash", "markdown", "markdown_inline",
	"javascript", "typescript", "tsx", "jsdoc",
	"html", "css", "json", "yaml", "toml",
	"go", "gomod", "gosum",
	"python",
	"c", "cpp", "cmake",
	"rust",
	"dockerfile",
	"sql",
	"gitcommit", "gitignore",
	"elixir", "erlang", "gleam",
}

-- Start highlighting and, when the parser has an indents query, indentation.
local function start(buf)
	if not vim.api.nvim_buf_is_valid(buf) or vim.treesitter.highlighter.active[buf] then
		return
	end
	local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
	if not lang or not pcall(vim.treesitter.start, buf, lang) then
		return
	end
	if vim.treesitter.query.get(lang, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false, -- the main branch does not support lazy-loading
	build = function()
		require("nvim-treesitter").install(parsers):wait(300000)
		require("nvim-treesitter").update(parsers):wait(300000)
	end,
	config = function()
		local ts = require("nvim-treesitter")

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user-treesitter-start", { clear = true }),
			callback = function(args)
				-- Skip files over 256 KB.
				if vim.fn.getfsize(vim.api.nvim_buf_get_name(args.buf)) <= 256 * 1024 then
					start(args.buf)
				end
			end,
		})

		-- Install missing parsers in the background, then start highlighting in
		-- buffers that opened before their parser existed.
		local installed = {}
		for _, lang in ipairs(ts.get_installed()) do
			installed[lang] = true
		end
		local missing = vim.tbl_filter(function(lang)
			return not installed[lang]
		end, parsers)
		if #missing > 0 then
			ts.install(missing):await(vim.schedule_wrap(function()
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_loaded(buf) then
						start(buf)
					end
				end
			end))
		end
	end,
}
