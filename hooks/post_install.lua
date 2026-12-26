--- Extension point, called after PreInstall, can perform additional operations,
--- such as file operations for the SDK installation directory or compile source code
--- Currently can be left unimplemented!
function PLUGIN:PostInstall(ctx)
    --- ctx.rootPath SDK installation directory
    local rootPath = ctx.rootPath
    local sdkInfo = ctx.sdkInfo["sdk-name"]
    local path = sdkInfo.path
    --- The version, or the name of the copy for `vfox install --as`
    local version = sdkInfo.version
    local name = sdkInfo.name
    --- The `note` returned by PreInstall, unchanged [optional]
    local note = sdkInfo.note
end
