-- JDK 경로 공용 모듈 (jdtls.lua, formatting.lua에서 사용)
local M = {}

-- mise가 설치한 JDK. corretto-21 같은 메이저 버전 링크는 mise가 최신 패치 버전으로 유지한다.
M.dir = vim.fn.expand("~/.local/share/mise/installs/java")

local java25_home ---@type string|false|nil

-- Java 25 이상 JDK 홈. jdtls(v1.63+)와 IntelliJ 포맷터 jar가 25+에서만 돈다.
-- 셸 JAVA_HOME(mise 21)과 별개로 찾는다. 경로가 바뀌어도(brew upgrade/autoremove, 확장 업데이트)
-- 동작하도록 후보를 순서대로 찾는다.
--   1) mise의 25+ JDK  2) Homebrew openjdk  3) VSCode Java 확장 내장 JRE(25+)
---@return string|nil
function M.java25_home()
  if java25_home ~= nil then
    return java25_home or nil
  end
  local candidates = {}
  local homes = vim.fn.glob(M.dir .. "/*", false, true)
  table.sort(homes, function(a, b) return a > b end)
  for _, home in ipairs(homes) do
    local major = tonumber(vim.fs.basename(home):match("^%a+%-(%d+)%.")) -- 예: corretto-25.0.5.1.2
    if major and major >= 25 then
      table.insert(candidates, home)
    end
  end
  table.insert(candidates, "/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home")
  local vscode_jres = vim.fn.glob("~/.vscode/extensions/redhat.java-*/jre/*", false, true)
  table.sort(vscode_jres, function(a, b) return a > b end)
  vim.list_extend(candidates, vscode_jres)
  for _, home in ipairs(candidates) do
    if vim.fn.executable(home .. "/bin/java") == 1 then
      java25_home = home
      return home
    end
  end
  java25_home = false
end

return M
