#!/usr/bin/env node
/** 可在未安装 HarmonyOS SDK 的新克隆执行。来源检查和真实编译分开。 */
import { readFileSync, existsSync } from 'node:fs';
import { execFileSync, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseJson5 } from '../MyApplication/scripts/product-contract.mjs';
const root = fileURLToPath(new URL('../', import.meta.url));
const app = path.join(root,'MyApplication');
const read = filename => readFileSync(path.join(root,filename),'utf8').replaceAll('\r\n','\n');
const source = filename => read('MyApplication/'+filename);
const git = (...args)=>execFileSync('git',['-C',root,...args],{encoding:'utf8',maxBuffer:16*1024*1024}).trim();
const client='f6bcb18b-a417-4676-8eac-cf4d513ad5f3';
const bundle='com.lzzlhy.axe.launcher';
const repo='https://github.com/LZZLHY/axe-launcher';
const files=git('ls-files','-z').split('\0').filter(Boolean);
assert.ok(files.length>1000 && files.includes('MyApplication/entry/src/main/ets/pages/McGamePage.ets'));
const blocked=files.filter(f=>/(?:^|\/)(?:\.secrets|\.env(?:\..*)?|\.idea|oh_modules|node_modules|build-profile\.json5\.local|local\.properties|build-dependencies\.local\.json|updates)(?:\/|$)|\.(?:app|hap|pfx|p12|p7b|jks|key|keystore|csr|apk)$|(?:\/|^)(?:authlib-injector\.jar|OfflineAccount\.ets|AuthlibInjectorAccount\.ets|YggdrasilApi\.ets|GameExportCoordinator\.ets|OfflineAppearanceServer\.ets|OfflineAppearanceEditor\.ets|DeveloperAuthSession\.ets|AxeVoxelScene\.ets)$/i.test(f));
assert.deepEqual(blocked,[],'personal, binary or retired inputs');
assert.ok(!files.includes('update.json') && !files.includes('MyApplication/build-profile.json5'));
assert.equal(source('LICENSE'),read('LICENSE'));
const notices=JSON.parse(source('third-party-notices/manifest.json'));
assert.ok(notices.files.length>0);
for(const entry of notices.files){
  assert.ok(!entry.file.includes('..') && !path.isAbsolute(entry.file));
  const hash=createHash('sha256').update(source('third-party-notices/'+entry.file)).digest('hex');
  assert.equal(hash,entry.sha256,entry.file);
}
const pins=JSON.parse(read('vendor-pins.json'));
const submodules=git('ls-files','-s').split('\n').filter(l=>l.startsWith('160000 '));
assert.equal(submodules.length,pins.length);
for(const pin of pins){
  assert.ok(submodules.includes('160000 '+pin.commit+' 0\t'+pin.path),pin.path);
  assert.equal(git('config','-f','.gitmodules','--get','submodule.'+pin.path+'.url'),pin.url);
  const lock=source('deps.lock').split('\n['+pin.section+']\n')[1]?.split('\n[')[0]??'';
  assert.equal(lock.match(/^commit\s*=\s*([a-f0-9]{40})/m)?.[1],pin.commit);
}
const appSpec=parseJson5(source('AppScope/app.json5')).app;
const moduleSpec=parseJson5(source('entry/src/main/module.json5')).module;
assert.equal(appSpec.bundleName,bundle);
assert.equal(moduleSpec.abilities.find(a=>a.name==='GameAbility')?.exported,false);
assert.ok(!moduleSpec.skillProfiles?.length);
const constants=source('commons/src/main/ets/common/Constants.ets');
assert.ok(constants.includes("MSA_CLIENT_ID: string = '"+client+"'") && constants.includes("MSA_DISPLAY_NAME: string = 'Axe Launcher'"));
assert.ok(constants.includes("APP_REPO_URL = '"+repo+"'") && constants.includes("APP_VERSION = '"+appSpec.versionName+"'"));
// 微软登录、隐私说明和仓库须使用同一应用身份。禁止把上游 ID 当作后备值。
assert.equal(constants.split(client).length,2);
assert.ok(constants.includes("APP_FULL_NAME = 'Axe Launcher'") && constants.includes("APP_NAME = '斧头启动器'"));
assert.ok(constants.includes("PRIVACY_POLICY_URL = APP_REPO_URL + '/blob/main/PRIVACY.md'"));
assert.equal(JSON.parse(source('AppScope/resources/base/element/string.json')).string.find(row=>row.name==='app_name').value,'斧头启动器');
assert.equal(JSON.parse(source('AppScope/resources/en_US/element/string.json')).string.find(row=>row.name==='app_name').value,'Axe Launcher');
for (const p of ['assets/axe.svg','assets/axe.png','assets/cover.svg','docs/account-review.md','PRIVACY.md']) assert.ok(files.includes(p),p);
const pictured=readFileSync(path.join(root,'assets/axe.png'));
assert.deepEqual(readFileSync(path.join(app,'entry/src/main/resources/base/media/axe_mark.png')),pictured);
assert.ok(read('docs/account-review.md').includes(client));
assert.ok(read('PRIVACY.md').includes('Axe Launcher'));
const pubPrivacy=read('PRIVACY.md');
const localPrivacy=source('entry/src/main/resources/rawfile/store-policies/privacy.txt');
for(const paragraph of localPrivacy.split('\n').filter(line=>line.length>48 && !line.startsWith('https://'))){
  assert.ok(pubPrivacy.includes(paragraph),'published and packaged privacy disclosures differ');
}
assert.ok(localPrivacy.includes(repo) && localPrivacy.includes(bundle));
assert.equal(JSON.parse(source('entry/src/main/resources/rawfile/changelog.json')).latest.versionName,appSpec.versionName);
assert.ok(!files.some(f=>/xingdu[_\.]|StarSailScene|test-xingdu/i.test(f)));
for(const f of files.filter(f=>/^MyApplication\/(?:AppScope|[^/]+\/src\/main)\/.*\.(?:ets|json5?|txt)$/.test(f))){
  assert.doesNotMatch(read(f),/51d114e8-f13f-|2d7924e2-a949-|com\.lzzlhy\.xingdu|github\.com\/LZZLHY\/xingdu-launcher|AMCL Launcher|星渡/i,f);
}
const pages=JSON.parse(source('entry/src/main/resources/base/profile/main_pages.json')).src;
for(const page of pages)assert.ok(existsSync(path.join(app,'entry/src/main/ets',page+'.ets')),page);
const fileTexts=files.filter(f=>/^MyApplication\/[^/]+\/src\/main\/.*\.ets$/.test(f));
let entryPoints=0;
for(const f of fileTexts){
  const text=read(f);
  assert.doesNotMatch(text,/2d7924e2-a949-|APP_KEY_SECRET|startSideloadHdc|downloadSetRelay|com\.amcl\.launcher['"]|https?:\/\/(?:mc-heads\.net|crafatar\.com|(?:relay\.)?amcl\.lovedhy\.cn)(?:[/"']|$)/i,f);
  entryPoints+=(text.match(/\btestNapi\.mcLaunchWithProfileV2\s*\(/g)??[]).length;
}
assert.equal(entryPoints,1,'one production game dispatch');
const game=source('entry/src/main/ets/pages/McGamePage.ets');
assert.match(game,/getSelectedForLaunch\(\)[\s\S]*?await account\.verifyForLaunch\(\)[\s\S]*?account\.fillProfile\(builder\)[\s\S]*?account\.consumeLaunch\(proof\)[\s\S]*?testNapi\.mcLaunchWithProfileV2\(/);
const desktop=source('entry/src/main/ets/runtime/DesktopLaunchSnapshot.ets');
assert.match(desktop,/getSelectedForLaunch\(\)[\s\S]*?await account\.verifyForLaunch\(\)[\s\S]*?account\.consumeLaunch\(verified\)/);
const downloadEngine=source('entry/src/main/ets/runtime/ProcessRuntime.ets');
const diagnostics=source('feature_core/src/main/ets/download/DownloadManager.ets');
assert.doesNotMatch(downloadEngine,/installValidationTransport|validationTransport_|transportUrl_/);
assert.doesNotMatch(diagnostics,/runSmokeTestMedium|https?:\/\/[^'"]*\/client\.jar/);
assert.match(diagnostics,/https:\/\/launchermeta\.mojang\.com\/mc\/game\/version_manifest_v2\.json/);
assert.ok(!files.includes('MyApplication/entry/src/main/ets/devtools/RuntimeDownloadValidation.ets'));
const notesPage=source('entry/src/main/ets/pages/ChangelogPage.ets');
assert.doesNotMatch(notesPage,/isLatest_|hasUpdate_|已是最新|已同步最新/);
assert.equal((notesPage.match(/this\.isCurrent_\(r\)/g)??[]).length,2);
const cap=source('entry/src/main/cpp/platform/ohos_frame_rate_hint.cpp');
assert.doesNotMatch(cap,/OH_NativeVSync_|EnsureFrameRatePinnerLocked/);
assert.doesNotMatch(game,/setXComponentSurfaceConfig|mcSurfaceController/);
const napi=source('entry/src/main/cpp/napi/napi_mc.cpp');
assert.doesNotMatch(napi,/NAPI_FUNC\("mcLaunchWithProfile",/);
const registry=JSON.parse(source('config/products.json'));
assert.deepEqual(Object.keys(registry.products),['default']);
assert.equal(registry.products.default.publishable,false);
for(const name of ['README.md','README.en.md','PRIVACY.md','docs/build.md','docs/account-review.md','docs/provenance.md','MyApplication/README.md','MyApplication/docs/BUILD_SNAPSHOT.md','MyApplication/docs/CREDITS.md','MyApplication/docs/README.md','MyApplication/docs/architecture.md']){
  const text=read(name);
  for(const m of text.matchAll(/\]\(([^)\s]+)\)/g)){
    if(/^[a-z]+:|^#/i.test(m[1]))continue;
    const local=path.resolve(root,path.dirname(name),decodeURIComponent(m[1].split('#')[0]));
    assert.ok(existsSync(local),name+' -> '+m[1]);
  }
}
console.log('Axe source checks passed. Files '+files.length+', notices '+notices.files.length+', submodules '+pins.length+'.');
for(const args of [['scripts/check-product-contract.mjs','--product','default'],['scripts/test-project-json5.mjs'],['scripts/check-desktop-runtime.mjs'],['scripts/check-ohos-runtime-optimizations.mjs']]){
  const result=spawnSync(process.execPath,args,{cwd:app,stdio:'inherit'});
  if(result.status!==0)process.exit(result.status??1);
}
