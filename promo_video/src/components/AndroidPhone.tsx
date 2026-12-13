import React from 'react';
import { interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { AppIconBadge } from './KmuLogo';
import { NOTIFICATION_DATA } from '../constants';

interface AndroidPhoneProps {
  /** 左側狀態列顯示時間，預設 8:59 */
  time: string;
  /** 是否顯示頂部 Android 浮動通知橫幅 */
  showNotification?: boolean;
  /** 通知觸發的本地 frame */
  notificationStartFrame?: number;
  /** 自訂通知標題（預設為課前提醒標題） */
  notificationTitle?: string;
  /** 自訂通知內文（預設為課前提醒內文） */
  notificationBody?: string;
  /** 螢幕內部寬度（邏輯像素） */
  screenWidth?: number;
  /** 螢幕內部高度（邏輯像素） */
  screenHeight?: number;
  /** 整體縮放 */
  scale?: number;
  /** 疊加在通知橫幅之上的最上層覆蓋物（例如點擊通知的模擬手指） */
  overlay?: React.ReactNode;
  children: React.ReactNode;
}

/**
 * 擬真 Android 旗艦機外殼：
 * - 深色金屬感圓角外殼、極窄螢幕黑邊、立體陰影
 * - 頂部居中圓形挖孔前鏡頭
 * - 乾淨狀態列（左時間、右 Wi-Fi 滿格 + 100% 電量）
 * - 螢幕底部系統手勢指示條
 * - 支援 Android Heads-up 浮動通知橫幅
 */
export const AndroidPhone: React.FC<AndroidPhoneProps> = ({
  time,
  showNotification = false,
  notificationStartFrame = 0,
  notificationTitle = NOTIFICATION_DATA.title,
  notificationBody = NOTIFICATION_DATA.body,
  screenWidth = 400,
  screenHeight = 840,
  scale = 1,
  overlay,
  children,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const notifDt = Math.max(0, frame - notificationStartFrame);
  const notifSpring = showNotification
    ? spring({
        frame: notifDt,
        fps,
        config: { damping: 14, stiffness: 185, mass: 0.78 },
      })
    : 0;

  const notifTranslateY = interpolate(notifSpring, [0, 1], [-140, 0]);
  const notifOpacity = interpolate(notifSpring, [0, 0.25, 1], [0, 1, 1]);

  // 通知彈出瞬間的輕微震動感
  const shakeX =
    showNotification && notifDt >= 0 && notifDt < 18
      ? Math.sin(notifDt * 1.9) * interpolate(notifDt, [0, 18], [4, 0])
      : 0;

  return (
    <div
      style={{
        transform: `scale(${scale}) translateX(${shakeX}px)`,
        transformOrigin: 'center center',
      }}
      className="relative select-none"
    >
      {/* 右側金屬實體按鍵（音量鍵 + 電源鍵） */}
      <div
        className="absolute -right-[5px] top-[155px] w-[5px] h-[68px] rounded-r-md"
        style={{
          background: 'linear-gradient(180deg, #475569 0%, #1E293B 50%, #334155 100%)',
        }}
      />
      <div
        className="absolute -right-[5px] top-[248px] w-[5px] h-[44px] rounded-r-md"
        style={{
          background: 'linear-gradient(180deg, #475569 0%, #1E293B 50%, #334155 100%)',
        }}
      />

      {/* 深色金屬外框 */}
      <div
        className="relative p-[11px] rounded-[56px]"
        style={{
          background:
            'linear-gradient(145deg, #4B5563 0%, #1F2937 22%, #111827 55%, #374151 88%, #1E293B 100%)',
          boxShadow:
            '0 38px 90px rgba(0, 0, 0, 0.62), 0 12px 30px rgba(0, 0, 0, 0.42), inset 0 1px 2px rgba(255, 255, 255, 0.35)',
        }}
      >
        {/* 極窄螢幕黑邊 */}
        <div
          style={{ width: screenWidth, height: screenHeight }}
          className="relative rounded-[45px] bg-[#F1F4F9] overflow-hidden ring-[3px] ring-black flex flex-col"
        >
          {/* 系統狀態列（避開居中挖孔前鏡頭） */}
          <div className="relative z-40 h-[44px] px-7 flex items-center justify-between shrink-0 bg-transparent">
            {/* 左側：時間 */}
            <span className="text-[14px] font-bold text-[#181C20] tracking-tight tabular-nums">
              {time}
            </span>

            {/* 居中圓形挖孔前鏡頭 */}
            <div
              className="absolute left-1/2 -translate-x-1/2 top-[11px] w-[20px] h-[20px] rounded-full bg-[#090B0E] flex items-center justify-center"
              style={{
                boxShadow: 'inset 0 0 3px rgba(255,255,255,0.18), 0 0 0 1.5px #1E293B',
              }}
            >
              <div className="w-[7px] h-[7px] rounded-full bg-[#1E3A5F]/80" />
            </div>

            {/* 右側：乾淨 Wi-Fi 滿格 + 電量 100% */}
            <div className="flex items-center gap-2 text-[#181C20]">
              {/* Wi-Fi 滿格 SVG */}
              <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 18.5a1.75 1.75 0 1 0 0 3.5 1.75 1.75 0 0 0 0-3.5Zm-4.95-2.6a7 7 0 0 1 9.9 0l1.42-1.42a9 9 0 0 0-12.74 0l1.42 1.42Zm-3.54-3.54a12 12 0 0 1 16.98 0l1.42-1.42a14 14 0 0 0-19.82 0l1.42 1.42Z" />
              </svg>
              {/* 100% 電量 */}
              <div className="flex items-center gap-1">
                <span className="text-[11px] font-bold tabular-nums leading-none">100%</span>
                <div className="flex items-center">
                  <div className="w-[21px] h-[11px] rounded-[3px] border-[1.5px] border-[#181C20] p-[1.5px] flex items-center">
                    <div className="w-full h-full rounded-[1px] bg-[#181C20]" />
                  </div>
                  <div className="w-[2px] h-[5px] rounded-r-[1px] bg-[#181C20] ml-[1px]" />
                </div>
              </div>
            </div>
          </div>

          {/* App 內容區 */}
          <div className="relative flex-1 flex flex-col overflow-hidden">
            {children}
          </div>

          {/* Android Heads-up 浮動通知橫幅 */}
          {showNotification && notifOpacity > 0.01 && (
            <div
              style={{
                transform: `translateY(${notifTranslateY}px)`,
                opacity: notifOpacity,
              }}
              className="absolute top-[46px] left-3 right-3 z-50 rounded-[22px] bg-white/95 backdrop-blur-xl px-4 py-3.5 border border-[#DCE3ED]"
              // 立體陰影
            >
              <div
                className="flex items-center gap-3"
                style={{
                  filter: 'drop-shadow(0 1px 1px rgba(0,0,0,0.04))',
                }}
              >
                <AppIconBadge size={42} className="ring-1 ring-[#E2E8F0]" />
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-1.5 min-w-0">
                      <span className="text-[11px] font-bold text-[#1565C0] truncate">
                        {NOTIFICATION_DATA.appName}
                      </span>
                      <span className="text-[10px] text-[#64748B]">•</span>
                      <span className="text-[11px] text-[#64748B]">
                        {NOTIFICATION_DATA.timestamp}
                      </span>
                    </div>
                  </div>
                  <div className="text-[14px] font-bold text-[#181C20] leading-snug mt-0.5 truncate">
                    {notificationTitle}
                  </div>
                  <div className="text-[12.5px] font-medium text-[#444A54] leading-snug truncate">
                    {notificationBody}
                  </div>
                </div>
              </div>
            </div>
          )}

          {/* 最上層覆蓋物（如點擊通知橫幅時的模擬手指） */}
          {overlay && (
            <div className="pointer-events-none absolute inset-0 z-[70]">
              {overlay}
            </div>
          )}

          {/* 螢幕底部系統手勢指示條（自然疊加於 App 底部導覽列下方） */}
          <div className="pointer-events-none absolute bottom-[7px] left-1/2 -translate-x-1/2 z-50">
            <div className="w-[128px] h-[4.5px] rounded-full bg-[#181C20]/75" />
          </div>
        </div>
      </div>
    </div>
  );
};
