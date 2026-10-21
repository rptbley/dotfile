-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- VS Code (vscode-neovim) 전용 키맵
if vim.g.vscode then
  local vscode = require("vscode")
  -- 선택 범위 git 변경 되돌리기 (기존 VSCodeVim <leader>hr)
  vim.keymap.set({ "n", "x" }, "<leader>hr", function()
    vscode.action("git.revertSelectedRanges")
  end, { desc = "Revert selected ranges" })
  -- 검색 하이라이트 끄기 (기존 VSCodeVim <leader><Esc>)
  vim.keymap.set("n", "<leader><Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear hlsearch" })
end
