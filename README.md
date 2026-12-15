# NOMM - Nuclear Option Mod Manager

A Mod Manager for the Game Nuclear Option

# Features
- Automatic BepInEx installation
- Mod searching
- Mod installing and updating
- Mod conflict warnings
- Mod automatic dependency resolution
- Adding Mods from Files
- Mod toggling
- Mod Uninstalling
- Modpack Sharing
- Server List
- Direct Server Connect
- Automatic Server Modpack resolution
- Customizable Theme


## Installation

Download the appropriate file for your platform from the [Latest Release](https://github.com/Combat787/NOMM/releases/latest).

### Windows
* **Portable:** `portable.exe`
* **Installer:** `.msi`

### Linux
* **Debian:** `.deb`
* **Fedora:** `.rpm`
* **Standalone:** `.AppImage`
* **Flatpak:** `.flatpak` *(Flatpak may or may not work)*

To work NOMM retrieves a manifest from [NOMNOM](https://github.com/KopterBuzz/NOMNOM) to get the list of mods. To add your own mods go there.

## Nix

The repository is a Nix flake. To use it on NixOS, add it as a flake input:

```nix
{
  inputs.nomm = {
    url = "github:AP1028/NOMM";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Import the module and enable the program:

```nix
{
  programs.nomm.enable = true;
}
```

This installs `nomm` together with its desktop entry and the
`.nommpack`/`.nomm.json` file association. The package can be overridden with
`programs.nomm.package`, exposed through `inputs.nomm.overlays.default` as
`pkgs.nomm`, or consumed standalone:

```shell
nix run github:AP1028/NOMM
```

The package builds NOMM from source with Gradle. `nix/deps.json` is a Nixpkgs
Gradle dependency lockfile; regenerate it after dependency changes with the
`mitmCache.updateScript` of `nix/package.nix` (see the Nixpkgs manual's Gradle
section).

## Credits
- [RaylaValdez](https://github.com/RaylaValdez): `Server List Backend and NOSMR`
- Shumatsu: `App Icon`
- [Combat](https://github.com/Combat787): `The Rest`

This is a Kotlin Multiplatform project targeting Desktop (JVM).

### Build and Run Desktop (JVM) Application

To build and run the development version of the desktop app, use the run configuration from the run widget
in your IDE’s toolbar or run it directly from the terminal:
- on macOS/Linux
  ```shell
  ./gradlew :composeApp:run
  ```
- on Windows
  ```shell
  .\gradlew.bat :composeApp:run
  ```

---

Learn more about [Kotlin Multiplatform](https://www.jetbrains.com/help/kotlin-multiplatform-dev/get-started.html)…
