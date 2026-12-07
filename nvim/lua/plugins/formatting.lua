-- IntelliJ 포맷팅과 맞추기 위한 설정
-- JS/TS: Prettier (VS Code 설정과 동일한 옵션)
-- Java: VSCode의 IntelliJ Formatter 확장(oleksandrhavrysh.intellij-formatter)에 들어 있는 jar를 그대로 실행한다.
--       VSCode와 같은 jar·같은 코드 스타일(~/Default.xml)·같은 .editorconfig를 쓰므로 결과가 똑같다.

-- VSCode settings.json의 intellijFormatter.codeStylePath와 같은 파일
local CODE_STYLE = vim.fn.expand("~/Default.xml")

-- 확장 폴더 중 가장 최신 버전의 jar (확장이 업데이트돼도 따라간다)
local function intellij_jar()
  local best, best_version
  for _, dir in ipairs(vim.fn.glob("~/.vscode/extensions/oleksandrhavrysh.intellij-formatter-*", false, true)) do
    local jar = dir .. "/formatter/idea-format.jar"
    local version = vim.version.parse(dir:match("%-([%d%.]+)$") or "")
    if version and vim.fn.filereadable(jar) == 1 and (not best_version or vim.version.gt(version, best_version)) then
      best, best_version = jar, version
    end
  end
  return best
end

-- 확장의 out/formatterProcess.js JVM_FLAGS와 같게 유지
local JVM_FLAGS = {
  "--add-opens", "java.base/java.lang=ALL-UNNAMED",
  "--add-opens", "java.base/java.lang.reflect=ALL-UNNAMED",
  "--add-opens", "java.base/java.io=ALL-UNNAMED",
  "--add-opens", "java.base/java.util=ALL-UNNAMED",
  "--add-opens", "java.base/java.util.concurrent=ALL-UNNAMED",
  "--add-opens", "java.desktop/sun.awt=ALL-UNNAMED",
  "--add-opens", "java.desktop/java.awt=ALL-UNNAMED",
  "--add-opens", "java.desktop/javax.swing=ALL-UNNAMED",
  "-Djava.awt.headless=true",
}

-- jar는 파일을 제자리에서 고친다. conform이 버퍼 내용을 임시 파일($FILENAME)에 써서 넘기고 결과를 다시 읽는다.
-- .editorconfig는 임시 파일이 아니라 실제 파일 위치에서 찾게 한다.
local function intellij_args(range)
  return function(_, ctx)
    local args = vim.list_extend({}, JVM_FLAGS)
    vim.list_extend(args, { "-jar", intellij_jar() })
    local real = vim.api.nvim_buf_get_name(ctx.buf)
    if real ~= "" then
      vim.list_extend(args, { "--editorconfig-for", real })
    end
    if vim.fn.filereadable(CODE_STYLE) == 1 then
      vim.list_extend(args, { "--style", CODE_STYLE })
    else
      table.insert(args, "--default-style")
    end
    if range then
      vim.list_extend(args, { "--lines", ctx.range.start[1] .. ":" .. ctx.range["end"][1] })
    end
    table.insert(args, ctx.filename)
    return args
  end
end

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- JVM을 매번 새로 띄워서 1~2초 걸린다. LazyVim 기본 3초는 첫 실행에 빠듯해서 늘린다.
        java = { "intellij", timeout_ms = 10000 },
      },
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
        intellij = {
          meta = { url = "https://github.com/kern0x1b/intellij-code-formatter", description = "IntelliJ IDEA formatter (VSCode 확장 jar)" },
          command = function()
            local home = require("jdk").java25_home()
            return home and (home .. "/bin/java") or "java"
          end,
          args = intellij_args(false),
          range_args = intellij_args(true),
          stdin = false,
          -- 임시 파일을 프로젝트 안이 아니라 캐시 폴더에 만든다 (파일 감시·git에 안 걸리게)
          tmpfile_format = vim.fn.stdpath("cache") .. "/intellij-format/$RANDOM.$FILENAME",
          condition = function()
            return intellij_jar() ~= nil and require("jdk").java25_home() ~= nil
          end,
        },
      },
    },
  },
}
