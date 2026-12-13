import React from 'react';
import { Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { APP_DATE, APP_WEEKDAY_EN, NOTIFICATION_DATA } from '../constants';
import { AppIconBadge } from './KmuLogo';

export type WatchStage = 'face' | 'prompt' | 'card';

interface SmartWatchProps {
  /** 是否已跳轉至 9:00 */
  isNineOClock: boolean;
  /** 當前通知階段：face(錶盤) -> prompt(新消息過場) -> card(完整通知展開) */
  stage: WatchStage;
  /** 階段切換開始的本地 frame（用於 spring 過渡） */
  stageStartFrame?: number;
  scale?: number;
}

/** 3x5 俄羅斯方塊像素數字點陣（忠實還原參考影片錶盤風格） */
const PIXEL_DIGITS: Record<string, number[][]> = {
  '0': [
    [1, 1, 1],
    [1, 0, 1],
    [1, 0, 1],
    [1, 0, 1],
    [1, 1, 1],
  ],
  '5': [
    [1, 1, 1],
    [1, 0, 0],
    [1, 1, 1],
    [0, 0, 1],
    [1, 1, 1],
  ],
  '8': [
    [1, 1, 1],
    [1, 0, 1],
    [1, 1, 1],
    [1, 0, 1],
    [1, 1, 1],
  ],
  '9': [
    [1, 1, 1],
    [1, 0, 1],
    [1, 1, 1],
    [0, 0, 1],
    [1, 1, 1],
  ],
};

const PixelDigit: React.FC<{ digit: string; color: string; cellSize?: number }> = ({
  digit,
  color,
  cellSize = 14,
}) => {
  const matrix = PIXEL_DIGITS[digit] ?? PIXEL_DIGITS['0'];
  return (
    <div
      style={{
        display: 'grid',
        gridTemplateColumns: `repeat(3, ${cellSize}px)`,
        gap: 3,
      }}
    >
      {matrix.flatMap((row, r) =>
        row.map((cell, c) => (
          <div
            key={`${r}-${c}`}
            style={{
              width: cellSize,
              height: cellSize,
              borderRadius: 3.5,
              backgroundColor: cell ? color : 'transparent',
              boxShadow: cell ? 'inset 0 1px 2px rgba(255,255,255,0.35)' : 'none',
            }}
          />
        ))
      )}
    </div>
  );
};

/**
 * 純 HTML/CSS/SVG 繪製方圓形深色錶框智慧型手錶（忠實還原參考影片）
 */
export const SmartWatch: React.FC<SmartWatchProps> = ({
  isNineOClock,
  stage,
  stageStartFrame = 0,
  scale = 1,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const dt = Math.max(0, frame - stageStartFrame);
  const stageSpring = spring({
    frame: dt,
    fps,
    config: { damping: 16, stiffness: 170, mass: 0.75 },
  });

  const hours = isNineOClock ? ['0', '9'] : ['0', '8'];
  const mins = isNineOClock ? ['0', '0'] : ['5', '9'];

  // 底部裝飾俄羅斯方塊色塊
  const tetrisBottom = [
    ['transparent', '#A855F7', 'transparent', 'transparent', '#22C55E', '#22C55E', 'transparent', '#EF4444', 'transparent', '#3B82F6'],
    ['#A855F7', '#A855F7', '#A855F7', '#22C55E', '#22C55E', '#F97316', '#EF4444', '#EF4444', '#3B82F6', '#3B82F6'],
    ['#EAB308', '#EAB308', '#22C55E', '#22C55E', '#F97316', '#F97316', '#F97316', '#3B82F6', '#3B82F6', '#38BDF8'],
  ];

  const promptScale = interpolate(stageSpring, [0, 1], [0.86, 1]);
  const promptOpacity = interpolate(dt, [0, 12], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.out(Easing.cubic),
  });

  const cardY = interpolate(stageSpring, [0, 1], [28, 0]);
  const cardOpacity = interpolate(dt, [0, 14], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.out(Easing.cubic),
  });

  return (
    <div
      style={{ transform: `scale(${scale})`, transformOrigin: 'center center' }}
      className="relative flex flex-col items-center select-none"
    >
      {/* 上方錶帶與金屬錶耳 */}
      <div className="w-[152px] h-[34px] rounded-t-[18px] bg-gradient-to-b from-[#2B303A] to-[#1A1E24] border-x border-t border-white/10 -mb-[10px] z-0" />

      {/* 方圓形深色錶框主體 */}
      <div
        className="relative z-10 p-[14px] rounded-[78px]"
        style={{
          width: 318,
          height: 362,
          background:
            'linear-gradient(145deg, #4B5563 0%, #1F242D 28%, #0C0E12 62%, #2D3440 100%)',
          boxShadow:
            '0 30px 70px rgba(0, 0, 0, 0.65), 0 8px 24px rgba(0, 0, 0, 0.45), inset 0 1.5px 2px rgba(255,255,255,0.32)',
        }}
      >
        {/* 黑色玻璃螢幕 */}
        <div className="relative w-full h-full rounded-[64px] bg-black overflow-hidden ring-2 ring-black flex flex-col items-center justify-center">
          {/* 螢幕弧面反光質感 */}
          <div
            className="pointer-events-none absolute inset-0 z-30 rounded-[64px]"
            style={{
              background:
                'linear-gradient(135deg, rgba(255,255,255,0.11) 0%, rgba(255,255,255,0.02) 32%, transparent 55%)',
            }}
          />

          {/* 階段 0：俄羅斯方塊像素錶盤 (08:59 -> 09:00, 10/21 WED) */}
          {stage === 'face' && (
            <div className="w-full h-full px-7 pt-5 pb-6 flex flex-col justify-between items-center">
              {/* 頂部綠色電量條 */}
              <div className="flex items-center gap-1">
                <div className="w-[34px] h-[13px] rounded-[4px] bg-[#22C55E] shadow-[0_0_8px_rgba(34,197,94,0.6)]" />
                <div className="w-[3px] h-[6px] rounded-r bg-[#22C55E]" />
              </div>

              {/* 中間：雙排大型像素時間 + 右側 10/21 WED 與愛心 */}
              <div className="w-full flex items-center justify-between px-1 mt-1">
                <div className="flex flex-col gap-3">
                  {/* 小時 08 -> 09 */}
                  <div className="flex items-center gap-3">
                    <PixelDigit digit={hours[0]} color="#F97316" cellSize={13} />
                    <PixelDigit
                      digit={hours[1]}
                      color={isNineOClock ? '#22C55E' : '#EF4444'}
                      cellSize={13}
                    />
                  </div>
                  {/* 分鐘 59 -> 00 */}
                  <div className="flex items-center gap-3">
                    <PixelDigit
                      digit={mins[0]}
                      color={isNineOClock ? '#F97316' : '#3B82F6'}
                      cellSize={13}
                    />
                    <PixelDigit
                      digit={mins[1]}
                      color={isNineOClock ? '#F97316' : '#22C55E'}
                      cellSize={13}
                    />
                  </div>
                </div>

                {/* 右側日期 10/21 WED 與像素愛心 */}
                <div className="flex flex-col items-end justify-between h-[150px] py-1">
                  <div className="text-right">
                    <div className="text-[22px] font-bold text-white leading-tight tracking-tight tabular-nums">
                      {APP_DATE}
                    </div>
                    <div className="text-[19px] font-semibold text-white/90 leading-tight">
                      {APP_WEEKDAY_EN}
                    </div>
                  </div>
                  {/* 粉紅像素愛心 */}
                  <div className="grid grid-cols-5 gap-[2px]">
                    {[
                      0, 1, 0, 1, 0,
                      1, 1, 1, 1, 1,
                      0, 1, 1, 1, 0,
                      0, 0, 1, 0, 0,
                    ].map((v, idx) => (
                      <div
                        key={idx}
                        className="w-[7px] h-[7px] rounded-[1.5px]"
                        style={{ backgroundColor: v ? '#FB7185' : 'transparent' }}
                      />
                    ))}
                  </div>
                </div>
              </div>

              {/* 底部彩色俄羅斯方塊裝飾 */}
              <div className="flex flex-col gap-[3px] mt-1">
                {tetrisBottom.map((row, rIdx) => (
                  <div key={rIdx} className="flex gap-[3px]">
                    {row.map((c, cIdx) => (
                      <div
                        key={cIdx}
                        style={{
                          width: 15,
                          height: 11,
                          borderRadius: 2.5,
                          backgroundColor: c,
                        }}
                      />
                    ))}
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* 階段 1（過場提示）：純黑背景居中顯示 App 圖示、「新消息」與「Ikmu Plus」 */}
          {stage === 'prompt' && (
            <div
              style={{
                transform: `scale(${promptScale})`,
                opacity: promptOpacity,
              }}
              className="flex flex-col items-center justify-center text-center px-6"
            >
              <AppIconBadge size={74} className="mb-5 shadow-lg" />
              <div className="text-[28px] font-bold text-white leading-tight tracking-wide">
                新消息
              </div>
              <div className="text-[22px] font-medium text-[#9CA3AF] mt-1.5">
                {NOTIFICATION_DATA.appName}
              </div>
            </div>
          )}

          {/* 階段 2（通知展開）：完整通知卡片 + 底部深灰圓角「忽略」按鈕 */}
          {stage === 'card' && (
            <div
              style={{
                transform: `translateY(${cardY}px)`,
                opacity: cardOpacity,
              }}
              className="w-full h-full px-6 pt-5 pb-6 flex flex-col justify-between"
            >
              <div className="flex flex-col">
                <div className="flex justify-center mb-3">
                  <AppIconBadge size={54} />
                </div>
                <div className="text-[23px] font-bold text-white leading-snug">
                  {NOTIFICATION_DATA.title}
                </div>
                <div className="text-[18px] font-medium text-[#E5E7EB] leading-snug mt-1">
                  {NOTIFICATION_DATA.body}
                </div>
                <div className="text-[16px] font-medium text-[#9CA3AF] mt-1.5">
                  {NOTIFICATION_DATA.timestamp}
                </div>
              </div>

              {/* 底部深灰圓角「忽略」按鈕 */}
              <div className="w-full py-3 rounded-full bg-[#262930] text-center text-[19px] font-semibold text-white">
                忽略
              </div>
            </div>
          )}
        </div>
      </div>

      {/* 下方錶帶與金屬錶耳 */}
      <div className="w-[152px] h-[34px] rounded-b-[18px] bg-gradient-to-t from-[#2B303A] to-[#1A1E24] border-x border-b border-white/10 -mt-[10px] z-0" />
    </div>
  );
};
