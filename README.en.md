![Axe Launcher](assets/cover.svg)

# Axe Launcher · 斧头启动器

[简体中文](README.md) · **English** · [Build](docs/build.md) · [Authentication](docs/account-review.md) · [Privacy](PRIVACY.md)

Axe Launcher is an independent, open-source launcher for Minecraft: Java Edition on HarmonyOS NEXT phones, tablets and computers. This project, previously called Xingdu Launcher, is maintained by LZZLHY and derives from the [Microsoft-only public source of AMCL](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df). It has its own package, storage and Microsoft application registration.

**This is not an official Minecraft product. Mojang and Microsoft have not approved it and are not affiliated with it.**

> **Source preview. No installer has been released.** When you start sign-in, check that Microsoft shows **Axe Launcher**. Never share a device code. This application has not been approved for Minecraft Services access. Game sign-in and play are currently unavailable.

## What the project includes

- **Instances.** Manage separate saves, mods and settings. Import compatible modpacks and manage Fabric, Forge and NeoForge installations.
- **Runtimes.** Select a compatible OpenJDK 8, 17, 21 or 25 build and configure memory, resolution and graphics.
- **Controls.** Edit touch layouts or use a keyboard, mouse and gamepad. Computers launch the game in an isolated window.
- **Privacy.** The application has a separate bundle identifier and storage area. It does not migrate AMCL accounts or saves. Back up worlds before importing them or switching player identities.

Microsoft device authorization happens in a browser. A new game requires a live Java Edition entitlement and a matching player profile, even in single-player or when the server does not verify ownership. There is no local-username fallback, third-party authentication provider, unofficial cape service or game redistribution feature. Vanilla clients, indexes and assets are requested from Mojang. Mods and Java runtimes use their respective providers.

## Build and verify

Clone the complete repository and open [MyApplication](MyApplication/) in DevEco Studio. The [build guide](docs/build.md) covers the toolchain, dependency preparation and unsigned package checks. For the source checks alone, use Node.js 22 and Git.

```powershell
git -c core.longpaths=true -c core.autocrlf=false clone https://github.com/LZZLHY/axe-launcher.git
Set-Location axe-launcher
node tools/verify.mjs
```

[Provenance](docs/provenance.md) · [Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Source checks](https://github.com/LZZLHY/axe-launcher/actions/workflows/source.yml)

## License and contact

Axe and the original AMCL code are licensed under [GPL-3.0-only](LICENSE). Third-party libraries and assets retain their own licenses. See [NOTICE](NOTICE) and the [third-party records](MyApplication/third-party-notices/manifest.json). The source tree includes some prebuilt native and Java libraries. It does not include the game.

Maintained by [LZZLHY](https://github.com/LZZLHY) · [Issues](https://github.com/LZZLHY/axe-launcher/issues) · [Email](mailto:3185300855@qq.com)
