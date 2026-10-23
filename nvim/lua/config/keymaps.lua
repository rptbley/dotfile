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
  -- 반 페이지 스크롤 (ctrl+d/u): 화면과 커서를 같은 줄 수만큼 함께 이동
  local function half_page(dir)
    local half = vscode.eval(
      "const r = vscode.window.activeTextEditor.visibleRanges[0]; return Math.max(1, Math.floor((r.end.line - r.start.line) / 2))"
    )
    vscode.call("editorScroll", { args = { to = dir, by = "line", value = half } })
    vim.cmd("normal! " .. half .. (dir == "down" and "j" or "k"))
  end
  vim.keymap.set({ "n", "x" }, "<C-d>", function() half_page("down") end, { desc = "Half page down" })
  vim.keymap.set({ "n", "x" }, "<C-u>", function() half_page("up") end, { desc = "Half page up" })
end
