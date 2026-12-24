/** 不再部署旧认证代理。校验实际发布输入、运行入口与可选的候选 HAP 内容。 */
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {spawnSync} from 'node:child_process';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const repo=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
for (const file of ['entry/src/main/resources/rawfile/authlib-injector.jar','entry/src/main/ets/runtime/AuthlibInjectorArtifact.ets',
  'entry/src/main/ets/runtime/OfflineAppearanceServer.ets','entry/src/main/ets/runtime/OfflineAppearanceProtocol.ets',
  'account/src/main/ets/AppearanceLibrary.ets','entry/src/main/ets/components/OfflineAppearanceEditor.ets',
  'account/src/main/ets/AuthlibInjectorAccount.ets','account/src/main/ets/authlib/YggdrasilApi.ets','account/src/main/ets/OfflineAccount.ets']) {
  assert.equal(fs.existsSync(path.join(repo,file)),false,file);
}
const read=f=>fs.readFileSync(path.join(repo,f),'utf8');
const page=read('entry/src/main/ets/pages/McGamePage.ets');
assert.doesNotMatch(page,/setAuthlibInjector|prepareOfflineAppearance|prepareAuthlibInjector|continuing with cached token/);
assert.doesNotMatch(read('account/Index.ets'),/OfflineAccount|AuthlibInjectorAccount|YggdrasilApi/);
assert.doesNotMatch(read('entry/src/main/ets/components/AddAccountSheet.ets'),/Web\(|setCustomUserAgent|authPassword|AuthlibInjector|OfflineAccount/);
const catalog=JSON.parse(read('config/launcher-skill/account-layout.json'));
assert.deepEqual(catalog.find(x=>x.name==='beginPlayerLogin').args[0].enum,['microsoft']);
assert.equal(catalog.some(x=>x.domain==='offlineAppearance'||['addOfflinePlayer','choosePlayerRole','readPlayerRoles'].includes(x.name)),false);
// 斧头启动器没有设备 QA 控制面；重新加入旧动作清单或打包旧动作都必须阻止交付。
assert.equal(fs.existsSync(path.join(repo,'qa/contracts/actions.json')),false);
assert.doesNotMatch(read('entry/src/main/ets/entryability/EntryAbility.ets'),/accounts\.addOffline|addOfflinePlayer/);
if(process.argv.includes('--hap')){
  const i=process.argv.indexOf('--hap');
  assert.ok(process.argv[i+1]);
  const out=spawnSync(process.env.AMCL_PYTHON||'python',['-B','-c',
    "import zipfile,sys; z=zipfile.ZipFile(sys.argv[1]); assert any(x.endswith('modules.abc') for x in z.namelist()); assert all('authlib-injector' not in x.lower() for x in z.namelist()); assert z.testzip() is None; abc=b''.join(z.read(x) for x in z.namelist() if x.endswith('.abc')); assert all(x in abc for x in [b'f6bcb18b-a417-4676-8eac-cf4d513ad5f3',b'api.minecraftservices.com/entitlements/mcstore',b'verifyForLaunch',b'consumeLaunch']); assert not any(x in abc for x in [b'51d114e8-f13f-',b'2d7924e2-a949-4c00-88e1-bcb612b42745',b'accounts.addOffline',b'addOfflinePlayer',b'OfflineAppearanceServer',b'authlib-injector.jar',b'skinSiteForm',b'Edg/130.0',b'setAuthlibInjector',b'authPassword',b'littleskin.cn'])",
    path.resolve(process.argv[i+1])],{encoding:'utf8'});
  assert.equal(out.status,0,out.error?.message||out.stderr);
}
console.log('PASS retired authentication paths and packaging, HAP checked='+process.argv.includes('--hap'));
