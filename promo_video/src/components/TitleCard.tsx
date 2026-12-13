import React from 'react';
import { interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';

interface TitleCardProps {
  badge: string;
  title: string;
  subtitle: string;
  delay?: number;
}

/**
 * 場景頂部動態字卡（含 spring 彈入）
 */
export const TitleCard: React.FC<TitleCardProps> = ({
  badge,
  title,
  subtitle,
  delay = 0,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const progress = spring({
    frame: Math.max(0, frame - delay),
    fps,
    config: { damping: 16, stiffness: 160, mass: 0.8 },
  });

  const translateY = interpolate(progress, [0, 1], [28, 0]);
  const opacity = interpolate(progress, [0, 1], [0, 1]);

  return (
    <div
      style={{
        transform: `translateY(${translateY}px)`,
        opacity,
      }}
      className="flex flex-col items-center text-center px-10 z-30"
    >
      <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-white/15 backdrop-blur-md border border-white/25 mb-3">
        <span className="w-2 h-2 rounded-full bg-[#7ADBB6]" />
        <span className="text-[22px] font-semibold text-[#D6E7FF] tracking-wide">
          {badge}
        </span>
      </div>
      <h2 className="text-[54px] font-bold text-white leading-tight tracking-tight drop-shadow-sm">
        {title}
      </h2>
      <p className="text-[27px] font-medium text-[#CBD5E1] mt-2 leading-snug">
        {subtitle}
      </p>
    </div>
  );
};
