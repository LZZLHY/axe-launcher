/** 星帆使用图标的原始矢量路径，跟随前台时间显现，结束时平滑归位。 */
export const SAIL_ASSEMBLY_MS: number = 650;
export class SailFrame {
  width: number = 0;
  height: number = 0;
  elapsedMs: number = 0;
  exitProgress: number = 0;
  exitStartedMs: number = 0;
  targetX: number = 0;
  targetY: number = 0;
  targetSize: number = 0;
  hasTarget: boolean = false;
  reducedMotion: boolean = false;
}

export class StarSailScene {
  hasVisiblePixels: boolean = false;

  draw(ctx: CanvasRenderingContext2D, frame: SailFrame): void {
    const t = frame.reducedMotion ? 1 : Math.min(1, frame.elapsedMs / SAIL_ASSEMBLY_MS);
    const fade = 1 - (1 - t) * (1 - t) * (1 - t);
    const u = frame.exitProgress;
    const k = u * u * (3 - 2 * u);
    const align = frame.hasTarget && !frame.reducedMotion;
    const cx = frame.width * 0.5;
    const cy = frame.height * 0.47;
    const x = align ? cx + (frame.targetX - cx) * k : cx;
    const y = align ? cy + (frame.targetY - cy) * k : cy;
    const side = Math.min(144, Math.min(frame.width, frame.height) * 0.31) * (0.88 + 0.12 * fade);
    const scale = (align ? side + (frame.targetSize - side) * k : side) / 256;
    this.hasVisiblePixels = fade > 0;
    if (!this.hasVisiblePixels) return;
    ctx.save();
    ctx.translate(x, y);
    ctx.scale(scale, scale);
    ctx.translate(-128, -128);
    ctx.globalAlpha = fade * (align ? 1 : 1 - k);
    ctx.fillStyle = '#112D4D';
    ctx.beginPath();
    ctx.moveTo(58, 0);
    ctx.lineTo(198, 0);
    ctx.quadraticCurveTo(256, 0, 256, 58);
    ctx.lineTo(256, 198);
    ctx.quadraticCurveTo(256, 256, 198, 256);
    ctx.lineTo(58, 256);
    ctx.quadraticCurveTo(0, 256, 0, 198);
    ctx.lineTo(0, 58);
    ctx.quadraticCurveTo(0, 0, 58, 0);
    ctx.closePath();
    ctx.fill();
    ctx.translate(0, (1 - fade) * 26);
    ctx.fillStyle = '#79F0D2';
    ctx.beginPath();
    ctx.moveTo(150, 31);
    ctx.bezierCurveTo(149, 64, 151, 95, 163, 149);
    ctx.bezierCurveTo(135, 138, 101, 140, 67, 151);
    ctx.bezierCurveTo(89, 111, 115, 82, 150, 31);
    ctx.closePath();
    ctx.fill();
    ctx.fillStyle = '#F4FFFC';
    ctx.beginPath();
    ctx.moveTo(166, 72);
    ctx.bezierCurveTo(183, 94, 203, 124, 210, 151);
    ctx.lineTo(180, 145);
    ctx.bezierCurveTo(172, 118, 169, 94, 166, 72);
    ctx.closePath();
    ctx.fill();
    ctx.fillStyle = '#EBFFF8';
    ctx.beginPath();
    ctx.moveTo(36, 182);
    ctx.bezierCurveTo(79, 150, 122, 148, 166, 162);
    ctx.bezierCurveTo(184, 168, 201, 168, 224, 159);
    ctx.bezierCurveTo(215, 175, 202, 187, 187, 194);
    ctx.bezierCurveTo(160, 205, 131, 183, 97, 179);
    ctx.bezierCurveTo(78, 176, 58, 177, 36, 182);
    ctx.closePath();
    ctx.fill();
    ctx.fillStyle = '#54C9FF';
    ctx.beginPath();
    ctx.moveTo(59, 202);
    ctx.bezierCurveTo(85, 187, 108, 192, 137, 203);
    ctx.bezierCurveTo(155, 210, 165, 213, 185, 209);
    ctx.bezierCurveTo(165, 225, 146, 227, 125, 219);
    ctx.bezierCurveTo(99, 209, 84, 199, 59, 202);
    ctx.closePath();
    ctx.fill();
    ctx.fillStyle = '#FFCD78';
    ctx.beginPath();
    ctx.moveTo(76, 40);
    ctx.bezierCurveTo(80, 60, 83, 63, 102, 67);
    ctx.bezierCurveTo(83, 71, 80, 75, 76, 94);
    ctx.bezierCurveTo(72, 75, 69, 71, 50, 67);
    ctx.bezierCurveTo(69, 63, 72, 60, 76, 40);
    ctx.closePath();
    ctx.fill();
    ctx.restore();
  }
}
