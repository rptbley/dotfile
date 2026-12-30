return {
  {
    "pmouraguedes/neodarcula.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = false , -- Enable transparent background
      dim = true, -- Dim inactive windows with a black background
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
  },
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      -- Optionally configure and load the colorscheme
      -- directly inside the plugin declaration.
      vim.g.gruvbox_material_enable_italic = true
      vim.g.gruvbox_material_foreground = 'original'
      vim.g.gruvbox_material_background = 'soft'
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "darcula-jb", -- colors/darcula-jb.lua (IntelliJ Darcula 재현). 이전: "neodarcula"
    },
  },
  -- darcula-jb 일 때 bufferline(상단 버퍼 탭)을 IntelliJ 에디터 탭 색으로 맞춘다.
  -- bufferline 은 아이콘 배경까지 자기 설정값으로 계산하므로 colors/ 가 아니라 여기서 highlights 로 준다.
  -- 함수라서 :colorscheme 을 바꿀 때마다 다시 계산되고, 다른 테마에서는 bufferline 기본 색을 쓴다.
  {
    "akinsho/bufferline.nvim",
    opts = {
      highlights = function()
        if vim.g.colors_name ~= "darcula-jb" then
          return {}
        end
        local bar = "#3C3F41" -- 탭 바·비활성 탭 (panel)
        local active = "#4E5254" -- 활성 탭 (EditorTabs.underlinedTabBackground)
        local underline = "#4A88C7" -- 활성 탭 밑줄 (TabbedPane.underlineColor)
        local fg_active = "#BBBBBB"
        local fg_inactive = "#989A9E" -- kitty·tmux 비활성 탭과 같은 색
        local modified = "#6897BB" -- FILESTATUS_MODIFIED

        local hl = {
          fill = { bg = bar },
          trunc_marker = { fg = fg_inactive, bg = bar },
          offset_separator = { fg = "#515151", bg = bar },
          tab = { fg = fg_inactive, bg = bar },
          tab_selected = { fg = fg_active, bg = active, bold = true },
          tab_separator = { fg = bar, bg = bar },
          tab_separator_selected = { fg = active, bg = active },
          tab_close = { fg = fg_inactive, bg = bar },
        }
        -- 상태별(비활성 · 다른 창에 보이는 중 · 활성) 공통 색
        local states = {
          [""] = { fg = fg_inactive, bg = bar },
          visible = { fg = fg_active, bg = bar },
          selected = { fg = fg_active, bg = active, bold = true, italic = false, underline = true, sp = underline },
        }
        local function name(base, state)
          return state == "" and base or (base .. "_" .. state)
        end
        for state, s in pairs(states) do
          local function put(base, extra)
            hl[name(base, state)] = vim.tbl_extend("force", s, extra or {})
          end
          put(state == "" and "background" or "buffer")
          put("close_button")
          put("numbers")
          put("duplicate", { italic = true })
          put("modified", { fg = modified })
          put("pick", { fg = "#CC7832", bold = true })
          put("diagnostic")
          -- 진단이 있어도 버퍼 이름(hint/info/warning/error)은 평소 색 그대로 둔다.
          -- (bufferline 기본은 가장 심한 진단 색으로 이름을 칠해서, jdtls 힌트가 오면 이름이 회색으로 흐려진다)
          -- 진단 종류는 이름 옆 개수 아이콘(*_diagnostic)의 색으로만 보인다.
          local diag_hl = { hint = "DiagnosticHint", info = "DiagnosticInfo", warning = "DiagnosticWarn", error = "DiagnosticError" }
          for d, diag in pairs(diag_hl) do
            put(d)
            put(d .. "_diagnostic", { fg = { attribute = "fg", highlight = diag } })
          end
          -- 구분선: 탭 사이는 바 색으로 숨긴다 (IntelliJ 탭에는 세로 구분선이 없다)
          hl[name("separator", state)] = { fg = bar, bg = s.bg }
        end
        -- 왼쪽 세로 막대 대신 IntelliJ 처럼 밑줄로 활성 탭을 표시한다
        hl.indicator_visible = { fg = bar, bg = bar }
        hl.indicator_selected = { fg = active, bg = active, underline = true, sp = underline }
        return hl
      end,
    },
  },
}
