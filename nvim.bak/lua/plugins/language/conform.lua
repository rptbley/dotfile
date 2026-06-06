local conform = {
	"stevearc/conform.nvim",
	event = "VeryLazy",
	config = function()
		require("conform").setup({
			formatters = {
				prettier = {
					prepend_args = {
						"--single-quote",
						"--trailing-comma",
						"es5",
						"--tab-width",
						"2",
						"--no-semi",
						"--print-width",
						"150",
					},
				},
				stylua = {
					prepend_args = {
						"--column-width",
						"200",
					},
				},
			},
			formatters_by_ft = {
				lua = { "stylua" },
				javascript = { "prettier", stop_after_first = true },
				typescript = { "prettier", stop_after_first = true },
				javascriptreact = { "prettier", stop_after_first = true },
				typescriptreact = { "prettier", stop_after_first = true },
			},
			notify_on_error = true,
			format_on_save = {
				timeout_ms = 3000,
				lsp_format = "fallback",
			},
		})
	end,
}

return conform
