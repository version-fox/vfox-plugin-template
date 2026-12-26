--- PreUse is optional. Return nil to leave version matching to vfox.
--- If you customize this hook, ctx.installedSdks[ctx.version] may be nil:
--- vfox exec can call PreUse before installing the requested version.
--- @param ctx table Context information
function PLUGIN:PreUse(ctx)
    return nil
end
