-- jdtls는 LazyVim lang.java extra(nvim-jdtls)로 구동한다. 여기서는 extra 기본값에 덧붙이기만 한다.
-- Lombok은 extra가 Mason의 lombok.jar를 자동으로 붙인다.

-- mise가 설치한 JDK. corretto-21 같은 메이저 버전 링크는 mise가 최신 패치 버전으로 유지한다.
local jdk = vim.fn.expand("~/.local/share/mise/installs/java")

-- jdtls(v1.63+)는 Java 25 이상에서만 뜬다. 셸 JAVA_HOME(mise 21)과 별개로 jdtls만 25+ JDK로 실행.
-- 프로젝트 빌드/컴파일 JDK는 아래 runtimes로 따로 지정한다.
-- 경로가 바뀌어도(brew upgrade/autoremove, 확장 업데이트) 동작하도록 후보를 순서대로 찾는다.
--   1) mise의 25+ JDK  2) Homebrew openjdk  3) VSCode Java 확장 내장 JRE(25+)
local function find_jdtls_java_home()
  local candidates = {}
  local jdk_homes = vim.fn.glob(jdk .. "/*", false, true)
  table.sort(jdk_homes, function(a, b) return a > b end)
  for _, home in ipairs(jdk_homes) do
    local major = tonumber(vim.fs.basename(home):match("^%a+%-(%d+)%.")) -- 예: corretto-25.0.5.1.2
    if major and major >= 25 then
      table.insert(candidates, home)
    end
  end
  table.insert(candidates, "/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home")
  local vscode_jres = vim.fn.glob(vim.fn.expand("~/.vscode/extensions/redhat.java-*/jre/*"), false, true)
  table.sort(vscode_jres, function(a, b) return a > b end)
  vim.list_extend(candidates, vscode_jres)
  for _, home in ipairs(candidates) do
    if vim.fn.executable(home .. "/bin/java") == 1 then
      return home
    end
  end
end
local jdtls_java_home = find_jdtls_java_home()

-- 프로젝트의 Gradle wrapper 버전을 실행할 수 있는 JDK를 고른다. (Gradle 호환표 기준)
-- 4.x → 8, 5.0~7.2 → 11, 7.3~8.4 → 17, 8.5+ → 21. wrapper가 없으면 nil(기본값 사용).
local function gradle_java_home(root)
  local f = root and io.open(root .. "/gradle/wrapper/gradle-wrapper.properties")
  if not f then
    return nil
  end
  local text = f:read("*a")
  f:close()
  local major, minor = text:match("gradle%-(%d+)%.(%d+)")
  if not major then
    return nil
  end
  local v = tonumber(major) * 100 + tonumber(minor)
  if v < 500 then
    return jdk .. "/corretto-8"
  elseif v < 703 then
    return jdk .. "/microsoft-11"
  elseif v < 805 then
    return jdk .. "/corretto-17"
  end
  return jdk .. "/corretto-21"
end

return {
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      if jdtls_java_home then
        table.insert(opts.cmd, "--java-executable=" .. jdtls_java_home .. "/bin/java")
      else
        vim.notify(
          "jdtls: Java 25+ JDK를 찾지 못했습니다. `brew install openjdk` 또는 `mise install java@corretto-25`가 필요합니다.",
          vim.log.levels.ERROR
        )
      end
      -- .project/.classpath/.factorypath/.settings를 프로젝트 루트 대신 jdtls 워크스페이스에 저장
      table.insert(opts.cmd, "--jvm-arg=-Djava.import.generatesMetadataFilesAtProjectRoot=false")
      -- VSCode settings.json과 동일: 프로젝트용 JDK 목록과 Gradle import용 JDK
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          configuration = {
            -- 실제로 있는 경로만 넘긴다 (없는 JDK를 넘기면 jdtls가 런타임 등록에서 에러를 낸다)
            runtimes = vim.tbl_filter(function(r)
              return vim.fn.isdirectory(r.path) == 1
            end, {
              { name = "JavaSE-1.8", path = jdk .. "/corretto-8" },
              { name = "JavaSE-11", path = jdk .. "/microsoft-11" },
              { name = "JavaSE-17", path = jdk .. "/corretto-17" },
              { name = "JavaSE-21", path = jdk .. "/corretto-21", default = true },
            }),
          },
          import = {
            gradle = { java = { home = jdk .. "/corretto-21" } },
          },
          -- jdtls는 기본값이 꺼짐(VSCode 확장은 켜서 보냄). 안 켜면 <C-k>/gK가 "No signature help available"
          signatureHelp = { enabled = true },
        },
      })
      -- Mason java-test에는 jdtls에 이미 있는 jar(org.objectweb.asm 등)와 번들이 아닌 jar가 섞여 있어
      -- "A bundle is already installed" 에러로 확장 로딩이 실패한다. 중복·비번들 jar를 걸러낸다.
      opts.jdtls = function(config)
        local builtin = {}
        for _, p in ipairs(vim.fn.glob("$MASON/packages/jdtls/plugins/*.jar", false, true)) do
          builtin[vim.fs.basename(p)] = true
        end
        local seen = {}
        config.init_options = config.init_options or {}
        config.init_options.bundles = vim.tbl_filter(function(b)
          local name = vim.fs.basename(b)
          local real = vim.uv.fs_realpath(b) or b
          if builtin[name] or seen[real]
            or name:find("runner-jar-with-dependencies", 1, true)
            or name == "jacocoagent.jar" then
            return false
          end
          seen[real] = true
          return true
        end, config.init_options.bundles or {})
        -- nvim-jdtls는 settings를 초기화 뒤 didChangeConfiguration으로만 보낸다. 그러면 시작 직후의 Gradle import가
        -- java.import.gradle.java.home 등을 못 보고 jdtls 자신의 JDK(25+)로 돌다 실패한다. 초기화 옵션에도 실어 보낸다.
        -- Gradle import용 JDK는 프로젝트마다 wrapper 버전에 맞춘다. (settings 테이블은 프로젝트 간 공유되므로 복사)
        config.settings = vim.deepcopy(config.settings)
        local gradle_home = gradle_java_home(config.root_dir)
        if gradle_home then
          config.settings.java.import.gradle.java.home = gradle_home
        end
        config.init_options.settings = config.settings
        return config
      end
    end,
  },
}
