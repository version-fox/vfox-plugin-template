local test = require("vfox.test")
local plugin = test.load()

local function check(platform, env, mise, asdf)
    RUNTIME.osType = platform
    os.getenv = function(name)
        return env[name]
    end

    -- Model a single version in each directory without running dir or ls.
    local scanned = {}
    io.popen = function(command)
        table.insert(scanned, command:match('"([^"]+)"'))
        return {
            lines = function()
                return ("1.2.3"):gmatch("%S+")
            end,
            close = function() end,
        }
    end
    local sep = platform == "windows" and "\\" or "/"
    local binary = platform == "windows" and "\\bin\\mytool.exe" or "/bin/mytool"
    io.open = function(path)
        if (mise and path == mise .. sep .. "1.2.3" .. binary) or (asdf and path == asdf .. "/1.2.3" .. binary) then
            return { close = function() end }
        end
    end

    local found = plugin:Detect({})
    local count = (mise and 1 or 0) + (asdf and 1 or 0)
    assert(#scanned == count, platform .. ": unexpected probes: " .. table.concat(scanned, ", "))
    if mise then
        assert(scanned[1] == mise, "expected " .. mise .. ", got " .. scanned[1])
    end
    assert(#found == count, platform .. ": expected " .. count .. " installs, got " .. #found)
    if mise then
        assert(found[1].path == mise .. sep .. "1.2.3")
        assert(found[1].version == "1.2.3")
        assert(found[1].note == "installed by mise")
    end
    if asdf then
        assert(scanned[count] == asdf)
        assert(found[count].path == asdf .. "/1.2.3")
        assert(found[count].note == "installed by asdf")
    end
end

check(
    "windows",
    { USERPROFILE = "C:\\User", LOCALAPPDATA = "C:\\Local Data" },
    "C:\\Local Data\\mise\\installs\\mytool",
    "C:\\User/.asdf/installs/mytool"
)
check("windows", { LOCALAPPDATA = "C:\\Local" }, "C:\\Local\\mise\\installs\\mytool")
check("windows", {
    MISE_DATA_DIR = "D:\\custom",
    XDG_DATA_HOME = "D:\\data",
    LOCALAPPDATA = "C:\\Local",
}, "D:\\custom\\installs\\mytool")
check("windows", {
    MISE_DATA_DIR = "",
    XDG_DATA_HOME = "D:\\data",
    LOCALAPPDATA = "C:\\Local",
}, "D:\\data\\mise\\installs\\mytool")
check("windows", { LOCALAPPDATA = "", USERPROFILE = "C:\\User" }, nil, "C:\\User/.asdf/installs/mytool")
check("linux", { MISE_DATA_DIR = "/custom", XDG_DATA_HOME = "/data" }, "/custom/installs/mytool")
check("darwin", { XDG_DATA_HOME = "/data" }, "/data/mise/installs/mytool")
check("linux", { HOME = "/home/dev" }, "/home/dev/.local/share/mise/installs/mytool", "/home/dev/.asdf/installs/mytool")
check(
    "darwin",
    { MISE_DATA_DIR = "", XDG_DATA_HOME = "", HOME = "/Users/dev" },
    "/Users/dev/.local/share/mise/installs/mytool",
    "/Users/dev/.asdf/installs/mytool"
)
check(
    "windows",
    { MISE_DATA_DIR = "", XDG_DATA_HOME = "", LOCALAPPDATA = "C:\\Local" },
    "C:\\Local\\mise\\installs\\mytool"
)
check("linux", {})

-- These values reach the plugin literally, without shell expansion.
check(
    "linux",
    { HOME = "/home/dev", MISE_DATA_DIR = "~/md" },
    "/home/dev/md/installs/mytool",
    "/home/dev/.asdf/installs/mytool"
)
check(
    "linux",
    { HOME = "/home/dev", MISE_DATA_DIR = "", XDG_DATA_HOME = "~/.local/share" },
    "/home/dev/.local/share/mise/installs/mytool",
    "/home/dev/.asdf/installs/mytool"
)
check(
    "windows",
    { USERPROFILE = "C:\\User", MISE_DATA_DIR = "~/tools/md" },
    "C:\\User\\tools\\md\\installs\\mytool",
    "C:\\User/.asdf/installs/mytool"
)
check(
    "windows",
    { HOME = "D:\\other", USERPROFILE = "C:\\User", MISE_DATA_DIR = "~/md" },
    "C:\\User\\md\\installs\\mytool",
    "D:\\other/.asdf/installs/mytool"
)
check("linux", { MISE_DATA_DIR = "~/md" }, "~/md/installs/mytool")
