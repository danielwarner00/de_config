-- all paths stated in this file are relative to the directory that contains it
-- all commands will run in the directory containing this file

return {
    targets = {
        target_name = { -- name of target, used as a key in other places
            debug_type = "lldb", -- (string) debugger to use, can be lldb or gdb or others supported in init.lua
            program = "<path>", -- (string) path to the executable to launch
            -- build = { "<build command>", "<build argument>" }, -- (string[]?) build command for this target
        },
    },
    -- configuration used for debugging
    debug = {
        target = "<target_name>", -- (string) target to debug
        -- args = {}, -- (string[]?) list of arguments to pass to the program
        -- cwd = "", -- (string?) directory to cd into before running
    },
}
