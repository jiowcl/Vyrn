-- Lua port of tests/vyrn/rawlen_pairs_cs.vyrn for scripts/lua_crosscheck.ps1 (1.6.143).
-- `let`/`def`/`yield` rewritten so Lua 5.5 can run the same cases.
-- @compile-safe
-- 1.6.140: rawlen, pairs() __pairs, ipairs __index, and __name in type
-- errors. Cases follow Lua 5.4 (lbaselib.c luaB_rawlen / luaB_pairs /
-- ipairs_aux uses lua_geti; luaT_objtypename reads raw mt.__name).
-- --strict does not type-check metamethod dispatch. next() stays raw.
-- pairs() on a non-table still errors at the call (table expected).

-- rawlen: table border, string bytes, no __len
print("rl-arr", rawlen({1, 2, 3, 4}))
print("rl-str", rawlen("hi"))
print("rl-empty", rawlen({}), rawlen(""))
print("rl-hash", rawlen({a = 1}))
print("rl-hashlen", #{a = 1})

function len99(t)
    return 99
end
local L = {}
L.__len = len99
local lt = setmetatable({10, 20, 30}, L)

function try_rl()
    return rawlen(1)
end
local rok, rerr = pcall(try_rl)
print("rl-err", rok, not (string.find(rerr, "table or string expected") == nil))

-- default pairs / ipairs, no metatable (fast path)
local acc = 0
local n = 0
for k, v in pairs({a = 1, b = 2}) do
    acc = acc + v
    n = n + 1
end
print("pairs-plain", n, acc)

n = 0
acc = 0
for i, v in ipairs({10, 20, 30}) do
    n = n + 1
    acc = acc + v
end
print("ipairs-plain", n, acc)

-- __pairs: custom iterator, pad missing returns to 3, non-function errors
function piter(t, k)
    if k == nil then
        return "a", t.a
    end
    if k == "a" then
        return "b", t.b
    end
    return nil
end

function ppairs(t)
    return piter, t, nil
end

local P = {}
P.__pairs = ppairs
local pt = setmetatable({a = 1, b = 2, hidden = 9}, P)
n = 0
acc = 0
local keys = ""
for k, v in pairs(pt) do
    keys = keys .. k
    n = n + 1
    acc = acc + v
end
print("pairs-mm", keys, n, acc)

function one_ret(t)
    return piter
end
local One = {}
One.__pairs = one_ret
local ot = setmetatable({}, One)
local f, a, s = pairs(ot)
print("pairs-pad", type(f), type(a), type(s))

local Bad = {}
Bad.__pairs = 1
local badt = setmetatable({}, Bad)
function try_pairs()
    return pairs(badt)
end
local pok, perr = pcall(try_pairs)
print("pairs-bad", pok, not (string.find(perr, "attempt to call") == nil))

-- ipairs factory + for-in: respect __index (Lua 5.4, no __ipairs)
function idx_fn(t, k)
    if type(k) == "number" and k <= 3 then
        return k * 10
    end
    return nil
end
local I = {}
I.__index = idx_fn
local it = setmetatable({}, I)
print("idx-get", it[1], it[4] == nil)

n = 0
acc = 0
for i, v in ipairs(it) do
    n = n + 1
    acc = acc + v
end
print("ipairs-for", n, acc)

function walk_ipairs(t)
    local iter, state, ctrl = ipairs(t)
    local wn = 0
    local wacc = 0
    while true do
        local wi, wv = iter(state, ctrl)
        if wi == nil then
            break
        end
        ctrl = wi
        wn = wn + 1
        wacc = wacc + wv
    end
    return wn, wacc
end
local wn, wacc = walk_ipairs(it)
print("ipairs-iter", wn, wacc)

-- hole filled by __index, then a terminating miss
local hole = {10}
local Hole = {}
function hole_idx(t, k)
    if k == 2 then
        return 20
    end
    return nil
end
Hole.__index = hole_idx
hole = setmetatable(hole, Hole)
n = 0
acc = 0
for i, v in ipairs(hole) do
    n = n + 1
    acc = acc + v
end
print("ipairs-hole", n, acc)

-- __name in type-error messages (display only; type() unchanged)
local N = {}
N.__name = "Vec"
local nv = setmetatable({}, N)
print("name-type", type(nv))
function try_add()
    return nv + 1
end
local aok, aerr = pcall(try_add)
print("name-add", aok, not (string.find(aerr, "Vec") == nil))
function try_concat()
    return nv .. "z"
end
local cok, cerr = pcall(try_concat)
print("name-cat", cok, not (string.find(cerr, "Vec") == nil))

-- Printed after other metamethod uses: a short program whose first
-- metamethod call is __len can print the table on libvyrnrt (pre-existing
-- 1.6.139 quirk; metamethods_cs also exercises __eq / __lt first).
print("rl-vs-len", rawlen(lt), #lt)
print("ok")
