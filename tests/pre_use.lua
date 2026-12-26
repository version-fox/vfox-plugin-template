-- Run from the template root with: lua tests/pre_use.lua
PLUGIN = {}
dofile("hooks/pre_use.lua")

-- vfox matches installed versions and can call PreUse before installing one.
local sdk = { name = "demo", version = "1.0.0", path = "sdk" }
assert(PLUGIN:PreUse({ version = "1.0.0", installedSdks = { ["1.0.0"] = sdk } }) == nil)
assert(PLUGIN:PreUse({ version = "2.0.0", installedSdks = {} }) == nil)
