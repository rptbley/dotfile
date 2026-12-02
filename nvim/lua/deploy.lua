-- 수동 배포: 직접 고른 파일/디렉터리를 배포 설정에 적힌 "모든" 서버에 올린다.
-- (로드 밸런싱 중인 서버들에 같은 파일을 한 번에 반영하기 위함)
--
-- 설정 위치: ~/.local/share/nvim/deploy.lua (git 밖) 한 파일에 프로젝트 경로별로 적는다.
--            프로젝트 안에 .nvim/deploy.lua가 있으면 그쪽이 우선(예전 방식 호환).
--
-- 업로드: 파일은 ssh로 원격 디렉터리를 만든 뒤 내용을 보낸다(새 디렉터리도 OK), 디렉터리는 rsync.
-- 싱크: 서버마다 rsync --dry-run으로 차이(변경/로컬만/원격만)를 뽑아 picker에 보여주고,
--       고른 항목을 업로드/다운로드한다. 원격 파일 삭제는 하지 않는다.
-- 인증: 서버마다 처음 한 번 플로팅 터미널에서 비밀번호를 입력해 SSH 마스터 연결(ControlMaster)을 연다.
--       이후 scp/rsync/ssh는 모두 그 연결을 재사용하므로 다시 묻지 않는다(ControlPersist 동안 유지).
--       비밀번호는 어디에도 저장하지 않는다. 작업용 연결은 BatchMode라 마스터가 없으면 멈추지 않고 실패한다.
local M = {}

local PROJECT_CONFIG = ".nvim/deploy.lua"
local GLOBAL_CONFIG = vim.fn.stdpath("data") .. "/deploy.lua"
local DEFAULT_EXCLUDE = { ".git", ".nvim", ".idea", ".DS_Store" }
local MAX_JOBS = 4 -- 동시 SSH 연결 수 (서버 MaxStartups 제한에 걸리지 않게)
-- 소켓 경로는 짧아야 한다: ssh는 "<경로>.<16자>" 임시 소켓을 만든 뒤 이름을 바꾸는데,
-- macOS의 소켓 경로 한도(103자)를 넘으면 인증 직후 종료된다. (stdpath("state")는 너무 길어 실패했음)
local CONTROL_DIR = vim.fn.expand("~/.ssh/deploy")
local CONTROL_PATH = "ControlPath=" .. CONTROL_DIR .. "/%C" -- %C: host·port·user 해시(40자)
local CONTROL_PERSIST = "30m" -- 마지막 사용 후 마스터 연결을 유지하는 시간
-- 작업용 연결: 마스터를 재사용만 하고(ControlMaster=no), 비밀번호 프롬프트는 띄우지 않는다(BatchMode).
local SSH_OPTS = {
  "-o",
  "BatchMode=yes",
  "-o",
  "ConnectTimeout=10",
  "-o",
  "ControlMaster=no",
  "-o",
  CONTROL_PATH,
}
local SSH = "ssh " .. table.concat(SSH_OPTS, " ")

local GLOBAL_HEADER = [[
-- 프로젝트별 배포 대상 (lua/deploy.lua). 서버 정보가 dotfiles git에 섞이지 않게 stdpath("data")에 둔다.
-- 키: 로컬 프로젝트 루트. 그 아래의 파일에 이 설정이 쓰인다. (겹치면 더 긴 경로가 우선)
return {
}]]

local function entry_template(key)
  return vim.split(
    ([[
  [%q] = {
    -- ~/.ssh/config의 Host 이름 또는 user@host. 업로드는 servers 전체에 나간다.
    -- 서버마다 경로가 다르면 { host = "web2", remote = "/other/path" } 처럼 적는다.
    servers = { "web1", "web2" },
    -- 원격 프로젝트 루트 (위 키의 로컬 디렉터리에 대응)
    remote = "/var/www/myapp",
    -- 디렉터리 업로드·싱크 때 제외할 이름/패턴 (rsync --exclude)
    exclude = { ".git", ".idea", ".DS_Store", "node_modules" },
    -- 업로드/다운로드 전에 확인 창 띄우기
    confirm = true,
  },]]):format(key),
    "\n"
  )
end

local STATUS = {
  changed = { label = "변경", hl = "DiagnosticWarn" },
  ["local"] = { label = "로컬만", hl = "DiagnosticOk" },
  remote = { label = "원격만", hl = "DiagnosticInfo" },
}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "Deploy" })
end

-- 원격 셸에 넘길 인자 따옴표 처리
local function shq(s)
  return "'" .. s:gsub("'", [['\'']]) .. "'"
end

local function pad(s, width)
  return s .. string.rep(" ", math.max(0, width - vim.fn.strdisplaywidth(s)))
end

local function normalize(path)
  local p = vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
  return (p:gsub("/$", ""))
end

-- path에 적용되는 설정을 찾는다. → root, conf, file  (설정 파일 자체가 깨졌으면 nil, err, file)
-- 1) path 또는 그 상위의 .nvim/deploy.lua  2) 전역 파일에서 path를 포함하는 가장 긴 프로젝트 경로
local function find_config(path)
  local dir = vim.fn.isdirectory(path) == 1 and path or vim.fs.dirname(path)
  while dir do
    local file = dir .. "/" .. PROJECT_CONFIG
    if vim.uv.fs_stat(file) then
      local ok, conf = pcall(dofile, file)
      if not ok then
        return nil, conf, file
      end
      return dir, conf, file
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir then
      break
    end
    dir = parent
  end

  if not vim.uv.fs_stat(GLOBAL_CONFIG) then
    return
  end
  local ok, all = pcall(dofile, GLOBAL_CONFIG)
  if not ok or type(all) ~= "table" then
    return nil, tostring(all), GLOBAL_CONFIG
  end
  local best, best_conf
  for key, conf in pairs(all) do
    local root = normalize(vim.fn.expand(key))
    if (path == root or vim.startswith(path, root .. "/")) and (not best or #root > #best) then
      best, best_conf = root, conf
    end
  end
  if best then
    return best, best_conf, GLOBAL_CONFIG
  end
end

local function current_path()
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" and vim.bo.buftype == "" then
    return name
  end
  return vim.fn.getcwd()
end

local function load(path)
  local root, conf, file = find_config(normalize(path))
  if not root and file then
    notify("설정 파일 오류 (" .. file .. ")\n" .. tostring(conf), vim.log.levels.ERROR)
    return
  end
  if not root then
    notify(
      "이 프로젝트의 배포 설정이 없습니다.\n<leader>ri (:DeployInit) 로 추가하세요.",
      vim.log.levels.WARN
    )
    return
  end
  if type(conf) ~= "table" then
    notify("설정 형식 오류 (" .. file .. "): 테이블이어야 합니다.", vim.log.levels.ERROR)
    return
  end
  local servers = {}
  for _, s in ipairs(conf.servers or {}) do
    if type(s) == "string" then
      s = { host = s }
    end
    local remote = s.remote or conf.remote
    if not s.host or not remote then
      notify("servers 항목에 host 또는 remote가 없습니다.", vim.log.levels.ERROR)
      return
    end
    table.insert(servers, { host = s.host, remote = (remote:gsub("/$", "")) })
  end
  if #servers == 0 then
    notify("servers가 비어 있습니다.", vim.log.levels.ERROR)
    return
  end
  local hosts = table.concat(
    vim.tbl_map(function(s)
      return s.host
    end, servers),
    ", "
  )
  return {
    root = root,
    servers = servers,
    hosts = hosts,
    exclude = conf.exclude or DEFAULT_EXCLUDE,
    confirm = conf.confirm ~= false,
  }
end

local function relpath(root, path)
  if path == root then
    return ""
  end
  if vim.startswith(path, root .. "/") then
    return path:sub(#root + 2)
  end
end

local function remote_path(server, rel)
  return server.remote .. (rel ~= "" and "/" .. rel or "")
end

local function summarize(items, max)
  local s = table.concat(vim.list_slice(items, 1, max), ", ")
  if #items > max then
    s = s .. (" 외 %d개"):format(#items - max)
  end
  return s
end

-- ── SSH 마스터 연결 (비밀번호 1회 입력) ────────────────────────────────────

local function master_alive(host)
  local r = vim.system({ "ssh", "-o", CONTROL_PATH, "-O", "check", host }, { text = true }):wait(5000)
  return r.code == 0
end

-- 플로팅 터미널에서 ssh 마스터 연결을 연다. 비밀번호(와 처음 접속 시 지문 확인)는 여기서 입력한다.
-- -f: 인증이 끝나면 백그라운드로 빠지고 이 프로세스는 종료 → 창을 닫고 cb(true)
local function open_master(host, cb)
  vim.fn.mkdir(CONTROL_DIR, "p", tonumber("700", 8))
  local buf = vim.api.nvim_create_buf(false, true)
  local width, height = math.min(80, vim.o.columns - 4), 8
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = (" %s 접속 (취소: Ctrl-C) "):format(host),
    title_pos = "center",
  })
  local cmd = {
    "ssh",
    "-o",
    "ConnectTimeout=10",
    "-o",
    "ControlMaster=auto", -- auto: 남아 있는 죽은 소켓은 지우고 새 마스터가 된다
    "-o",
    CONTROL_PATH,
    "-o",
    "ControlPersist=" .. CONTROL_PERSIST,
    "-N",
    "-f",
    host,
  }
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        local function close()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
          if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
          end
        end
        local ok = code == 0 and master_alive(host)
        if ok or not vim.api.nvim_buf_is_valid(buf) then
          close()
          return cb(ok)
        end
        -- 실패: ssh가 남긴 메시지를 읽을 수 있게 창을 남겨 두고 q / <CR> / <Esc>로 닫는다.
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_set_config(win, {
            title = (" %s 접속 실패 (exit %d) — q 로 닫기 "):format(host, code),
            title_pos = "center",
          })
        end
        vim.cmd.stopinsert()
        for _, key in ipairs({ "q", "<CR>", "<Esc>" }) do
          vim.keymap.set({ "n", "t" }, key, close, { buffer = buf, nowait = true })
        end
        cb(false)
      end)
    end,
  })
  vim.cmd.startinsert()
end

-- hosts 각각에 마스터 연결이 있게 한 뒤(없으면 차례로 비밀번호 입력) cb()를 호출한다.
local function with_masters(hosts, cb)
  local i = 0
  local function step()
    i = i + 1
    local host = hosts[i]
    if not host then
      return cb()
    end
    if master_alive(host) then
      return step()
    end
    open_master(host, function(ok)
      if ok then
        step()
      else
        notify(host .. " 접속 실패 (비밀번호·네트워크 확인)", vim.log.levels.ERROR)
      end
    end)
  end
  step()
end

local function hosts_of(jobs)
  local ret, seen = {}, {}
  for _, j in ipairs(jobs) do
    if not seen[j.host] then
      seen[j.host] = true
      table.insert(ret, j.host)
    end
  end
  return ret
end

-- 열려 있는 마스터 연결을 모두 닫는다.
function M.disconnect()
  local closed = {}
  for name in vim.uv.fs_stat(CONTROL_DIR) and vim.fs.dir(CONTROL_DIR) or function() end do
    local sock = CONTROL_DIR .. "/" .. name
    vim.system({ "ssh", "-o", "ControlPath=" .. sock, "-O", "exit", "_" }):wait(5000)
    table.insert(closed, name)
  end
  notify(#closed > 0 and ("연결 %d개를 닫았습니다."):format(#closed) or "열린 연결이 없습니다.")
end

-- ── 전송 작업 ────────────────────────────────────────────────────────────

-- 로컬 파일 하나를 서버에 올린다. 원격 상위 디렉터리가 없으면 만든다.
local function upload_file_job(s, path, rel, label)
  local dest = remote_path(s, rel)
  local remote_cmd = ("mkdir -p %s && cat > %s"):format(shq(vim.fs.dirname(dest)), shq(dest))
  local cmd = vim.list_extend({ "ssh" }, SSH_OPTS)
  vim.list_extend(cmd, { s.host, remote_cmd })
  return {
    cmd = cmd,
    host = s.host,
    label = label or rel,
    before = function(job)
      local f = io.open(path, "rb")
      if not f then
        return false, "로컬 파일을 읽을 수 없습니다"
      end
      job.stdin = f:read("*a")
      f:close()
    end,
  }
end

-- 로컬 디렉터리를 서버에 rsync로 올린다(--delete 없음).
local function upload_dir_job(s, path, rel, exclude, label)
  local cmd = { "rsync", "-rlzi", "--checksum", "-e", SSH }
  for _, e in ipairs(exclude) do
    vim.list_extend(cmd, { "--exclude", e })
  end
  vim.list_extend(cmd, { path .. "/", s.host .. ":" .. remote_path(s, rel) .. "/" })
  return { cmd = cmd, host = s.host, label = label or rel .. "/" }
end

-- 서버의 파일 하나를 로컬로 받는다. 로컬 상위 디렉터리가 없으면 만든다.
local function download_file_job(s, rel, path, label)
  local cmd = vim.list_extend({ "scp", "-q" }, SSH_OPTS)
  vim.list_extend(cmd, { s.host .. ":" .. remote_path(s, rel), path })
  return {
    cmd = cmd,
    host = s.host,
    label = label or rel,
    before = function()
      vim.fn.mkdir(vim.fs.dirname(path), "p")
    end,
  }
end

-- 작업을 MAX_JOBS개씩 병렬로 돌리고, 전부 끝나면 on_done(jobs)를 호출한다. 결과는 job.result에 담긴다.
local function run_all(jobs, on_done)
  local next_i, active, finished = 0, 0, 0
  local pump
  local function finish(job, result)
    job.result = result
    active = active - 1
    finished = finished + 1
    if finished == #jobs then
      on_done(jobs)
    else
      pump()
    end
  end
  pump = function()
    while active < MAX_JOBS and next_i < #jobs do
      next_i = next_i + 1
      active = active + 1
      local job = jobs[next_i]
      local ok, err = true, nil
      if job.before then
        ok, err = job.before(job)
      end
      if ok == false then
        vim.schedule(function()
          finish(job, { code = 1, stderr = err })
        end)
      else
        vim.system(job.cmd, { text = true, stdin = job.stdin }, function(r)
          vim.schedule(function()
            finish(job, r)
          end)
        end)
      end
    end
  end
  pump()
end

-- 확인 → 실행 → 결과 알림. o = { verb, desc, confirm, on_done(ok), on_cancel }
local function execute(jobs, o)
  local function run()
    notify(("%s 중... %s"):format(o.verb, o.desc))
    run_all(jobs, function()
      local failed = {}
      for _, j in ipairs(jobs) do
        if j.result.code ~= 0 then
          table.insert(failed, ("✗ %s  %s\n  %s"):format(j.host, j.label, vim.trim(j.result.stderr or "")))
        end
      end
      if #failed == 0 then
        notify(("✓ %s 완료: %s"):format(o.verb, o.desc))
      else
        notify(
          ("%s %d/%d건 실패\n%s"):format(o.verb, #failed, #jobs, table.concat(failed, "\n")),
          vim.log.levels.ERROR
        )
      end
      if o.on_done then
        o.on_done(#failed == 0)
      end
    end)
  end

  local function go()
    with_masters(hosts_of(jobs), run)
  end

  if not o.confirm then
    return go()
  end
  vim.ui.select({ o.verb, "취소" }, { prompt = o.desc }, function(choice)
    if choice == o.verb then
      go()
    elseif o.on_cancel then
      o.on_cancel()
    end
  end)
end

-- 서버의 파일을 임시 파일로 받아 cb(tmp)를 호출한다.
local function fetch_remote_now(s, rel, cb)
  local tmp = vim.fn.tempname() .. "_" .. vim.fs.basename(rel) -- 확장자를 살려 filetype이 잡히게
  local cmd = vim.list_extend({ "scp", "-q" }, SSH_OPTS)
  vim.list_extend(cmd, { s.host .. ":" .. remote_path(s, rel), tmp })
  notify(s.host .. " 에서 가져오는 중...")
  vim.system(cmd, { text = true }, function(r)
    vim.schedule(function()
      if r.code ~= 0 then
        notify(s.host .. " 에서 가져오기 실패\n" .. vim.trim(r.stderr or ""), vim.log.levels.ERROR)
        return
      end
      cb(tmp)
    end)
  end)
end

local function fetch_remote(s, rel, cb)
  with_masters({ s.host }, function()
    fetch_remote_now(s, rel, cb)
  end)
end

-- 받아 온 임시 파일 내용으로 읽기 전용 scratch 버퍼 "deploy://host/rel"을 만든다.
-- - 실제 파일을 열지 않으므로 LSP(jdtls 등)가 원격 사본에 붙지 않는다.
-- - 이름에 "://"가 있어 cwd 기준 경로로 바뀌지 않는다(탐색기가 없는 디렉터리를 감시하려다 실패하던 문제).
-- - filetype은 두지 않고(FileType 자동명령·LSP 방지) treesitter/syntax로 강조만 켠다.
local function remote_buf(s, rel, tmp)
  local name = ("deploy://%s/%s"):format(s.host, rel)
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_get_name(b) == name then
      vim.api.nvim_buf_delete(b, { force = true })
    end
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.fn.readfile(tmp))
  os.remove(tmp)
  vim.api.nvim_buf_set_name(buf, name)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = false
  local ft = vim.filetype.match({ filename = rel, buf = buf })
  if ft then
    local lang = vim.treesitter.language.get_lang(ft) or ft
    if not pcall(vim.treesitter.start, buf, lang) then
      vim.bo[buf].syntax = ft
    end
  end
  return buf
end

local function pick_server(conf, prompt, rel, cb)
  if #conf.servers == 1 then
    return cb(conf.servers[1])
  end
  vim.ui.select(conf.servers, {
    prompt = prompt,
    format_item = function(s)
      return s.host .. "  " .. remote_path(s, rel)
    end,
  }, function(s)
    if s then
      cb(s)
    end
  end)
end

-- ── 업로드 ──────────────────────────────────────────────────────────────

-- paths: 로컬 경로 목록 (같은 프로젝트 안이어야 함). 모든 서버에 올린다.
function M.upload(paths)
  if #paths == 0 then
    return
  end
  paths = vim.tbl_map(normalize, paths)
  local conf = load(paths[1])
  if not conf then
    return
  end

  local targets, labels = {}, {}
  for _, p in ipairs(paths) do
    local rel = relpath(conf.root, p)
    if not rel then
      notify(p .. "\n는 배포 프로젝트(" .. conf.root .. ") 밖에 있습니다.", vim.log.levels.ERROR)
      return
    end
    if not vim.uv.fs_stat(p) then
      notify(p .. "\n파일이 없습니다.", vim.log.levels.ERROR)
      return
    end
    local is_dir = vim.fn.isdirectory(p) == 1
    local label = rel == "" and "./" or rel .. (is_dir and "/" or "")
    table.insert(labels, label)
    table.insert(targets, { path = p, rel = rel, is_dir = is_dir, label = label })
  end
  local what = summarize(labels, 3)

  local function upload_to(servers)
    local jobs = {}
    for _, t in ipairs(targets) do
      for _, s in ipairs(servers) do
        if t.is_dir then
          table.insert(jobs, upload_dir_job(s, t.path, t.rel, conf.exclude, t.label))
        else
          table.insert(jobs, upload_file_job(s, t.path, t.rel, t.label))
        end
      end
    end
    local hosts = table.concat(
      vim.tbl_map(function(s)
        return s.host
      end, servers),
      ", "
    )
    execute(jobs, { verb = "업로드", desc = what .. " → " .. hosts, confirm = false })
  end

  -- confirm = false면 묻지 않고 모든 서버로
  if not conf.confirm then
    return upload_to(conf.servers)
  end
  -- 확인 창에서 대상 서버를 고른다: 모든 서버 / 서버 하나씩 (Esc = 취소)
  local choices = {}
  if #conf.servers > 1 then
    table.insert(choices, { text = "모든 서버 (" .. conf.hosts .. ")", servers = conf.servers })
  end
  for _, s in ipairs(conf.servers) do
    table.insert(choices, { text = #conf.servers > 1 and s.host .. " 만" or s.host, servers = { s } })
  end
  vim.ui.select(choices, {
    prompt = "업로드: " .. what,
    format_item = function(c)
      return c.text
    end,
  }, function(c)
    if c then
      upload_to(c.servers)
    end
  end)
end

-- 현재 버퍼 파일을 (저장 후) 서버에 올린다. 대상 서버는 확인 창에서 고른다.
function M.upload_current()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" or vim.bo.buftype ~= "" then
    notify("파일 버퍼에서 실행하세요.", vim.log.levels.WARN)
    return
  end
  if vim.bo.modified then
    vim.cmd.write()
  end
  M.upload({ name })
end

-- ── diff ────────────────────────────────────────────────────────────────

-- 로컬 파일을 서버 s(없으면 선택)의 원격 파일과 나란히 diff 한다.
function M.diff(path, server)
  path = path or vim.api.nvim_buf_get_name(0)
  if path == "" or vim.fn.isdirectory(path) == 1 then
    notify("파일 버퍼에서 실행하세요.", vim.log.levels.WARN)
    return
  end
  path = normalize(path)
  local conf = load(path)
  if not conf then
    return
  end
  local rel = relpath(conf.root, path)
  if not rel then
    notify(path .. "\n는 배포 프로젝트 밖에 있습니다.", vim.log.levels.ERROR)
    return
  end
  local win = vim.api.nvim_get_current_win()

  local function open(s)
    fetch_remote(s, rel, function(tmp)
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_set_current_win(win)
      end
      local buf = remote_buf(s, rel, tmp)
      vim.cmd("rightbelow vsplit")
      vim.api.nvim_win_set_buf(0, buf)
      vim.cmd("diffthis")
      vim.api.nvim_win_call(win, function()
        vim.cmd("diffthis")
      end)
      -- 원격 쪽 창을 닫으면 로컬 창의 diff 모드도 끈다.
      vim.api.nvim_create_autocmd("BufWipeout", {
        buffer = buf,
        once = true,
        callback = function()
          vim.schedule(function()
            if vim.api.nvim_win_is_valid(win) then
              vim.api.nvim_win_call(win, function()
                vim.cmd("diffoff")
              end)
            end
          end)
        end,
      })
    end)
  end

  if server then
    return open(server)
  end
  pick_server(conf, "비교할 서버", rel, open)
end

-- ── 싱크 ────────────────────────────────────────────────────────────────

-- rsync --dry-run -i 출력에서 파일 단위 차이만 뽑는다. (디렉터리·심볼릭 링크 줄은 무시)
local function parse_dry_run(out)
  local ret = {}
  for line in vim.gsplit(out or "", "\n", { plain = true }) do
    local flag, path = line:match("^(%S+)%s+(.-)%s*$")
    if flag and path ~= "" and path:sub(-1) ~= "/" then
      if flag == "*deleting" then
        table.insert(ret, { status = "remote", rel = path })
      elseif flag:match("^[<>]f") then
        table.insert(ret, { status = flag:match("^.f%+") and "local" or "changed", rel = path })
      end
    end
  end
  return ret
end

-- picker 미리보기: 원격 → 로컬 방향의 unified diff
local function preview_diff(ctx)
  local item = ctx.item
  local rp = remote_path(item.server, item.rel)
  local left = item.status == "local" and "(원격에 없음)" or (item.host .. ":" .. item.rel)
  local right = item.status == "remote" and "(로컬에 없음)" or ("local:" .. item.rel)
  local right_file = item.status == "remote" and "/dev/null" or item.file
  local script
  if item.status == "local" then
    script = 'diff -u --label "$3" --label "$4" /dev/null "$5"'
  else
    script = SSH .. ' "$1" "$2" | diff -u --label "$3" --label "$4" - "$5"'
  end
  local cmd =
    { "sh", "-c", "{ " .. script .. "; } 2>&1; exit 0", "sh", item.host, "cat -- " .. shq(rp), left, right, right_file }
  require("snacks.picker.preview").cmd(cmd, ctx, { ft = "diff" })
end

-- 싱크 목록에서 <CR>: 변경 → 좌우 diff, 로컬만 → 로컬 파일, 원격만 → 원격 파일(읽기 전용)
local function open_item(item)
  if item.status == "changed" then
    vim.cmd.edit(vim.fn.fnameescape(item.file))
    M.diff(item.file, item.server)
  elseif item.status == "local" then
    vim.cmd.edit(vim.fn.fnameescape(item.file))
  else
    fetch_remote(item.server, item.rel, function(tmp)
      vim.api.nvim_win_set_buf(0, remote_buf(item.server, item.rel, tmp))
    end)
  end
end

local show_sync -- forward declaration

-- 싱크 목록에서 고른 항목을 각 항목의 서버로 업로드/다운로드한다.
local function transfer(picker, conf, dir, items, direction)
  local jobs, labels, skipped, seen = {}, {}, {}, {}
  for _, it in ipairs(picker:selected({ fallback = true })) do
    local label = it.host .. ":" .. it.rel
    if direction == "upload" then
      if it.status == "remote" then
        table.insert(skipped, label .. " (로컬에 없음)")
      else
        table.insert(jobs, upload_file_job(it.server, it.file, it.rel, it.rel))
        table.insert(labels, label)
      end
    else
      local local_path = conf.root .. "/" .. it.rel
      if it.status == "local" then
        table.insert(skipped, label .. " (원격에 없음)")
      elseif seen[it.rel] then
        table.insert(skipped, label .. " (같은 파일을 " .. seen[it.rel] .. " 에서 이미 받음)")
      else
        seen[it.rel] = it.host
        table.insert(jobs, download_file_job(it.server, it.rel, local_path, it.rel))
        table.insert(labels, label)
      end
    end
  end
  if #skipped > 0 then
    notify("건너뜀:\n" .. table.concat(skipped, "\n"), vim.log.levels.WARN)
  end
  if #jobs == 0 then
    return
  end

  picker:close()
  local verb = direction == "upload" and "업로드" or "다운로드"
  execute(jobs, {
    verb = verb,
    desc = summarize(labels, 3),
    confirm = conf.confirm,
    on_done = function()
      if direction == "download" then
        vim.cmd.checktime() -- 열려 있는 버퍼 다시 읽기
      end
      M.sync(dir) -- 남은 차이로 목록 갱신
    end,
    on_cancel = function()
      show_sync(conf, dir, items)
    end,
  })
end

show_sync = function(conf, dir, items)
  local host_w = 0
  for _, s in ipairs(conf.servers) do
    host_w = math.max(host_w, vim.fn.strdisplaywidth(s.host))
  end
  local label = relpath(conf.root, dir)
  label = label == "" and vim.fs.basename(conf.root) or label

  Snacks.picker.pick({
    source = "deploy_sync",
    title = ("Sync %s  ·  <CR> diff · <Tab> 선택 · Esc 후 u 업로드 / d 다운로드"):format(label),
    items = items,
    format = function(item)
      local st = STATUS[item.status]
      return {
        { pad(item.host, host_w + 2), "Special" },
        { pad(st.label, 8), st.hl },
        { item.rel },
      }
    end,
    preview = preview_diff,
    confirm = function(picker, item)
      picker:close()
      if item then
        open_item(item)
      end
    end,
    actions = {
      sync_upload = function(picker)
        transfer(picker, conf, dir, items, "upload")
      end,
      sync_download = function(picker)
        transfer(picker, conf, dir, items, "download")
      end,
    },
    win = {
      input = {
        keys = {
          ["u"] = { "sync_upload", mode = "n" },
          ["d"] = { "sync_download", mode = "n" },
        },
      },
      list = {
        keys = {
          ["u"] = "sync_upload",
          ["d"] = "sync_download",
        },
      },
    },
  })
end

-- dir(기본: 프로젝트 루트)를 모든 서버와 비교해 차이 목록을 띄운다.
function M.sync(dir)
  local conf = load(dir or current_path())
  if not conf then
    return
  end
  dir = dir and normalize(dir) or conf.root
  if vim.fn.isdirectory(dir) == 0 then
    dir = vim.fs.dirname(dir)
  end
  local rel = relpath(conf.root, dir)
  if not rel then
    notify(dir .. "\n는 배포 프로젝트 밖에 있습니다.", vim.log.levels.ERROR)
    return
  end

  local jobs = {}
  for _, s in ipairs(conf.servers) do
    -- --dry-run: 실제로는 아무것도 보내거나 지우지 않는다. --delete는 "원격에만 있는 파일"을 목록에 띄우기 위함.
    local cmd = { "rsync", "--dry-run", "-rlzi", "--checksum", "--delete", "-e", SSH }
    for _, e in ipairs(conf.exclude) do
      vim.list_extend(cmd, { "--exclude", e })
    end
    vim.list_extend(cmd, { dir .. "/", s.host .. ":" .. remote_path(s, rel) .. "/" })
    table.insert(jobs, { cmd = cmd, host = s.host, server = s })
  end

  with_masters(hosts_of(jobs), function()
    notify(("비교 중... %s ↔ %s"):format(rel == "" and "./" or rel .. "/", conf.hosts))
    run_all(jobs, function()
      local items, errors = {}, {}
      for _, j in ipairs(jobs) do
        if j.result.code ~= 0 then
          table.insert(errors, ("✗ %s\n  %s"):format(j.host, vim.trim(j.result.stderr or "")))
        else
          for _, d in ipairs(parse_dry_run(j.result.stdout)) do
            local r = rel == "" and d.rel or rel .. "/" .. d.rel
            table.insert(items, {
              text = j.host .. " " .. STATUS[d.status].label .. " " .. r,
              host = j.host,
              server = j.server,
              status = d.status,
              rel = r,
              file = d.status ~= "remote" and conf.root .. "/" .. r or nil,
            })
          end
        end
      end
      if #errors > 0 then
        notify("비교 실패\n" .. table.concat(errors, "\n"), vim.log.levels.ERROR)
      end
      if #items == 0 then
        if #errors == 0 then
          notify("✓ 차이 없음: " .. conf.hosts)
        end
        return
      end
      -- 같은 파일의 서버별 항목이 붙어 나오게 경로 → 서버 순으로 정렬
      table.sort(items, function(a, b)
        if a.rel ~= b.rel then
          return a.rel < b.rel
        end
        return a.host < b.host
      end)
      show_sync(conf, dir, items)
    end)
  end)
end

-- ── 설정·명령어 ──────────────────────────────────────────────────────────

-- 현재 프로젝트의 배포 설정을 연다. 없으면 전역 파일에 이 프로젝트 항목(템플릿)을 추가한다.
function M.init()
  local root, _, file = find_config(normalize(current_path()))
  if file and file ~= GLOBAL_CONFIG then
    return vim.cmd.edit(vim.fn.fnameescape(file)) -- 프로젝트 안 .nvim/deploy.lua (예전 방식)
  end

  local key = vim.fn.fnamemodify(root or LazyVim.root.git(), ":~")
  if not vim.uv.fs_stat(GLOBAL_CONFIG) then
    vim.fn.mkdir(vim.fs.dirname(GLOBAL_CONFIG), "p")
    vim.fn.writefile(vim.split(GLOBAL_HEADER, "\n"), GLOBAL_CONFIG)
  end
  local lines = vim.fn.readfile(GLOBAL_CONFIG)
  if not root then
    local close
    for i = #lines, 1, -1 do
      if lines[i]:match("^}%s*$") then
        close = i
        break
      end
    end
    if close then
      for i, l in ipairs(entry_template(key)) do
        table.insert(lines, close + i - 1, l)
      end
      vim.fn.writefile(lines, GLOBAL_CONFIG)
    else
      notify(
        "전역 설정 끝의 `}` 를 찾지 못해 항목을 추가하지 않았습니다. 직접 추가하세요.",
        vim.log.levels.WARN
      )
    end
  end

  vim.cmd.edit(vim.fn.fnameescape(GLOBAL_CONFIG))
  vim.cmd.checktime()
  -- 이 프로젝트 항목으로 커서 이동
  for i, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    if l:find(("[%q]"):format(key), 1, true) then
      vim.api.nvim_win_set_cursor(0, { i, 0 })
      break
    end
  end
end

function M.setup()
  vim.api.nvim_create_user_command("DeployUpload", function(o)
    if #o.fargs == 0 then
      return M.upload_current()
    end
    M.upload(vim.tbl_map(vim.fn.expand, o.fargs))
  end, { nargs = "*", complete = "file", desc = "모든 서버에 업로드 (인자 없으면 현재 파일)" })
  vim.api.nvim_create_user_command("DeployDiff", function(o)
    M.diff(o.args ~= "" and vim.fn.expand(o.args) or nil)
  end, { nargs = "?", complete = "file", desc = "원격 파일과 diff" })
  vim.api.nvim_create_user_command("DeploySync", function(o)
    M.sync(o.args ~= "" and vim.fn.expand(o.args) or nil)
  end, {
    nargs = "?",
    complete = "dir",
    desc = "서버들과 비교해 차이 목록 (인자 없으면 프로젝트 전체)",
  })
  vim.api.nvim_create_user_command("DeployInit", M.init, { desc = "배포 설정 만들기/열기" })
  vim.api.nvim_create_user_command(
    "DeployDisconnect",
    M.disconnect,
    { desc = "서버 연결(비밀번호 세션) 닫기" }
  )
end

return M
