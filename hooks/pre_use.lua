--- PreUse is optional. Return nil to leave version matching to vfox.
--- The requested version may be a prefix or not installed, so
--- ctx.installedSdks[ctx.version] may be nil.
--- @param ctx table Context information
function PLUGIN:PreUse(ctx)
    return nil
end
