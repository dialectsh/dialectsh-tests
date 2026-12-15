-- SPDX-License-Identifier: MIT
-- jq's own test files (jq 1.8 tests/*.test, MIT: see COPYING here) run on dialectsh's jq engine, the way jq's
-- src/jq_test.c runs them: program, input and expected outputs, compared with jq's equality; %%FAIL blocks must not
-- compile (and, without IGNORE MSG, give that message). Run by t/jq/jqtest.sh as `dsh --dialect lua`.
-- JQTEST_FILE: the test file; JQTEST_V=1 prints each failure.
local jq = R.need("jq")
local path = os.getenv("JQTEST_FILE")
local verbose = os.getenv("JQTEST_V") == "1"
local f = assert(io.open(path, "rb"))
local lines = {}
for l in f:lines() do lines[#lines + 1] = l end
f:close()
local i, tests, passed, unsupported = 1, 0, 0, 0
local function skipline(l) return l == nil or l:match("^%s*$") or l:match("^%s*#") end
local function say(...) if verbose then print(...) end end
local function parse(s)
  local ok, v = pcall(jq.parse_json, s)
  if ok then return v end
end
local function errtext(e)
  if type(e) ~= "table" then return tostring(e) end
  if e.compile_errors then return table.concat(e.compile_errors, "\n") end
  if e.unsupported then unsupported = unsupported + 1 return "unsupported: " .. e.unsupported end
  return jq.errmsg(e)
end
local function skipblock() while i <= #lines and not skipline(lines[i]) do i = i + 1 end end
local ctx = { err = function() end, next_input = function() return nil end }
while i <= #lines do
  local l = lines[i]
  if skipline(l) then i = i + 1
  elseif l:match("^%%%%FAIL") then
    local check = not l:match("IGNORE MSG")
    i = i + 1
    local prog = lines[i]; i = i + 1
    tests = tests + 1
    local ok, e = pcall(jq.compile, prog)
    if ok then say("*** compiled, but should fail at line " .. (i - 1) .. ": " .. prog); skipblock()
    else
      local msg = errtext(e) .. "\njq: " .. (e.compile_errors and #e.compile_errors or 1) .. " compile error"
      local good = true
      local at = 1
      while i <= #lines and not skipline(lines[i]) do
        if check and good then
          local want = lines[i]
          if msg:sub(at, at + #want - 1) ~= want then
            good = false
            say("*** failed with '" .. (msg:sub(at):match("^[^\n]*")) .. "', expected '" .. want .. "' at line " .. i .. ": " .. prog)
          end
          at = at + #want
          if msg:sub(at, at) == "\n" then at = at + 1 end
        end
        i = i + 1
      end
      if good then passed = passed + 1 end
    end
  else
    local prog = l; i = i + 1
    if os.getenv("JQTEST_TRACE") then io.stderr:write((i - 1) .. ": " .. prog .. "\n") end
    tests = tests + 1
    local ok, prog_c = pcall(jq.compile, prog)
    if not ok then
      say("*** failed to compile at line " .. (i - 1) .. ": " .. prog .. "\n    " .. errtext(prog_c):gsub("\n", "\n    "))
      i = i + 1; skipblock()
    else
      local input = parse(lines[i] or ""); i = i + 1
      local outs, ok2, e = {}, nil, nil
      if input == nil then say("*** bad input at line " .. (i - 1)); skipblock()
      else
        ok2, e = pcall(jq.exec, prog_c, input, function(v) outs[#outs + 1] = v end, ctx)
        local pass, k = true, 0
        while i <= #lines and not skipline(lines[i]) do
          k = k + 1
          local want = parse(lines[i])
          if pass then
            if outs[k] == nil then
              pass = false
              say("*** insufficient results at line " .. i .. ": " .. prog .. (ok2 and "" or " (error: " .. errtext(e) .. ")"))
            elseif want == nil or not jq.equal(want, outs[k]) then
              pass = false
              say("*** expected " .. lines[i] .. ", got " .. jq.dump(outs[k], { indent = 0 }) .. " at line " .. i .. ": " .. prog)
            end
          end
          i = i + 1
        end
        if pass and outs[k + 1] ~= nil then
          pass = false
          say("*** superfluous result " .. jq.dump(outs[k + 1], { indent = 0 }) .. " at line " .. (i - 1) .. ": " .. prog)
        end
        if pass then passed = passed + 1 end
      end
    end
  end
end
print(string.format("%s: %d of %d tests passed (%d unsupported)", path:match("[^/]*$"), passed, tests, unsupported))
