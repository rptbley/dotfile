-- UI 기본값 조정
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- inlay hint 기본 끔 (필요할 때 <leader>uh 로 켜기)
      inlay_hints = { enabled = false },
      -- 진단은 왼쪽 마크(sign)만. 줄 끝 가상 텍스트 끔 → 내용은 <leader>cd 로 확인
      diagnostics = {
        virtual_text = false,
      },
    },
  },
  -- 부드러운 스크롤(snacks.scroll) 끔 (<leader>uS 로 토글 가능)
  {
    "folke/snacks.nvim",
    opts = {
      scroll = { enabled = false },
    },
  },
}
