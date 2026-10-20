-- IntelliJ 포맷팅과 맞추기 위한 설정
-- JS/TS: Prettier (VS Code 설정과 동일한 옵션)

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        prettier = {
          prepend_args = {
            "--config-precedence", "prefer-file", -- 프로젝트에 .prettierrc가 있으면 그걸 우선
            "--print-width", "200",
            "--tab-width", "2",
            "--no-semi",
            "--single-quote",
            "--jsx-single-quote",
            "--trailing-comma", "all",
          },
        },
      },
    },
  },
}
