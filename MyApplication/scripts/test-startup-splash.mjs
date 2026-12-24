// 对生产斧头绘制函数注入记录画布，核对形状、色彩、前台时间和退出位置。
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import test from 'node:test';
import {environment} from './lib/ets-runtime-fixture.mjs';
const {AxeMarkScene,AxeMarkFrame,AXE_MARK_ASSEMBLY_MS}=environment().load('entry/src/main/ets/components/startup/AxeMarkScene.ets');
const art=readFileSync(new URL('../../assets/axe.svg',import.meta.url),'utf8');
const colors=Array.from(art.matchAll(/<path [^>]*fill="(#[0-9A-F]{6})"/ig),m=>m[1]);
function render(patch){
  const frame=Object.assign(new AxeMarkFrame(),{width:440,height:860,elapsedMs:AXE_MARK_ASSEMBLY_MS},patch);
  const scene=new AxeMarkScene(),fills=[],points=[],translations=[],scales=[];
  let depth=0;
  const point=(...coords)=>{assert.ok(coords.every(Number.isFinite));points.push(coords);};
  const ctx={save:()=>depth++,restore:()=>depth--,scale:(...p)=>scales.push(p),translate:(...p)=>translations.push(p),
    beginPath(){},closePath(){},moveTo:point,lineTo:point,quadraticCurveTo:point,bezierCurveTo:point,
    fill(){fills.push(this.fillStyle);}};
  scene.draw(ctx,frame);
  assert.equal(depth,0);
  return {fills,points,scales,translations,alpha:ctx.globalAlpha,visible:scene.hasVisiblePixels};
}
test('斧头按原始矢量配色绘制，首次显现只取决于前台时间',()=>{
  assert.equal(render({elapsedMs:0}).visible,false);
  const mid=render({elapsedMs:AXE_MARK_ASSEMBLY_MS/2});
  assert.ok(mid.alpha>0 && mid.alpha<1);
  const full=render({});
  assert.ok(full.points.length>=30);
  assert.equal(full.alpha,1);
  assert.equal(colors.length,8);
  assert.deepEqual(full.fills.slice(1),colors);
  assert.deepEqual(full.translations[0],[220,860*0.47]);
});
test('退出对齐指定图标，减少动态效果时不平移也不等待组装',()=>{
  const target={exitProgress:1,hasTarget:true,targetX:46,targetY:89,targetSize:34};
  const done=render(target);
  assert.deepEqual(done.translations[0],[46,89]);
  assert.deepEqual(done.scales[0],[34/256,34/256]);
  assert.equal(render({reducedMotion:true,elapsedMs:0}).alpha,1);
  const reduced=render({...target,reducedMotion:true});
  assert.deepEqual(reduced.translations[0],[220,860*0.47]);
  assert.equal(reduced.alpha,0);
});
