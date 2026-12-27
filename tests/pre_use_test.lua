-- Set PLUGIN.name in metadata.lua to a valid plugin name, then run vfox plugin test .
local test = require("vfox.test")
local plugin = test.load()

local sdk = { name = "demo", version = "1.0.0", path = "sdk" }
local installed = { ["1.0.0"] = sdk }
assert(plugin:PreUse({ version = "1.0.0", installedSdks = installed }) == nil)
assert(plugin:PreUse({ version = "1", installedSdks = installed }) == nil)
assert(plugin:PreUse({ version = "2.0.0", installedSdks = {} }) == nil)
