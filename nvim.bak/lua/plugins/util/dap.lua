local dap = {
	"rcarriga/nvim-dap-ui",
	dependencies = {
		"mfussenegger/nvim-dap",
		"nvim-neotest/nvim-nio",
		"theHamsta/nvim-dap-virtual-text",
	},
	keys = {
		{ "<F3>", ":lua require('dapui').toggle()<CR>", silent = true, noremap = true },
		{ "<F5>", ":DapContinue<CR>", silent = true, noremap = true },
		{ "<F6>", ":DapStepOver<CR>", silent = true, noremap = true },
		{ "<F7>", ":DapStepInto<CR>", silent = true, noremap = true },
		{ "<F8>", ":DapStepOut<CR>", silent = true, noremap = true },
		{ "<leader>bp", ":DapToggleBreakpoint<CR>", silent = true, noremap = true },
		{ "<leader>bn", ':DapNew<CR>|:lua require("dapui").open()<CR>', silent = true, noremap = true },
		{ "<leader>bt", ':DapTerminate<CR>|:lua require("dapui").close()<CR>', silent = true, noremap = true },
		{
			"<leader>tm",
			':DapToggleRepl<CR>|:lua require("jdtls").test_nearest_method()<CR>',
			silent = true,
			noremap = true,
		},
		{ "<leader>tc", ':DapToggleRepl<CR>|:lua require("jdtls").test_class()<CR>', silent = true, noremap = true },
	},
	config = function()
		local dapui = require("dapui")
		dapui.setup()
		require("nvim-dap-virtual-text").setup({})

		local sign = vim.fn.sign_define

		sign("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
		sign("DapBreakpointCondition", { text = "●", texthl = "DapBreakpointCondition", linehl = "", numhl = "" })
		sign("DapLogPoint", { text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" })
	end,
}

return dap
