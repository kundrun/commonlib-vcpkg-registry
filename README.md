# CommonLib VCPKG Registry

VCPKG registry of CommonLib dependencies for Bethesda DLL plugins.

## Requirements

- [CMake](https://cmake.org/)
- [VCPKG](https://vcpkg.io/)

## Getting started

You will need to let VCPKG know where to find this custom registry, so that your build can use these dependencies.

Add (or update) a `vcpkg-configuration.json` file at the project root, next to `vcpkg.json`:

```json
{
  "$schema": "https://raw.githubusercontent.com/microsoft/vcpkg-tool/main/docs/vcpkg-configuration.schema.json",
  "default-registry": {
    "kind": "builtin",
    "baseline": "00c5775211f45cd08b37fce0484b4cb940e422ab"
  },
  "registries": [
    {
      "kind": "git",
      "repository": "https://github.com/kundrun/commonlib-vcpkg-registry",
      "baseline": "<latest-commit-sha-of-this-registry>",
      "packages": [
        "commonlib-shared",
        "commonlibsse-ng"
      ]
    }
  ]
}
```

You can now use any of these named `packages` as a VCPKG dependency for your project.
