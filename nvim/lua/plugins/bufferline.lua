return {
  -- (위의 neo-tree 설정이 있다면 이어서 작성)
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        -- 중요: 상단 바의 표시 기준을 버퍼(buffer)에서 탭(tabs)으로 전환합니다.
        mode = "tabs",
        -- 탭이 1개만 열려있어도 상단 탭 바를 항상 표시합니다.
        always_show_bufferline = true,
      },
    },
  },
}
