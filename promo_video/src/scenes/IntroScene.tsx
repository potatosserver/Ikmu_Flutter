import React from 'react';
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { KmuLogo } from '../components/KmuLogo';

/**
 * Scene 1: 品牌開場與主視覺 (0.0s - 4.0s)
 */
export const IntroScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const logoSpring = spring({
    frame: Math.max(0, frame - 8),
    fps,
    config: { damping: 13, stiffness: 120, mass: 0.9 },
  });

  const titleSpring = spring({
    frame: Math.max(0, frame - 34),
    fps,
    config: { damping: 16, stiffness: 140, mass: 0.85 },
  });

  const badgeSpring = spring({
    frame: Math.max(0, frame - 58),
    fps,
    config: { damping: 16, stiffness: 150, mass: 0.8 },
  });

  // 柔和退場
  const exitOpacity = interpolate(frame, [205, 238], [1, 0], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.inOut(Easing.cubic),
  });
  const exitScale = interpolate(frame, [205, 238], [1, 0.94], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.inOut(Easing.cubic),
  });

  const glowPulse = 1 + Math.sin(frame / 22) * 0.06;

  return (
    <AbsoluteFill
      style={{ opacity: exitOpacity, transform: `scale(${exitScale})` }}
      className="flex flex-col items-center justify-center overflow-hidden"
    >
      {/* 背景流動光暈 */}
      <div
        style={{
          transform: `scale(${glowPulse})`,
          background:
            'radial-gradient(circle, rgba(21,101,192,0.45) 0%, rgba(27,127,92,0.18) 45%, transparent 72%)',
        }}
        className="absolute w-[980px] h-[980px] rounded-full blur-3xl pointer-events-none"
      />

      {/* 高醫校徽主視覺 */}
      <div
        style={{
          transform: `scale(${interpolate(logoSpring, [0, 1], [0.55, 1])}) translateY(${interpolate(
            logoSpring,
            [0, 1],
            [40, 0]
          )}px)`,
          opacity: interpolate(logoSpring, [0, 0.3, 1], [0, 1, 1]),
        }}
        className="relative mb-10"
      >
        <div className="p-7 rounded-[52px] bg-white/10 backdrop-blur-xl border border-white/20 shadow-[0_28px_80px_rgba(0,0,0,0.45)]">
          <KmuLogo size={230} />
        </div>
      </div>

      {/* App 名稱與標語 */}
      <div
        style={{
          transform: `translateY(${interpolate(titleSpring, [0, 1], [36, 0])}px)`,
          opacity: titleSpring,
        }}
        className="text-center px-10"
      >
        <h1 className="text-[84px] font-extrabold text-white tracking-tight leading-none drop-shadow-md">
          Ikmu Plus
        </h1>
        <p className="text-[36px] font-semibold text-[#D6E7FF] mt-5 tracking-wide">
          高醫人的校園行動助手
        </p>
      </div>

      {/* 封閉測試徽章 */}
      <div
        style={{
          transform: `translateY(${interpolate(badgeSpring, [0, 1], [24, 0])}px)`,
          opacity: badgeSpring,
        }}
        className="mt-12 inline-flex items-center gap-3 px-7 py-3 rounded-full bg-white/15 backdrop-blur-md border border-white/25 shadow-lg"
      >
        <span className="w-3 h-3 rounded-full bg-[#7ADBB6] shadow-[0_0_12px_#7ADBB6]" />
        <span className="text-[26px] font-bold text-white tracking-wider">
          Material 3 全新體驗 · 封閉測試開跑
        </span>
      </div>
    </AbsoluteFill>
  );
};
