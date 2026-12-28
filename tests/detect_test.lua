local test = require("vfox.test")
local program_files = "C:\\Program Files"
local root = program_files .. "\\MyTool"

-- Model the Windows layout without depending on the host filesystem.
io.open = function(path)
    if path == root .. "\\bin\\mytool.exe" then
        return { close = function() end }
    end
    if path == root .. "/VERSION" then
        return {
            read = function()
                return "1.2.3"
            end,
            close = function() end,
        }
    end
end

local plugin = test.load({ os = "windows", env = { ProgramFiles = program_files } })
local found = plugin:Detect({})
assert(#found == 1)
assert(found[1].version == "1.2.3")
assert(found[1].path == root, "expected the SDK root, got " .. found[1].path)
