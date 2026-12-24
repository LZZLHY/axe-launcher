"""独立核对未签名斧头启动器构建的产品身份、来源提交及运行时内容，不读取玩家数据。"""
import hashlib
import json
import subprocess
import sys
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile


def require(condition, reason):
    if not condition:
        raise SystemExit(reason)


def check(hap, mode=None):
    root = Path(__file__).resolve().parents[1]
    revision = subprocess.check_output(["git", "-C", root, "rev-parse", "HEAD"], text=True).strip()
    with ZipFile(hap) as package:
        names = package.namelist()
        require(len(names) == len(set(names)) and package.testzip() is None, "invalid HAP structure")
        meta = json.loads(package.read("resources/rawfile/product-profile.json"))
        manifest = json.loads(package.read("module.json"))
        app = manifest["app"]
        require(app["bundleName"] == "com.lzzlhy.axe.launcher", "unexpected bundle identity")
        require(app["versionName"] == "0.1.0-pre1" and app["versionCode"] == 1, "unexpected version")
        require(app["buildMode"] in ("debug","release") and (mode is None or app["buildMode"] == mode), "unexpected build mode")
        require(meta["name"] == "default" and meta["channel"] == "standalone" and not meta["publishable"], "unexpected product")
        require(not meta["developerDiagnostics"] and "libs/arm64-v8a/libentry.so" in names, "invalid runtime")
        require(meta["sourceRevision"] == revision, "build and current commit differ")
        require(any(a["name"] == "GameAbility" and not a["exported"] for a in manifest["module"]["abilities"]), "no private game ability")
        require("resources/base/media/axe_mark.png" in names, "missing Axe artwork")
        require(not any("xingdu_mark" in n.lower() for n in names), "obsolete artwork in archive")
        privacy = package.read("resources/rawfile/store-policies/privacy.txt").decode("utf-8")
        require("Axe Launcher" in privacy and "github.com/LZZLHY/axe-launcher" in privacy and "AMCL Launcher" not in privacy, "wrong privacy notice")
        code = package.read("ets/modules.abc")
        for fragment in (b"f6bcb18b-a417-4676-8eac-cf4d513ad5f3", b"api.minecraftservices.com/entitlements/mcstore",
                         b"api.minecraftservices.com/minecraft/profile", b"Axe Launcher"):
            require(fragment in code, "missing expected authentication or application identity")
        for fragment in (b"2d7924e2-a949-", b"51d114e8-f13f-", b"AMCL Launcher", b"Xingdu Launcher", b"com.lzzlhy.xingdu", b"authlib-injector.jar", b"OfflineAppearanceServer", b"accounts.addOffline",
                         b"startSideloadHdc", b"downloadSetRelay", b"com.amcl.launcher", b"amcl.lovedhy.cn", b"mc-heads.net", b"crafatar.com"):
            require(fragment not in code, "retired path in app bytecode")
        for name in names:
            require(not any(x in name.lower() for x in ("authlib-injector", "sideload/", "client.jar", "/.secrets/", ".p12")), "forbidden package entry")
            if name.lower().endswith(".jar"):
                with ZipFile(BytesIO(package.read(name))) as jar:
                    require(not any(n.startswith(("net/minecraft/", "assets/minecraft/", "com/mojang/authlib/")) for n in jar.namelist()), "game content in " + name)
        with hap.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
        print(json.dumps(dict(version=app["versionName"], mode=app["buildMode"], bundle=app["bundleName"],
                              revision=revision, sha256=digest, bytes=hap.stat().st_size,
                              native=sum(x.endswith(".so") for x in names), jars=sum(x.endswith(".jar") for x in names))))


if __name__ == "__main__":
    require(2 <= len(sys.argv) <= 3, "Pass the HAP path and optional build mode")
    check(Path(sys.argv[1]), sys.argv[2] if len(sys.argv) == 3 else None)
