local map = vim.keymap.set

-- Save (ZZ saves and quits)
map("n", "<leader>w", "<cmd>w<cr>")

-- Move selected lines up or down
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "J", "mzJ`z")

-- Half page up or down, centered
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- Paste over a selection and keep the register
map("x", "<leader>p", '"_dP')

-- System clipboard
map({ "n", "v" }, "<leader>y", '"+y')
map("n", "<leader>Y", '"+Y')

-- Delete without yanking
map({ "n", "v" }, "<leader>d", '"_d')

-- Buffers
map("n", "H", "<cmd>bprevious<CR>")
map("n", "L", "<cmd>bnext<CR>")
map("n", "<leader>q", "<cmd>bd<CR>")
map("n", "<M-w>", "<cmd>bd!<CR>")

-- Resize splits
map("n", "<A-h>", "<cmd>vertical resize -3<CR>")
map("n", "<A-l>", "<cmd>vertical resize +3<CR>")
map("n", "<A-j>", "<cmd>resize -3<CR>")
map("n", "<A-k>", "<cmd>resize +3<CR>")

-- Toggle comments with the built-in `gc`. Terminals send Ctrl+/ as <C-_>.
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
	map("n", lhs, "gcc", { remap = true, desc = "Toggle comment" })
	map("x", lhs, "gc", { remap = true, desc = "Toggle comment" })
end

-- Replace the word under the cursor
map("n", "<leader>s", ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>")

-- Make the file executable
map("n", "<leader>X", "<cmd>!chmod +x %<CR>", { silent = true })
