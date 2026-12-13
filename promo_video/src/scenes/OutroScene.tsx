import React from 'react';
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { ChevronDown } from 'lucide-react';
import { KmuLogo } from '../components/KmuLogo';

const FEATURE_PILLS = ['馬卡龍週課表', '雙端課前提醒', 'IRS 即時答題', 'QR 掃碼點名'];

/**
 * Scene 6: 封閉測試招募結尾 CTA (27.5s - 32.0s, 270 frames)
 * - 無 QR Code
 * - 清楚呈現「封閉測試招募中」與「點擊下方連結」+ 柔和向下箭頭動態
 */
export const OutroScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const logoSpring = spring({
    frame: Math.max(0, frame - 6),
    fps,
    config: { damping: 14, stiffness: 130, mass: 0.85 },
  });

  const ctaSpring = spring({
    frame: Math.max(0, frame - 28),
    fps,
    config: { damping: 15, stiffness: 140, mass: 0.8 },
  });

  const arrowSpring = spring({
    frame: Math.max(0, frame - 52),
    fps,
    config: { damping: 14, stiffness: 120, mass: 0.8 },
  });

  // 柔和上下循環浮動箭頭
  const arrowBob = Math.sin(frame / 11) * 12;

  return (
    <AbsoluteFill className="flex flex-col items-center justify-center px-12 text-center overflow-hidden">
      {/* 柔和背景光暈 */}
      <div
        style={{
          background:
            'radial-gradient(circle, rgba(21,101,192,0.5) 0%, rgba(27,127,92,0.22) 48%, transparent 72%)',
        }}
        className="absolute w-[960px] h-[960px] rounded-full blur-3xl pointer-events-none"
      />

      {/* 品牌 Logo 與名稱 */}
      <div
        style={{
          transform: `scale(${interpolate(logoSpring, [0, 1], [0.7, 1])})`,
          opacity: logoSpring,
        }}
        className="flex flex-col items-center"
      >
        <div className="p-6 rounded-[44px] bg-white/12 backdrop-blur-xl border border-white/25 shadow-2xl mb-7">
          <KmuLogo size={180} />
        </div>
        <h2 className="text-[72px] font-extrabold text-white tracking-tight leading-none">
          Ikmu Plus
        </h2>
        <p className="text-[28px] font-medium text-[#CBD5E1] mt-3">
          高雄醫學大學行動查詢系統
        </p>

        {/* 功能亮點標籤 */}
        <div className="flex flex-wrap items-center justify-center gap-3 mt-8 max-w-[780px]">
          {FEATURE_PILLS.map((pill) => (
            <span
              key={pill}
              className="px-5 py-2 rounded-full bg-white/12 border border-white/20 text-[22px] font-semibold text-[#D6E7FF]"
            >
              {pill}
            </span>
          ))}
        </div>
      </div>

      {/* 封閉測試招募中主視覺卡片（無 QR Code） */}
      <div
        style={{
          transform: `translateY(${interpolate(ctaSpring, [0, 1], [40, 0])}px)`,
          opacity: ctaSpring,
        }}
        className="mt-14 w-full max-w-[780px] rounded-[36px] bg-white/12 backdrop-blur-xl border border-white/25 px-10 py-11 shadow-[0_24px_70px_rgba(0,0,0,0.42)]"
      >
        <div className="inline-flex items-center gap-2.5 px-5 py-1.5 rounded-full bg-[#1B7F5C]/30 border border-[#7ADBB6]/50 mb-5">
          <span className="w-2.5 h-2.5 rounded-full bg-[#7ADBB6] shadow-[0_0_10px_#7ADBB6]" />
          <span className="text-[22px] font-bold text-[#C6F1DE] tracking-wider">
            CLOSED BETA
          </span>
        </div>

        <div className="text-[64px] font-extrabold text-white leading-tight tracking-tight">
          封閉測試招募中
        </div>

        <div className="text-[36px] font-bold text-[#9CC7FF] mt-5 tracking-wide">
          點擊下方連結
        </div>
      </div>

      {/* 柔和向下箭頭動態 */}
      <div
        style={{
          transform: `translateY(${arrowBob}px)`,
          opacity: arrowSpring,
        }}
        className="mt-12 flex flex-col items-center text-[#9CC7FF]"
      >
        <ChevronDown size={56} strokeWidth={2.5} className="opacity-50 -mb-6" />
        <ChevronDown size={56} strokeWidth={2.8} />
      </div>
    </AbsoluteFill>
  );
};
