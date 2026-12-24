// 斧头启动器专属回归，运行真实生产方法。所有远端访问均由受控的内存边界代替。
import assert from 'node:assert/strict';
import test from 'node:test';
import {readFileSync} from 'node:fs';
import {environment} from './lib/ets-runtime-fixture.mjs';
const constantFile='commons/src/main/ets/common/Constants.ets';
const microsoft='account/src/main/ets/';
const release=environment().load(constantFile);
const loadClient=(value)=>environment({sourceOverrides:{[constantFile]: s=>s.replace(release.MSA_CLIENT_ID,value)}}).load(constantFile);
const mockNetwork={'@kit.NetworkKit':{},'@kit.CryptoArchitectureKit':{}};

test('独立身份和微软同意页名称保持真实，非法注册在联网前终止',async()=>{
  assert.equal(release.APP_FULL_NAME,'Axe Launcher');
  assert.equal(release.MSA_DISPLAY_NAME,'Axe Launcher');
  assert.equal(release.APP_REPO_URL,'https://github.com/LZZLHY/axe-launcher');
  assert.equal(release.hasMicrosoftClient(),true);
  for(const value of ['', 'invalid', '00000000-0000-0000-0000-000000000000', release.MSA_CLIENT_ID+' ']) {
    const config=loadClient(value);
    assert.equal(config.hasMicrosoftClient(),false);
    const env=environment({commons:config,imports:mockNetwork});
    const {MicrosoftOAuth,buildAuthorizeUrl}=env.load(microsoft+'microsoft/MicrosoftOAuth.ets');
    let count=0;
    const oauth=new MicrosoftOAuth({postForm:async()=>{count++;throw Error('unexpected request')}});
    assert.throws(()=>buildAuthorizeUrl({challenge:'x',state:'x'}),/应用 ID/);
    await assert.rejects(oauth.requestDeviceCode(),/应用 ID/);
    await assert.rejects(oauth.refreshAccessToken('fixture'),/应用 ID/);
    await assert.rejects(oauth.pollDeviceCodeOnce('fixture'),/应用 ID/);
    await assert.rejects(oauth.exchangeCodeForToken('fixture','fixture'),/应用 ID/);
    const {MicrosoftAccount, completeMicrosoftLogin}=env.load(microsoft+'MicrosoftAccount.ets');
    const args={id:'id',username:'Somebody',uuid:'11223344-5566-7788-99aa-bbccddeeff00',createdAt:1,
      refreshToken:'fixture',mcAccessToken:'fixture-mc',mcExpiresAt:Date.now()+240000};
    const deps={oauth,xbl:{authenticateXbl(){count++;}},mc:{verifiedPlayer(){count++;}}};
    const player=MicrosoftAccount.fromInteractiveLogin(args,deps);
    assert.equal(await player.isUsable(),false);
    await assert.rejects(player.verifyForLaunch(),/应用 ID/);
    await assert.rejects(player.getAccessToken(),/应用 ID/);
    await assert.rejects(completeMicrosoftLogin({accessToken:'fixture',refreshToken:'fixture',expiresAt:Date.now()+60000},'x',deps),/应用 ID/);
    assert.throws(()=>player.consumeLaunch(1),/应用 ID/);
    assert.equal(count,0);
  }
});

test('空配置时首页、独立进程、派发准备均不取得新游戏授权',()=>{
  const env=environment({commons:loadClient(''),imports:{
    'feature_core':{},'feature_system':{},'entry/ProductBuildProfile':{ProductBuildProfile:{storeChannel:false}},
    '../announcements/MessageLifecycle':{MessageLifecycle:{assertStart(){throw Error('later stage reached')}}}
  }});
  const {GameRunAdmission:G}=env.load('entry/src/main/ets/runtime/GameRunAdmission.ets');
  for (const check of [()=>G.capture({}),()=>G.captureDispatch({}),()=>G.assertToken({},''),()=>G.reserveProcessLaunch(true),()=>G.reserveProcessLaunch(false)]) {
    assert.throws(check,/应用 ID/);
  }
});

test('服务拒绝登录时不能以已有档案或资格响应补发会话',async()=>{
  const env=environment({commons:release,imports:mockNetwork});
  const {MinecraftProfileApi}=env.load(microsoft+'microsoft/MinecraftProfileApi.ets');
  const {completeMicrosoftLogin}=env.load(microsoft+'MicrosoftAccount.ets');
  let calls=[];
  const deps={xbl:{authenticateXbl:async()=>({token:'fixture'}),authorizeXsts:async()=>({token:'fixture',uhs:'demo'})},
    mc:new MinecraftProfileApi({postJson:async(url)=>{calls.push(url);return {statusCode:403,body:'{"errorMessage":"do-not-echo"}'}},
    get:async()=>{calls.push('unexpected');}})};
  await assert.rejects(completeMicrosoftLogin({accessToken:'a',refreshToken:'b',expiresAt:Date.now()+60000},'x',deps),e=>
    e.httpStatus===403 && e.stage==='bearer' && !e.message.includes('do-not-echo'));
  assert.deepEqual(calls,[release.MC_BEARER_URL]);
});

test('旧来源偏好不能改变游戏文件来源或触发代理',async()=>{
  const env=environment({imports:{'./DownloadManager':{}}});
  const policy=env.load('feature_core/src/main/ets/download/SourceProber.ets');
  const file='https://piston-data.mojang.com/v1/objects/abcdef/client.jar';
  for (const mode of ['mirror','official','auto','unknown']) {
    policy.setMcSourcePreference(mode);
    assert.equal(policy.getMcSourcePreference(),'official');
    assert.equal(policy.canRelayPublicMcMetadata([file]),false);
    assert.deepEqual(policy.buildSortedUrls('https://example.invalid/',file),[file]);
    assert.equal(await policy.fetchMcVersionListSources(async()=>1,async()=>{throw Error('mirror')}),1);
  }
  for (const value of [file,'https://piston-meta.mojang.com/v1/packages/abc/1.20.json',
    'https://launchermeta.mojang.com/mc/game/version_manifest_v2.json']) assert.equal(policy.officialGameFile(value),value);
  for (const value of ['http://piston-data.mojang.com/a','https://example.invalid/client.jar',file+'?x=1',file.replace('com/','com.invalid/'),file.replace('com/','com@evil.invalid/'),file+'/../escape','file:///local']) assert.throws(()=>policy.officialGameFile(value));
  const relay=env.load('feature_core/src/main/ets/download/RelayClient.ets').getRelayClient();
  assert.equal(await relay.setEnabled(true),false);
  assert.equal(relay.status().usable,false);
  assert.equal(await relay.ensureSession(),false);
});

test('纹理只用官方 HTTPS 路径，拒绝第三方或本地披风地址',async()=>{
  const calls=[];
  const env=environment({commons:{getRemotePixelMap:async url=>{calls.push(url);return {ok:true}}},imports:{'@kit.ImageKit':{}}});
  const {loadAccountTexture}=env.load('entry/src/main/ets/components/AccountTextureLoader.ets');
  const good='https://textures.minecraft.net/texture/'+'1'.repeat(64);
  for(const value of ['', 'file:///profile', 'amcl-texture:local', good+'?from=invalid',good.replace('.net/', '.net.example.invalid/')]) assert.equal(await loadAccountTexture(value),null);
  assert.equal((await loadAccountTexture(good.replace('https','http'))).ok,true);
  assert.deepEqual(calls,[good]);
});

test('斧头启动器手机与平板数据目录隔离，旧目录不会被接管',()=>{
  let tablet=false;
  const root='/storage/Users/currentUser/Download';
  const env=environment({globals:{canIUse:()=>tablet},imports:{'./PreferenceManager':{},'./SystemNativeBridge':{},
    '@kit.CoreFileKit':{Environment:{getUserDownloadDir:()=>root}}}});
  const {GameStorage:storage}=env.load('feature_system/src/main/ets/GameStorage.ets');
  const own=root+'/com.lzzlhy.axe.launcher';
  for(const path of [root+'/AMCL',root+'/com.amcl.launcher',root+'/com.lzzlhy.xingdu.launcher',root+'/other',root+'/../com.lzzlhy.axe.launcher','']) {
    storage.setPhoneExternalDir(path);
    assert.equal(storage.externalMcDir(),'');
  }
  storage.setPhoneExternalDir(own);
  assert.equal(storage.externalMcDir(),own+'/.minecraft');
  tablet=true;
  assert.equal(storage.externalMcDir(),own+'/.minecraft');
});

test('本地版本继承解析可用于模组导入，但拒绝不安全路径、继承环及缺失父版本',()=>{
  const {InstanceManifestResolver:resolver}=environment().load('feature_core/src/main/ets/version/InstanceManifestResolver.ets');
  const row=(id,data)=>({id,jsonText:JSON.stringify({...data,id})});
  const base=row('1.20.1',{mainClass:'net.minecraft.client.main.Main',libraries:[],type:'release'});
  const child=row('demo',{inheritsFrom:'1.20.1',libraries:[]});
  const ok=resolver.resolve('demo',[child,base]);
  assert.equal(ok.jarVersionId,'1.20.1');
  assert.deepEqual(ok.issues.filter(i=>i.severity==='error'),[]);
  for(const [name,rows] of [['../demo',[base]],['demo',[child]],['demo',[child,row('1.20.1',{inheritsFrom:'demo'})]]]) {
    assert.ok(resolver.resolve(name,rows).issues.some(i=>i.severity==='error'));
  }
});

test('禁止跨应用更新和远程发布者服务，启动受隐私确认约束',()=>{
  const {DistributionPolicy:D,DistributionChannel:C}=environment().load('commons/src/main/ets/common/DistributionPolicy.ets');
  for(const attempt of [()=>{},()=>D.configure(C.Sideload)]) {
    attempt();assert.equal(D.allowSideloadUpdates(),false);assert.equal(D.allowPublisherServices(),false);
    assert.equal(D.requiresPrivacyConsent(),true);
  }
});

// 此处读取随包文件，并在内存中替换系统资源管理器。任何请求网络模块的尝试都会失败。
function localResources(read,imports={}) {
  return environment({commons:release,
    globals:{AppStorage:{get:()=>({resourceManager:{getRawFileContent:read}})}},
    imports:{'@kit.ArkTS':{util:{TextDecoder:{create:()=>({decodeToString:b=>new TextDecoder().decode(b)})}}},...imports}});
}
test('版本记录从真实随包资源读取，与斧头启动器身份一致，损坏或不支持的内容不冒充成功',async()=>{
  const file='update/src/main/ets/ChangelogService.ets';
  const hits=[];
  const {ChangelogService:C,parseChangelog}=localResources(async name=>{
    hits.push(name);
    return readFileSync(new URL('../entry/src/main/resources/rawfile/'+name,import.meta.url));
  }).load(file);
  const data=await C.load();
  assert.equal(data.source,'bundled');
  assert.equal(data.releases[0].versionName,release.APP_VERSION);
  assert.ok(data.releases[0].entries.some(e=>e.text.includes('尚未取得 Minecraft 服务访问许可')));
  assert.equal(await C.load(),data);
  assert.deepEqual(hits,['changelog.json']);
  assert.equal(parseChangelog('not json','bundled'),null);
  assert.equal(parseChangelog('{"schema":2,"releases":[{}]}','bundled'),null);
  const empty=await localResources(async()=>{throw Error('missing')}).load(file).ChangelogService.load();
  assert.equal(empty.ok,false);
  assert.equal(empty.source,'none');
});
test('模组译名仅使用随包资源，并发加载共享同一份读取结果',async()=>{
  const hits=[];
  const {loadModTranslationStores}=localResources(async name=>{
    hits.push(name);
    return new TextEncoder().encode('sample');
  },{mods:{ModTranslationStore:{fromText:(text,ranks)=>({size:()=>text.length,ranks})}}})
    .load('entry/src/main/ets/services/ModTranslationLoader.ets');
  const [first,second]=await Promise.all([loadModTranslationStores(),loadModTranslationStores()]);
  assert.equal(first,second);
  assert.equal(first.mod.ranks,true);
  assert.equal(first.modpack.ranks,false);
  assert.equal(await loadModTranslationStores(),first);
  assert.deepEqual(hits,['moddata-amcl.txt','modpackdata-amcl.txt']);
});

test('设备授权只发送本项目的客户端标识和所需范围，拒绝其他验证网址',async()=>{
  const requests=[];
  const {MicrosoftOAuth}=environment({commons:release,imports:mockNetwork}).load(microsoft+'microsoft/MicrosoftOAuth.ets');
  const oauth=new MicrosoftOAuth({postForm:async(url,body)=>{
    requests.push([url,new URLSearchParams(body)]);
    return {statusCode:200,body:JSON.stringify({user_code:'FICT-TEST',device_code:'fixture-only',
      verification_uri:'https://not-microsoft.invalid/devicelogin',interval:5,expires_in:900})};
  }});
  let displayed=false;
  await assert.rejects(oauth.authorizeDevice(()=>{displayed=true},()=>true,async()=>{}));
  assert.equal(displayed,false);
  assert.equal(requests.length,1);
  const [url,params]=requests[0];
  assert.equal(url,'https://login.microsoftonline.com/consumers/oauth2/v2.0/devicecode');
  assert.equal(params.get('client_id'),'f6bcb18b-a417-4676-8eac-cf4d513ad5f3');
  assert.equal(params.get('scope'),'XboxLive.signin offline_access');
  assert.deepEqual([...params.keys()].sort(),['client_id','scope']);
  assert.equal(release.MSA_DISPLAY_NAME,release.APP_FULL_NAME);
});
