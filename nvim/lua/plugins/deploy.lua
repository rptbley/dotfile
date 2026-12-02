-- 수동 배포(lua/deploy.lua)의 명령어·단축키 연결
--   <leader>ru  현재 파일 업로드 (서버 선택)
--   <leader>rd  현재 파일을 서버 하나와 diff
--   <leader>rs  프로젝트 전체를 서버들과 비교(싱크 목록)
--   <leader>ri  .nvim/deploy.lua 만들기/열기
--   탐색기(<leader>e)에서
--     <Tab>으로 여러 개 고른 뒤 U → 고른 파일/디렉터리를 업로드 (서버 선택)
--     S → 커서의 디렉터리(파일이면 그 상위)를 서버들과 비교
--   싱크 목록에서: <CR> diff, <Tab> 선택, (노멀 모드) u 업로드 / d 다운로드
return {
  {
    "folke/snacks.nvim",
    init = function()
      require("deploy").setup()
    end,
    keys = {
      {
        "<leader>ru",
        function()
          require("deploy").upload_current()
        end,
        desc = "Upload File",
      },
      {
        "<leader>rd",
        function()
          require("deploy").diff()
        end,
        desc = "Diff with Remote",
      },
      {
        "<leader>rs",
        function()
          require("deploy").sync()
        end,
        desc = "Sync with Servers",
      },
      {
        "<leader>ri",
        function()
          require("deploy").init()
        end,
        desc = "Deploy Config",
      },
    },
    opts = {
      picker = {
        sources = {
          explorer = {
            actions = {
              deploy_upload = function(picker)
                local paths = {}
                for _, item in ipairs(picker:selected({ fallback = true })) do
                  table.insert(paths, Snacks.picker.util.path(item))
                end
                picker.list:set_selected() -- 선택 해제
                require("deploy").upload(paths)
              end,
              deploy_sync = function(picker, item)
                local path = item and Snacks.picker.util.path(item)
                if path then
                  require("deploy").sync(item.dir and path or vim.fs.dirname(path))
                end
              end,
            },
            win = {
              list = {
                keys = {
                  ["U"] = "deploy_upload",
                  ["S"] = "deploy_sync",
                },
              },
            },
          },
        },
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>r", group = "remote deploy", icon = "󰕒" },
      },
    },
  },
}
