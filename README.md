# vfox-plugin-template

A [vfox plugin](https://vfox.dev/plugins/create/howto.html) template with shared
validation and publishing workflows.

## Usage

1. [Generate a repository](https://github.com/version-fox/vfox-plugin-template/generate)
   from this template.
2. Configure the plugin name, homepage, description and other fields in
   [metadata.lua](metadata.lua). Set `PLUGIN.manifestUrl` to your own repository's
   `releases/download/manifest/manifest.json` address, or remove it if your plugin
   will be distributed through the global registry.
3. Implement the hooks using the [plugin development guide](https://vfox.dev/plugins/create/howto.html).

Keep runtime resources under `lib/`. Shared checks validate metadata, required hook
files and Lua syntax and build the same package used for publishing. They do not
run lifecycle hooks or install SDKs. See the [package contract](https://github.com/version-fox/plugin-manifest-action#插件包与检查范围).

## Lua checks and formatting

Use [StyLua 2.5.2](https://github.com/JohnnyMorganz/StyLua/releases/tag/v2.5.2)
with the included `stylua.toml` configuration:

```shell
stylua .
stylua --check .
```

The shared PR check validates metadata, required hooks and Lua 5.1 syntax.
Repositories with `stylua.toml` also receive a read-only format check after the
shared tool release containing that check is published. Existing plugins can opt
in by adding this configuration and formatting their Lua files together.
Plugin behavior tests remain separate from syntax and style checks.

## Publish a plugin

Merge your changes into the default branch, then open **Actions → Plugin → Run
workflow**. Select the default branch and enter a stable version such as `0.1.0`,
without `v`. The workflow updates `PLUGIN.version`, commits the change, creates the
tag, packages the plugin and publishes its Release and manifest.

You can also use GitHub CLI:

```bash
gh workflow run publish.yaml --repo OWNER/REPOSITORY --ref main -f version=0.1.0
```

Version-tag pushes remain supported if `metadata.lua` already contains the matching
version. Pull requests only run checks; their titles do not publish releases.
Prerelease version strings are not supported by this initial stable-release flow.

If publication fails, use **Re-run failed jobs** on the original run. Existing
version assets are verified rather than overwritten.

## Releasing this template

This repository's own releases use the same **Plugin** workflow as a generated
plugin, but the package they publish is the template itself. Maintainers with
permission to dispatch Actions workflows and create releases can run
**Actions → Plugin → Run workflow** against `main`. Enter the stable version
without `v`, such as `0.0.4`.

Before running the workflow:

1. Merge the intended changes and confirm the pull-request checks are green on
   `main`.
2. Review the changes since the previous release and choose the next stable
   version. Do not manually edit `PLUGIN.version` for a workflow-dispatched
   release; the release job creates the `Release vX.Y.Z` commit.
3. Confirm that the repository rules allow the GitHub Actions bot used by the
   reusable release workflow to push the version commit and `vX.Y.Z` tag and to
   create the release. If branch protection or tag rules block that push, fix
   the rules first rather than creating a competing manual tag.

After the run succeeds:

1. Check that the `Release vX.Y.Z` commit is on `main`, `PLUGIN.version` matches
   `X.Y.Z`, and the `vX.Y.Z` tag points to that release commit.
2. Open the GitHub Release for `vX.Y.Z` and verify that it contains both the
   plugin ZIP (`vfox-plugin-template-X.Y.Z.zip`) and `manifest.json`.
3. Check the separate [`manifest` release](https://github.com/version-fox/vfox-plugin-template/releases/tag/manifest)
   and its `manifest.json` asset so existing manifest consumers receive the new
   version.
4. Confirm that the release and manifest URLs are reachable. If a publication
   step fails, use **Re-run failed jobs** on the original run; existing version
   assets are verified rather than overwritten.

The pull request template is for ordinary changes, not a release checklist.
There is no `CHANGELOG.md`; GitHub's generated release notes summarize each
release.

## Shared workflow updates

The caller in [.github/workflows/publish.yaml](.github/workflows/publish.yaml)
references `version-fox/plugin-manifest-action` at `@v1`. Compatible release-tool
updates apply on the next workflow run. Updating that shared tool does not publish
this plugin. No Dependabot configuration or extra release token is required for
this workflow; repository rules must allow its bot to push version commits/tags.

The shared `v1` tag must exist before this caller is enabled. See the
[shared release workflow documentation](https://github.com/version-fox/plugin-manifest-action)
for first-rollout instructions, validation boundaries and failure recovery.
