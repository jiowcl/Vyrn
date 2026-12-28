-- Lua port of tests/vyrn/coroutine_wrap_raise_cs.vyrn for scripts/lua_crosscheck.ps1 (1.6.143).
-- `let`/`def`/`yield` rewritten so Lua 5.5 can run the same cases.
-- @compile-safe
-- vyrn: 12
-- 1.6.142: coroutine.wrap matches Lua 5.4 (payload only; errors re-raised).

function add(a, b)
  return a + b
end
local wsum = coroutine.wrap(add)
print("sum", wsum(10, 20))
local wcnt = coroutine.wrap(add)
print("count", select("#", wcnt(1, 2)))

function gen()
  coroutine.yield(1, "a")
  return 2, "b"
end
local g = coroutine.wrap(gen)
print("y1", g())
print("y2", g())
local okd, ed = pcall(g)
print("dead", okd, ed)

function boom()
  error("co blew up", 0)
end
local b = coroutine.wrap(boom)
local okb, eb = pcall(b)
print("err", okb, eb)

function silent()
end
local z = coroutine.wrap(silent)
print("zero", select("#", z()))
print("ok")
