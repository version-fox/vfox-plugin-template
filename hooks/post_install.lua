--- Extension point, called after PreInstall, can perform additional operations,
--- such as file operations for the SDK installation directory or compile source code
--- Currently can be left unimplemented!
function PLUGIN:PostInstall(ctx)
    --- ctx.rootPath SDK installation directory
    local rootPath = ctx.rootPath
    local sdkInfo = ctx.sdkInfo["sdk-name"]
    local path = sdkInfo.path
    --- Installed name: the resolved release, or the copy name from --as
    local version = sdkInfo.version
    local name = sdkInfo.name
    --- Resolved release, when PreInstall returns it as note
    local resolvedVersion = sdkInfo.note
end
