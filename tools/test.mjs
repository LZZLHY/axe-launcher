#!/usr/bin/env node
/** GitHub 与开发机执行同一套不需要玩家授权的宿主回归。 */
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
const app=fileURLToPath(new URL('../MyApplication/',import.meta.url));
const ts=process.env.AMCL_ETS_TYPESCRIPT || createRequire(import.meta.url).resolve('typescript');
const specs=['test-xingdu','test-startup-splash','test-msa-ownership','test-msa-arkts','test-account-activity-summary',
  'test-offline-appearance-runtime','test-offline-appearance-real-authlib','test-appearance-library',
  'test-mod-file-save','test-game-startup','test-game-session-host'];
const runs=[...specs.map(s=>['scripts/'+s+'.mjs']),['tests/account-storage/run.mjs','--typescript',ts]];
for(const args of runs){
  const r=spawnSync(process.execPath,args,{cwd:app,stdio:'inherit',env:{...process.env,AMCL_ETS_TYPESCRIPT:ts}});
  if(r.status!==0)process.exit(r.status??1);
}
console.log('PASS '+runs.length+' host suites, using fixtures for platform and network calls.');
