local icon = {
	"echasnovski/mini.icons",
	version = false,
	event = "VeryLazy",
	config = function()
		local mini_icons = require("mini.icons")
		mini_icons.setup()
		mini_icons.mock_nvim_web_devicons()
	end,
}

local notify = {
	"rcarriga/nvim-notify",
	event = "VeryLazy",
	cofig = function()
		require("notify").setup({
			render = "wrapped-compact",
			stages = "fade",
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

local incline = {
	"b0o/incline.nvim",
	config = function()
		local helpers = require("incline.helpers")
		local mini_icons = require("mini.icons")

		require("incline").setup({
			window = {
				padding = 0,
				margin = {
					horizontal = 0,
				},
			},
			render = function(props)
				local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
				if filename == "" then
					filename = "[No Name]"
				end

				icon = mini_icons.get("file", filename)
				local icon_color = "#9da9a0"
				local modified = vim.bo[props.buf].modified

				return {
					icon and { " ", icon, " ", guibg = icon_color, guifg = helpers.contrast_color(icon_color) } or "",
					" ",
					{ filename, gui = modified and "bold,italic" or "bold" },
					" ",
					guibg = "#44406e",
				}
			end,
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
			},
		})
	end,
}

return { icon, notify, noice, dressing, incline, colorizer, lualine }
