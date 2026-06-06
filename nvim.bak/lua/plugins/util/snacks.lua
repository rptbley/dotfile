local snacks = {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		bigfile = { enabled = true },
		indent = { enabled = true, only_current = true, chunk = { enabled = true } },
		input = { enabled = true },
		notifier = { enabled = true },
		picker = { enabled = true },
		scope = { enabled = true },
		scroll = { enabled = false },
		words = { enabled = true },
	},
	keys = {
    -- stylua: ignore start
		-- explorer & search
		{ "<leader>1", function(_, opts) Snacks.explorer(Snacks.config.merge(opts, {
      win = {
        list = {
          keys = {
            ["<BS>"] = "explorer_up",
            ["o"] = "confirm",
            ["h"] = "explorer_close", -- close directory
            ["a"] = "explorer_add",
            ["d"] = "explorer_del",
            ["r"] = "explorer_rename",
            ["c"] = "explorer_copy",
            ["m"] = "explorer_move",
            ["P"] = "toggle_preview",
            ["y"] = { "explorer_yank", mode = { "n", "x" } },
            ["p"] = "explorer_paste",
            ["u"] = "explorer_update",
            ["<c-c>"] = "tcd",
            ["<leader>/"] = "picker_grep",
            ["<c-t>"] = "terminal",
            ["."] = "explorer_focus",
            ["I"] = "toggle_ignored",
            ["H"] = "toggle_hidden",
            ["Z"] = "explorer_close_all",
            ["]g"] = "explorer_git_next",
            ["[g"] = "explorer_git_prev",
            ["]d"] = "explorer_diagnostic_next",
            ["[d"] = "explorer_diagnostic_prev",
            ["]w"] = "explorer_warn_next",
            ["[w"] = "explorer_warn_prev",
            ["]e"] = "explorer_error_next",
            ["[e"] = "explorer_error_prev",
          }
        }
      }
    })) end, desc = "File Explorer", },
		{ "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files", },
		{ "<leader>fb", function() Snacks.picker.buffers({focus = "list"}) end, desc = "Buffers", },
		{ "<leader>fo", function() Snacks.picker.recent() end, desc = "Recent", },
		{ "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects", },

    -- Grep
		{ "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep", },
		{ "<leader>fs", function() Snacks.picker.grep_word() end, desc = "Visual selection or word", mode = { "n", "x" }, },
		{ "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines", },

    -- Others
    { "<leader>no", function() Snacks.picker.notifications() end, desc = "Notifications" },
    { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
    { "<leader>w", function() Snacks.bufdelete() end, desc = "Delete Buffer" },
    { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss All Notifications" },
    { "]]",         function() Snacks.words.jump(vim.v.count1) end, desc = "Next Reference", mode = { "n", "t" } },
    { "[[",         function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = { "n", "t" } },

		-- stylua: ignore end
	},
}

return snacks
