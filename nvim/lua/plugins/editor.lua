local treesitter = {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	config = function()
		local configs = require("nvim-treesitter.configs")

		configs.setup({
			modules = {},
			auto_install = false,
			ignore_install = {},
			ensure_installed = {
				"bash",
				"html",
				"json",
				"markdown_inline",
				"sql",
				"lua",
				"java",
				"javascript",
				"typescript",
				"toml",
				"vim",
				"yaml",
			},
			sync_install = false,
			highlight = { enable = true },
			indent = { enable = true },
		})
	end,
}

local telescope = {
	"nvim-telescope/telescope.nvim",
	tag = "0.1.8",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{
			"nvim-telescope/telescope-fzf-native.nvim",
			build = "make",
		},
	},
	lazy = false,
	keys = {
		{ "<leader>ff", ":Telescope fd<CR>" },
		{ "<leader>fg", ":Telescope live_grep<CR>" },
		{ "<leader>fb", ":Telescope buffers<CR>" },
		{ "<leader>fo", ":Telescope oldfiles<CR>" },
	},
	config = function()
		local telescope = require("telescope")
		local builtin = require("telescope.builtin")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				sorting_strategy = "ascending",
				initial_mode = "normal",
				mappings = {
					i = {
						["<C-h>"] = "which_key",
					},
					n = {
						["q"] = actions.close,
						["o"] = actions.select_default,
						["s"] = actions.select_horizontal,
						["v"] = actions.select_vertical,
					},
				},
			},
			extensions = {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			},
		})

		telescope.load_extension("fzf")

		-- add GoToDefinition custom command
		vim.api.nvim_create_user_command("CustomGoToDefinition", function()
			local bufnr = vim.api.nvim_get_current_buf()
			local params = vim.lsp.util.make_position_params()
			local current_buffer_uri = params.textDocument.uri

			vim.lsp.buf_request_all(bufnr, "textDocument/definition", params, function(results_per_client)
				local result_buffer_uri = ""

				for key, value in pairs(results_per_client[1].result[1]) do
					local lowercaseKey = string.lower(key)

					if string.find(lowercaseKey, "uri") then
						result_buffer_uri = value
					end
				end

				if current_buffer_uri == result_buffer_uri then
					builtin.lsp_references()
				else
					builtin.lsp_definitions()
				end
			end)
		end, {})
	end,
}

local neotree = {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
	keys = {
		{ "<leader>1", ":Neotree filesystem toggle<CR>" },
	},
	config = function()
		require("neo-tree").setup({
			window = {
				mappings = {
					["o"] = "open",
					["<Tab>"] = "next_source",
					["oc"] = "none",
					["od"] = "none",
					["og"] = "none",
					["om"] = "none",
					["on"] = "none",
					["os"] = "none",
					["ot"] = "none",
				},
			},
			defaults_component_configs = {
				git_status = {
					symbols = {
						added = "✚",
						modified = "",
						deleted = "✖",
						renamed = "󰁕",
						untracked = "",
						ignored = "",
						unstaged = "󰄱",
						staged = "",
						conflict = "",
					},
				},
			},
		})
	end,
}

local gitsigns = {
	"lewis6991/gitsigns.nvim",
	config = function()
		local gitsigns = require("gitsigns")

		gitsigns.setup()

		vim.keymap.set("n", "<leader>hs", gitsigns.stage_hunk)
		vim.keymap.set("n", "<leader>hr", gitsigns.reset_hunk)
		vim.keymap.set("v", "<leader>hs", function()
			gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end)
		vim.keymap.set("v", "<leader>hr", function()
			gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end)
		vim.keymap.set("n", "<leader>hS", gitsigns.stage_buffer)
		vim.keymap.set("n", "<leader>hu", gitsigns.undo_stage_hunk)
		vim.keymap.set("n", "<leader>hR", gitsigns.reset_buffer)
		vim.keymap.set("n", "<leader>hp", gitsigns.preview_hunk)
		vim.keymap.set("n", "<leader>hb", function()
			gitsigns.blame_line({ full = true })
		end)
		vim.keymap.set("n", "<leader>tb", gitsigns.toggle_current_line_blame)
		vim.keymap.set("n", "<leader>hd", gitsigns.diffthis)
		vim.keymap.set("n", "<leader>hD", function()
			gitsigns.diffthis("~")
		end)
		-- vim.keymap.set("n", "<leader>td", gitsigns.toggle_deleted)
	end,
}

local dap = {
	"rcarriga/nvim-dap-ui",
	dependencies = {
		"mfussenegger/nvim-dap",
		"nvim-neotest/nvim-nio",
		"theHamsta/nvim-dap-virtual-text",
	},
	keys = {
		{ "<F5>", ":DapContinue<CR>" },
		{ "<F6>", ":DapStepOver<CR>" },
		{ "<F7>", ":DapStepInto<CR>" },
		{ "<F8>", ":DapStepOut<CR>" },
		{ "<leader>bp", ":DapToggleBreakpoint<CR>" },
		{ "<leader>bn", ':DapNew<CR>|:lua require("dapui").open()<CR>' },
		{ "<leader>bt", ':DapTerminate<CR>|:lua require("dapui").close()<CR>' },
		{ "<F3>", ":lua require('dapui').toggle<CR>" },
		{ "<leader>tm", ':DapToggleRepl<CR>|:lua require("jdtls").test_nearest_method()<CR>' },
		{ "<leader>tc", ':DapToggleRepl<CR>|:lua require("jdtls").test_class()<CR>' },
	},
	config = function()
		local dapui = require("dapui")
		dapui.setup()
		require("nvim-dap-virtual-text").setup()

		local sign = vim.fn.sign_define

		sign("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
		sign("DapBreakpointCondition", { text = "●", texthl = "DapBreakpointCondition", linehl = "", numhl = "" })
		sign("DapLogPoint", { text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" })
	end,
}

local grug = {
	"MagicDuck/grug-far.nvim",
	cmd = "GrugFar",
	keys = {
		{ "<leader>sr", ":GrugFar<CR>" },
	},
	config = function()
		require("grug-far").setup()
	end,
}

local peek = {
	"toppair/peek.nvim",
	ft = "markdown",
	build = "deno task --quiet build:fast",
	config = function()
		require("peek").setup()
		vim.api.nvim_create_user_command("PeekOpen", require("peek").open, {})
		vim.api.nvim_create_user_command("PeekClose", require("peek").close, {})
	end,
}

local neotest = {
	{
		"rcasia/neotest-java",
		ft = "java",
		keys = {
			{ "<leader>td", ":lua require('neotest').run.run()<CR>" },
		},
	},
	{
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-neotest/nvim-nio",
			"nvim-lua/plenary.nvim",
			"antoinemadec/FixCursorHold.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		config = function()
			require("neotest").setup({
				adapters = {
					require("neotest-java")({
						ignore_wrapper = false,
						junit_jar = "/Users/bang-uhyeon/.local/share/nvim/neotest-java/junit-platform-console-standalone-1.10.1.jar",
					}),
				},
			})
		end,
	},
}

return { telescope, treesitter, neotree, gitsigns, dap, grug, peek, neotest }
