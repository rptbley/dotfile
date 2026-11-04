-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "habamax",
  callback = function()
    local hl_groups = {
      "Normal",          -- 기본 텍스트 영역 배경
      "NormalFloat",     -- 플로팅 창 (LSP 진단, 팁 등)
      "FloatBorder",     -- 플로팅 창 테두리
      "SignColumn",      -- Git 기호나 디버그 기호 표시 열
      "LineNr",          -- 행 번호
      "CursorLineNr",    -- 현재 행 번호
      "GitSignsAdd",     -- Git 추가 기호 배경
      "GitSignsChange",  -- Git 변경 기호 배경
      "GitSignsDelete",  -- Git 삭제 기호 배경
      "NeoTreeNormal",   -- Neo-tree 탐색기 배경
      "NeoTreeNormalNC", -- 비활성화된 Neo-tree 배경
      "StatusLine",      -- 하단 상태선 (필요한 경우)
      "StatusLineNC",    -- 비활성화된 하단 상태선
    }

    for _, group in ipairs(hl_groups) do
      vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
    end
  end,
})
