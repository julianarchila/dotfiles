-- Configs come from nvim-lspconfig's `lsp/` directory. Binaries come from
-- Mason (see lua/plugins/lsp.lua), which init.lua puts on PATH.
vim.lsp.enable({
	"tsc", -- TypeScript 7 native server (`tsc --lsp`), formerly tsgo
	"oxlint",
	"tailwindcss",
	"html",
	"jsonls",
	"lua_ls",
	"clangd",
	"cmake",
	"glsl_analyzer",
	"gopls",
	"pyright",
	"phpactor",
})

-- lspconfig's `tsc` config finds a TypeScript 7 binary by running
-- `tsc --version` on the project's and the global tsc. Both calls block the
-- UI (~120 ms) when opening the first TS file of a project. Read the
-- project's version from its package.json instead, and fall back to the
-- `tsc` on PATH (TypeScript 7 from Mason).
local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }

local function project_tsc(root)
	local ok, pkg = pcall(function()
		local path = vim.fs.joinpath(root, "node_modules/typescript/package.json")
		return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
	end)
	local major = ok and type(pkg) == "table" and tonumber(tostring(pkg.version):match("^(%d+)%."))
	if major and major >= 7 then
		return vim.fs.joinpath(root, "node_modules/.bin/tsc")
	end
end

vim.lsp.config("tsc", {
	cmd = function(dispatchers, config)
		local bin = (config.root_dir and project_tsc(config.root_dir)) or "tsc"
		return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
	end,
	root_dir = function(bufnr, on_dir)
		-- Leave Deno projects to denols.
		if vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" }) then
			return
		end
		on_dir(vim.fs.root(bufnr, { lockfiles, ".git" }) or vim.fn.getcwd())
	end,
})

-- One position encoding for every client, so mixed servers in one buffer
-- (e.g. clangd + another) don't warn.
vim.lsp.config("*", {
	capabilities = { general = { positionEncodings = { "utf-16" } } },
})

vim.diagnostic.config({
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	underline = { severity = vim.diagnostic.severity.ERROR },
	virtual_text = { source = "if_many", spacing = 2 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚 ",
			[vim.diagnostic.severity.WARN] = "󰀪 ",
			[vim.diagnostic.severity.INFO] = "󰋽 ",
			[vim.diagnostic.severity.HINT] = "󰌶 ",
		},
	},
})

local highlight_group = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
	callback = function(event)
		local buf = event.buf
		local function map(keys, func, desc, mode)
			vim.keymap.set(mode or "n", keys, func, { buffer = buf, desc = "LSP: " .. desc })
		end
		local function fzf(picker)
			return function()
				require("fzf-lua")[picker]()
			end
		end

		-- Neovim also maps grn, gra, grr, gri, grt, gO and K by default.
		map("gd", fzf("lsp_definitions"), "Go to definition")
		map("gD", vim.lsp.buf.declaration, "Go to declaration")
		map("<leader>gr", fzf("lsp_references"), "References")
		map("gri", fzf("lsp_implementations"), "Go to implementation")
		map("grt", fzf("lsp_typedefs"), "Go to type definition")
		map("gO", fzf("lsp_document_symbols"), "Document symbols")
		map("gW", fzf("lsp_live_workspace_symbols"), "Workspace symbols")
		map("<leader>rn", vim.lsp.buf.rename, "Rename")
		map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
		map("<leader>vd", vim.diagnostic.open_float, "Line diagnostics")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end

		if client:supports_method("textDocument/inlayHint", buf) then
			map("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
			end, "Toggle inlay hints")
		end

		-- Highlight references to the symbol under the cursor while it rests.
		if client:supports_method("textDocument/documentHighlight", buf) then
			vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = buf })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = highlight_group,
				buffer = buf,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
				group = highlight_group,
				buffer = buf,
				callback = vim.lsp.buf.clear_references,
			})
		end
	end,
})
