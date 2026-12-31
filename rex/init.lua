-- alt+숫자: n번째 프로젝트(세션)로 이동. 순서는 `rex ls` 와 같다.
rex.action{
  name = "goto_project",
  title = "Go to Project",
  args = { index = "number" },
  run = function(ctx, args)
    local result, err = rex.call("session.list")
    if err ~= nil then error(err, 0) end
    local session = (result.sessions or {})[args.index]
    if session then
      rex.client.queue("session.select", { session_id = session.session_id })
    end
  end,
}

for i = 1, 9 do
  rex.bind("alt+[Digit" .. i .. "]", "goto_project", { index = i })
end
