local mini = {
	{
		"echasnovski/mini.icons",
		version = "*",
		event = "VeryLazy",
		config = function()
			local mini_icons = require("mini.icons")
			mini_icons.setup()
			mini_icons.mock_nvim_web_devicons()
		end,
	},
}

local notify = {
	"rcarriga/nvim-notify",
	event = "VeryLazy",
	cofig = function()
		require("notify").setup({
			render = "wrapped-compact",
			stages = "fade",
			background_colour = "#000000",
		})
	end,
}

local noice = {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
		"rcarriga/nvim-notify",
	},
	config = function()
		require("noice").setup({
			views = {
				cmdline_popup = {
					position = {
						row = 5,
						col = "50%",
					},
					size = {
						width = 60,
						height = "auto",
					},
				},
				popupmenu = {
					relative = "editor",
					position = {
						row = 8,
						col = "50%",
					},
					size = {
						width = 60,
						height = 10,
					},
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
					win_options = {
						winhighlight = { Normal = "Normal", FloatBorder = "DiagnosticInfo" },
					},
				},
			},
			presets = {
				inc_rename = true,
			},
			lsp = {
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
					["cmp.entry.get_documentation"] = true,
				},
				hover = {
					enabled = true,
				},
				signature = {
					enabled = false,
				},
			},
		})
	end,
}

local dressing = {
	"stevearc/dressing.nvim",
	config = function()
		require("dressing").setup({
			input = {
				enabled = true,
				border = "rounded",
				relative = "cursor",
				trim_prompt = true,
				title_pos = "center",
				start_in_insert = false,
				mappings = {
					n = {
						["<Esc>"] = "Close",
						["q"] = "Close",
						["<CR>"] = "Confirm",
					},
				},
			},
			select = {
				enabled = true,
				backend = "builtin",
				builtin = {
					border = "rounded",
					relative = "cursor",
					mappings = {
						["<Esc>"] = "Close",
						["q"] = "Close",
						["<CR>"] = "Confirm",
					},
				},
			},
		})
	end,
}

local colorizer = {
	"norcalli/nvim-colorizer.lua",
	config = function()
		require("colorizer").setup({ "*" })
	end,
}

local lualine = {
	"nvim-lualine/lualine.nvim",
	event = "VeryLazy",
	config = function()
		require("lualine").setup({
			options = {
				theme = "auto",
				component_separators = { left = " ", right = " " },
				section_separators = { left = " ", right = " " },
				disabled_filetypes = {
					statusline = { "neo-tree" },
					winbar = { "neo-tree" },
				},
				always_divide_middle = true,
				globalstatus = false,
			},
			sections = {
				lualine_a = {
					{ "mode", icon = require("mini.icons").get("file", "init.lua") },
				},
				lualine_b = {
					"branch",
					{ "diff", symbols = { added = "✚", modified = "", removed = "✖" } },
				},
				lualine_c = { "diagnostics" },
			},
		})
	end,
}

local indentline = {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	config = function()
		require("ibl").setup()
	end,
}

local bufferline = {
	"akinsho/bufferline.nvim",
	version = "*",
	dependencies = "nvim-tree/nvim-web-devicons",
	after = "catppuccin",
	config = function()
		require("bufferline").setup({
			highlights = require("catppuccin.groups.integrations.bufferline").get(),
			options = {
				offsets = {
					{
						filetype = "neo-tree",
						text = "File Explorer",
						text_align = "center",
						separator = true,
					},
				},
			},
		})
	end,
}

return { mini, notify, noice, dressing, colorizer, lualine, indentline, bufferline }
