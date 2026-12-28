-- Lua port of tests/vyrn/len_first_mm_cs.vyrn for scripts/lua_crosscheck.ps1 (1.6.143).
-- `let`/`def`/`yield` rewritten so Lua 5.5 can run the same cases.
-- @compile-safe
-- 1.6.141: __len is the first metamethod used in the program. libvyrnrt
-- used to leave #t as the table when ensure_stack reallocated during the
-- TM call and OP_LEN wrote the result through a stale stack pointer.

function len99(t)
    return 99
end
local L = {}
L.__len = len99
local lt = setmetatable({10, 20, 30}, L)
print("len-first", #lt)
print("len-again", #lt)
print("rl", rawlen(lt), #lt)
print("ok")
