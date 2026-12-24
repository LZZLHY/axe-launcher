# Axe Launcher · Microsoft sign-in and ownership checks

Axe Launcher (斧头启动器) is an independent, open-source HarmonyOS NEXT launcher maintained by LZZLHY. It is not an official Minecraft product. It is not approved by or associated with Mojang or Microsoft.

**Scope of review.** This repository was previously named Xingdu Launcher. It derives from the Microsoft-only public source of AMCL. An earlier build referenced the maintainer’s AMCL registration. Requests for that earlier ID were not approved. The current source uses a separate public client exclusively for Axe Launcher. The [source history](provenance.md) explains these changes. This project does not inherit approval from any earlier registration.

| Registration | Value |
| --- | --- |
| Application and Microsoft consent name | Axe Launcher |
| Application (client) ID | `f6bcb18b-a417-4676-8eac-cf4d513ad5f3` |
| HarmonyOS bundle | `com.lzzlhy.axe.launcher` |
| Account type and protocol | Personal Microsoft accounts, OAuth 2.0 device authorization, public client with no client secret |
| Requested sign-in scopes | `XboxLive.signin offline_access`. The latter lets Microsoft issue a refresh token. Every game launch still requires a live license check. |
| Distribution | Source preview only. No Axe Launcher installer has been released. Minecraft Services access has not been approved. |
| Contact | [LZZLHY](https://github.com/LZZLHY) · [Maintainer email](mailto:3185300855@qq.com) · [Privacy](../PRIVACY.md) |

## Review the implementation

| Check | Source and behavior |
| --- | --- |
| Client selection | [Constants](../MyApplication/commons/src/main/ets/common/Constants.ets) defines the registration and registered display name. A missing, invalid or zero ID blocks sign-in and launch. There is no runtime ID picker or fallback. |
| Microsoft authorization | [Login screen](../MyApplication/entry/src/main/ets/components/AddAccountSheet.ets) explains the consent name. [OAuth](../MyApplication/account/src/main/ets/microsoft/MicrosoftOAuth.ets) uses the device flow. The player visits Microsoft’s site in a browser. Cancellation, expiry and denial terminate the request. |
| Xbox and Minecraft | [Account](../MyApplication/account/src/main/ets/MicrosoftAccount.ets) obtains the Xbox Live and XSTS credentials, then requests the Minecraft bearer token. [Minecraft Services](../MyApplication/account/src/main/ets/microsoft/MinecraftProfileApi.ets) checks the Java Edition play entitlement and the corresponding player profile using the same bearer. |
| Session admission | [Account selection](../MyApplication/account/src/main/ets/AccountManager.ets), [game dispatch](../MyApplication/entry/src/main/ets/pages/McGamePage.ets) and [separate process handoff](../MyApplication/entry/src/main/ets/runtime/DesktopLaunchSnapshot.ets) require the selected identity. The online proof is short-lived and consumed once before dispatch. Local names and offline profiles cannot start a game. |
| Launch arguments | [Profile builder](../MyApplication/launch/src/main/ets/LaunchProfileBuilder.ets) rejects conflicting player arguments, external agents and authentication endpoint overrides. CPU and audio compatibility modules are added by the launcher after this check. |
| Capes and skin | Only capes returned by the player’s official profile can be selected. [Texture loading](../MyApplication/entry/src/main/ets/components/AccountTextureLoader.ets) is restricted to the official texture service. Avatars are cropped locally. |
| Downloads | [Source policy](../MyApplication/feature_core/src/main/ets/download/SourceProber.ets) and [downloader](../MyApplication/feature_core/src/main/ets/download/McDownloader.ets) restrict vanilla client and asset requests to the original services. The launcher does not ship a copy of the game. |

The [host tests](../MyApplication/scripts/test-axe.mjs) and [ownership regression suite](../MyApplication/scripts/test-msa-ownership.mjs) use simulated responses. They cannot establish live API approval. See [build and verification](build.md) and [privacy](../PRIVACY.md).

## Verification

Use a Git checkout of this repository. Run `node tools/verify.mjs`, then `node tools/test.mjs` with TypeScript installed as described in the [build guide](build.md). These tests cover successful and rejected authentication, failed ownership checks, profile mismatches, account changes, stale session proofs and old client credentials. The [archive check](../tools/check-package.py) examines the actual HAP and rejects prior application IDs and retired authentication paths. A build or successful device-code request does not establish live access to Minecraft Services.

## 中文说明

斧头启动器由星渡更名而来，源自 AMCL 的公开微软登录版。早期预览引用过维护者的 AMCL 注册，其申请未获批准。本版使用斧头启动器独立注册的公共客户端，微软授权页应显示 **Axe Launcher**。不接受旧注册的凭据，也不会切换到其他应用 ID。

只有你主动发起登录后，才在微软官网输入本次设备码。每次新游戏都要联网确认 Java 版游戏资格和同一账号的玩家档案，单人和多人游戏遵循相同的规则。身份改变、游戏资格无法确认或网络验证失败都会阻止启动。斧头启动器尚未获得游戏服务访问许可，源码预览不代表已能在线游玩。
