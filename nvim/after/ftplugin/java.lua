-- Java는 공백 4칸 들여쓰기 (LazyVim 기본값은 전역 2칸).
-- treesitter indentexpr이 "단계 수 × shiftwidth"로 계산하고, jdtls 포맷(<leader>cf)도 tabSize로 shiftwidth를 받는다.
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true
