![Xingdu Launcher](assets/cover.svg)

# Xingdu Launcher · 星渡

[简体中文](README.md) · **English** · [Build](docs/build.md) · [Authentication](docs/account-review.md) · [Privacy](PRIVACY.md)

Xingdu is an independent, open-source launcher for Minecraft: Java Edition on HarmonyOS NEXT. It manages installations, mods, Java runtimes, saves and input on phones, tablets and computers. LZZLHY maintains this project as a derivative of the [Microsoft-only AMCL public source](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df).

**This is not an official Minecraft product. Mojang and Microsoft have not approved it and are not affiliated with it.**

> **Source preview only.** No installer has been released. Microsoft displays **AMCL Launcher**, the name of the maintainer’s existing application registration. Minecraft Services access has not been approved for this ID. Game sign-in and play are currently unavailable. Never share a sign-in code or approve an unexpected request.

## What the project includes

- **Instances.** Manage separate saves, mods and settings. Import compatible modpacks and manage Fabric, Forge and NeoForge installations.
- **Runtimes.** Select a compatible OpenJDK 8, 17, 21 or 25 build and configure memory, resolution and graphics.
- **Controls.** Edit touch layouts or use a keyboard, mouse and gamepad. Computers launch the game in an isolated window.
- **Privacy.** The application has a separate bundle identifier and storage area. It does not migrate AMCL accounts or saves. Back up worlds before importing them or switching player identities.

Microsoft device authorization happens in a browser. A new game requires a live Java Edition entitlement and a matching player profile, even in single-player or when the server does not verify ownership. There is no local-username fallback, third-party authentication provider, unofficial cape service or game redistribution feature. Vanilla clients, indexes and assets are requested from Mojang. Mods and Java runtimes use their respective providers.

## Build and verify

Clone the complete repository and open [MyApplication](MyApplication/) in DevEco Studio. The [build guide](docs/build.md) covers the toolchain, dependency preparation and unsigned package checks. For the source checks alone, use Node.js 22 and Git.

```powershell
git -c core.longpaths=true -c core.autocrlf=false clone https://github.com/LZZLHY/xingdu-launcher.git
Set-Location xingdu-launcher
node tools/verify.mjs
```

[Provenance](docs/provenance.md) · [Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Source checks](https://github.com/LZZLHY/xingdu-launcher/actions/workflows/source.yml)

## License and contact

Xingdu and the original AMCL code are licensed under [GPL-3.0-only](LICENSE). Third-party libraries and assets retain their own licenses. See [NOTICE](NOTICE) and the [third-party records](MyApplication/third-party-notices/manifest.json). The source tree includes some prebuilt native and Java libraries. It does not include the game.

Maintained by [LZZLHY](https://github.com/LZZLHY) · [Issues](https://github.com/LZZLHY/xingdu-launcher/issues) · [Email](mailto:3185300855@qq.com)
