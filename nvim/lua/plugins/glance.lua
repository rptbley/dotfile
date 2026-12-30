-- LSP 정의·참조·구현·타입 정의를 glance.nvim 으로 본다 (snacks picker 대신).
-- 정의(gd)는 결과가 하나면 바로 이동하고, 나머지(gr/gI/gy)는 하나여도 peek 창을 띄운다.
-- 단, 커서가 이미 그 선언 위에 있으면 (IntelliJ·VSCode 처럼) 참조 목록을 띄운다.

-- LSP location 이 현재 커서 위치를 포함하는지
local function at_cursor(loc)
  local uri = loc.targetUri or loc.uri
  local range = loc.targetSelectionRange or loc.range
  if not uri or not range or uri ~= vim.uri_from_bufnr(0) then
    return false
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1
  local s, e = range.start, range["end"]
  if row < s.line or row > e.line then
    return false
  end
  -- LSP 의 character 는 UTF-16 기준이지만 선언 이름(ASCII 위주)에는 바이트 열로 비교해도 충분하다
  return not ((row == s.line and col < s.character) or (row == e.line and col > e.character))
end

return {
  {
    "dnlhc/glance.nvim",
    cmd = "Glance",
    opts = {
      hooks = {
        before_open = function(results, open, jump, method)
          if method == "definitions" and #results == 1 then
            if at_cursor(results[1]) then
              -- 선언 위: 사용처(선언 자신은 뺀 참조)가 하나면 바로 이동, 여러 개면 목록
              vim.schedule(function()
                require("glance").open("references", {
                  hooks = {
                    before_open = function(refs, open_refs, jump_ref)
                      local usages = vim.tbl_filter(function(r)
                        return not at_cursor(r)
                      end, refs)
                      if #usages == 0 then
                        vim.notify("사용하는 곳이 없습니다", vim.log.levels.INFO)
                      elseif #usages == 1 then
                        jump_ref(usages[1])
                      else
                        open_refs(usages)
                      end
                    end,
                  },
                })
              end)
            else
              jump(results[1])
            end
          else
            open(results)
          end
        end,
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          -- LazyVim snacks_picker extra 의 같은 키를 덮어쓴다
          keys = {
            { "gd", "<cmd>Glance definitions<cr>", desc = "Peek Definition (Glance)", has = "definition" },
            { "gr", "<cmd>Glance references<cr>", nowait = true, desc = "Peek References (Glance)" },
            { "gI", "<cmd>Glance implementations<cr>", desc = "Peek Implementation (Glance)" },
            { "gy", "<cmd>Glance type_definitions<cr>", desc = "Peek Type Definition (Glance)" },
          },
        },
      },
    },
  },
}
