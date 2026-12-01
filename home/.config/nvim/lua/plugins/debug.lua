-- Everything loads on the first debug keymap.
return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"rcarriga/nvim-dap-ui",
		"nvim-neotest/nvim-nio",
		"theHamsta/nvim-dap-virtual-text",
		"leoluz/nvim-dap-go",
		{ "jay-babu/mason-nvim-dap.nvim", dependencies = { "mason-org/mason.nvim" } },
	},
	keys = {
		{ "<leader>db", "<cmd>DapToggleBreakpoint<cr>", desc = "Toggle breakpoint" },
		{ "<leader>dr", "<cmd>DapContinue<cr>", desc = "Continue" },
		{ "<leader>do", "<cmd>DapStepOver<cr>", desc = "Step over" },
		{ "<leader>di", "<cmd>DapStepInto<cr>", desc = "Step into" },
		{
			"<leader>dc",
			function()
				require("dapui").close()
			end,
			desc = "Close debug UI",
		},
	},
	config = function()
		local dap, dapui = require("dap"), require("dapui")

		-- Configures adapters installed by Mason (codelldb, delve).
		require("mason-nvim-dap").setup({ handlers = {} })
		dapui.setup()
		require("nvim-dap-virtual-text").setup({})
		require("dap-go").setup()

		dap.listeners.after.event_initialized["dapui_config"] = function()
			dapui.open()
		end
	end,
}
