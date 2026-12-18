# Publishing commands by registry

Publish from CI, not a laptop. Details change: always check the official docs linked in each section.

## npm

```bash
npm publish --provenance --access public
```

`--provenance` needs a CI provider that supports it and `id-token: write` permission. Docs: https://docs.npmjs.com/generating-provenance-statements

## PyPI

Use trusted publishing with the `pypa/gh-action-pypi-publish` action: no stored token. Configure the trusted publisher on PyPI, then run the action in a job with `id-token: write`. Docs: https://docs.pypi.org/trusted-publishers/

## NuGet

```bash
dotnet pack -c Release
dotnet nuget push <package>.nupkg --source https://api.nuget.org/v3/index.json --api-key <key-from-ci-secret>
```

Keep the key in the CI secret store. Docs: https://learn.microsoft.com/en-us/nuget/nuget-org/publish-a-package

## Dart and Flutter (pub.dev)

`dart pub publish`; automated publishing from GitHub Actions is documented at https://dart.dev/tools/pub/automated-publishing

## MCP Registry

Describe the server in `server.json`, then publish with `mcp-publisher`. Docs: https://github.com/modelcontextprotocol/registry

## GitHub release

```bash
git tag vX.Y.Z && git push origin vX.Y.Z
gh release create vX.Y.Z --generate-notes
```

Docs: https://cli.github.com/manual/gh_release_create

## Verify after publishing

Install the released version in an empty temp directory with the registry's normal install command, run the package's entry point or import it, and check the version matches the tag.
