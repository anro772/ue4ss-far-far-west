-- ProcessLocalScriptFunction for UE 5.8 (Far Far West - Frostburn update)
--
-- UE4SS normally finds this by taking the 3rd CALL inside UObject::ProcessInternal.
-- In UE 5.8 the compiler turned the ProcessLocalScriptFunction call into a tail
-- JMP, so the 3rd CALL is an unrelated helper. Hooking that helper made the
-- Lua script hook receive a garbage FFrame and crash right after "Event loop start".
--
-- This anchors on the tail of ProcessInternal:
--   test r14b, 2 ; je ?? ; mov r8, rdi ; mov rdx, rsi ; mov rcx, rbx ;
--   add rsp, 0x30 ; pop r14 ; pop rdi ; pop rsi ; pop rbp ; pop rbx ; jmp ProcessLocalScriptFunction
function Register()
    return "41 F6 C6 02 74 ?? 4C 8B C7 48 8B D6 48 8B CB 48 83 C4 30 41 5E 5F 5E 5D 5B E9"
end

function OnMatchFound(MatchAddress)
    -- The E9 (jmp rel32) opcode is at +0x19, its rel32 at +0x1A, next instruction at +0x1E
    local jmpInstr = MatchAddress + 0x19
    local nextInstr = jmpInstr + 5
    return nextInstr + DerefToInt32(jmpInstr + 1)
end
