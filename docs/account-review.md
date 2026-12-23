# Xingdu Launcher · Sign-in and ownership checks

Xingdu is an independent HarmonyOS NEXT launcher maintained by LZZLHY. It is based on the Microsoft-only public source of AMCL. It is not an official Minecraft product. Mojang and Microsoft have not approved it and are not affiliated with it.

**Current status.** This is source code only. The Microsoft public client ID is `51d114e8-f13f-4442-a4d0-f6b8a15dbd3b`. It belongs to the maintainer’s existing registration, which still appears as **AMCL Launcher** in the Microsoft consent flow. The previous application for this ID was not approved for the Minecraft Services allow list. Changing the product name does not grant access. No new authorization request has been submitted for Xingdu.

| Check | Source and behavior |
| --- | --- |
| Client selection | [Constants](../MyApplication/commons/src/main/ets/common/Constants.ets) defines the registration and registered display name. A missing, invalid or zero ID blocks sign-in and launch. There is no runtime ID picker or fallback. |
| Microsoft authorization | [Login screen](../MyApplication/entry/src/main/ets/components/AddAccountSheet.ets) explains the consent name. [OAuth](../MyApplication/account/src/main/ets/microsoft/MicrosoftOAuth.ets) uses the device flow. The player visits Microsoft’s site in a browser. Cancellation, expiry and denial terminate the request. |
| Xbox and Minecraft | [Account](../MyApplication/account/src/main/ets/MicrosoftAccount.ets) obtains the Xbox Live and XSTS credentials, then requests the Minecraft bearer token. [Minecraft Services](../MyApplication/account/src/main/ets/microsoft/MinecraftProfileApi.ets) checks the Java Edition play entitlement and the corresponding player profile using the same bearer. |
| Session admission | [Account selection](../MyApplication/account/src/main/ets/AccountManager.ets), [game dispatch](../MyApplication/entry/src/main/ets/pages/McGamePage.ets) and [separate process handoff](../MyApplication/entry/src/main/ets/runtime/DesktopLaunchSnapshot.ets) require the selected identity. The online proof is short-lived and consumed once before dispatch. Local names and offline profiles cannot start a game. |
| Launch arguments | [Profile builder](../MyApplication/launch/src/main/ets/LaunchProfileBuilder.ets) rejects conflicting player arguments, external agents and authentication endpoint overrides. CPU and audio compatibility modules are added by the launcher after this check. |
| Capes and skin | Only capes returned by the player’s official profile can be selected. [Texture loading](../MyApplication/entry/src/main/ets/components/AccountTextureLoader.ets) is restricted to the official texture service. Avatars are cropped locally. |
| Downloads | [Source policy](../MyApplication/feature_core/src/main/ets/download/SourceProber.ets) and [downloader](../MyApplication/feature_core/src/main/ets/download/McDownloader.ets) restrict vanilla client and asset requests to the original services. The launcher does not ship a copy of the game. |

The [host tests](../MyApplication/scripts/test-xingdu.mjs) and [ownership regression suite](../MyApplication/scripts/test-msa-ownership.mjs) use simulated responses. They cannot establish live API approval. See [build and verification](build.md) and [privacy](../PRIVACY.md).

## 中文说明

星渡使用同一维护者个人目录中的微软注册，授权页显示 **AMCL Launcher**。该 ID 此前的白名单申请未通过，星渡尚不能完成真实游戏登录。只在你主动发起登录时使用微软网站上的设备授权，不要把登录码发给他人。每次新游戏都要联网核实 Java 版游戏资格和对应的玩家档案。没有资格、许可无法确认或玩家身份发生变化时，单人和多人游戏都会被阻止。
