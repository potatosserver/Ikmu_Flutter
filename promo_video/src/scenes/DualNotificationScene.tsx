import React from 'react';
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { Clock, MapPin, Sun } from 'lucide-react';
import { AndroidPhone } from '../components/AndroidPhone';
import { AppBottomNav } from '../components/AppBottomNav';
import { SmartWatch, WatchStage } from '../components/SmartWatch';
import { TitleCard } from '../components/TitleCard';
import {
  APP_DATE,
  NOTIFICATION_DATA,
  TIME_INITIAL,
  TIME_TRIGGER,
} from '../constants';

/**
 * Scene 4: 核心亮點 — 8:59 -> 9:00 手機與智慧型手錶雙端通知連動 (15.5s - 22.5s, 420 frames)
 * - 手機狀態列與手錶錶面同步從 8:59 跳轉為 9:00
 * - 手機端以 spring() 滑出 Android Heads-up 通知橫幅（並模擬手指點擊跳轉）
 * - 手錶端兩段式通知轉場：1. 純黑底 App 圖示 +「新消息」+「Ikmu Plus」 -> 2. 完整通知卡 +「忽略」按鈕
 */
export const DualNotificationScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const triggerFrame = 72; // 8:59 -> 9:00 同步跳轉點
  const watchPromptFrame = 102; // 手錶進入第一段「新消息」過場
  const watchCardFrame = 186; // 手錶進入第二段「完整通知卡片」

  const isNineOClock = frame >= triggerFrame;
  const currentTime = isNineOClock ? TIME_TRIGGER : TIME_INITIAL;

  let watchStage: WatchStage = 'face';
  let watchStageStart = 0;
  if (frame >= watchCardFrame) {
    watchStage = 'card';
    watchStageStart = watchCardFrame;
  } else if (frame >= watchPromptFrame) {
    watchStage = 'prompt';
    watchStageStart = watchPromptFrame;
  }

  // 手錶進場動畫
  const watchEnter = spring({
    frame: Math.max(0, frame - 8),
    fps,
    config: { damping: 15, stiffness: 130, mass: 0.85 },
  });
  const watchY = interpolate(watchEnter, [0, 1], [120, 0]);
  const watchOpacity = interpolate(watchEnter, [0, 0.4, 1], [0, 1, 1]);

  // 9:00 跳轉瞬間的雙端同步脈衝光環
  const syncPulseProgress = interpolate(frame, [triggerFrame, triggerFrame + 36], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.out(Easing.cubic),
  });
  const syncPulseOpacity = interpolate(frame, [triggerFrame, triggerFrame + 8, triggerFrame + 36], [0, 0.8, 0], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });

  return (
    <AbsoluteFill className="flex flex-col items-center justify-between pt-20 pb-14">
      <TitleCard
        badge={`課前 10 分鐘提醒 · ${APP_DATE} ${currentTime}`}
        title="手機 × 手錶雙端同步"
        subtitle="準時推播上課教室與時間，重要課程絕不遲到"
        delay={4}
      />

      {/* 雙設備同框舞台 */}
      <div className="relative flex-1 w-full flex flex-col items-center justify-center gap-6 mt-2">
        {/* 同步脈衝光暈 */}
        {syncPulseOpacity > 0.01 && (
          <div
            style={{
              opacity: syncPulseOpacity,
              transform: `scale(${0.7 + syncPulseProgress * 0.7})`,
              background:
                'radial-gradient(circle, rgba(122,219,182,0.45) 0%, rgba(21,101,192,0.22) 50%, transparent 72%)',
            }}
            className="absolute w-[760px] h-[760px] rounded-full blur-2xl pointer-events-none"
          />
        )}

        {/* 上半部：擬真 Android 手機（展示狀態列 8:59 -> 9:00 與 Heads-up 浮動通知） */}
        <div className="relative z-10 -mb-14">
          <AndroidPhone
            time={currentTime}
            showNotification={isNineOClock}
            notificationStartFrame={triggerFrame}
            screenWidth={400}
            screenHeight={660}
            scale={1.08}
          >
            <div className="relative flex-1 bg-[#F1F4F9] px-4 pt-3 flex flex-col gap-3">
              {/* 簡潔首頁背景 */}
              <div className="rounded-[20px] bg-white p-4 flex flex-col gap-3">
                <div className="flex items-center justify-between">
                  <div>
                    <div className="text-[15px] font-bold text-[#181C20]">歡迎回來，林小明</div>
                    <div className="text-[11.5px] text-[#444A54]">今日日期：{APP_DATE} (三)</div>
                  </div>
                  <div className="px-2.5 py-1 rounded-full bg-[#D6E7FF] text-[#001C3A] text-[11px] font-bold">
                    {currentTime}
                  </div>
                </div>
                <div className="rounded-[14px] bg-[#D6E7FF]/55 px-3 py-2.5 flex items-center gap-2.5">
                  <div className="w-9 h-9 rounded-[11px] bg-[#1565C0] text-white flex items-center justify-center shrink-0">
                    <Clock size={18} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="text-[10.5px] font-bold text-[#1565C0]">
                      {isNineOClock ? '即將上課 · 10 分鐘後' : '下一堂課 · 11 分鐘後'}
                    </div>
                    <div className="text-[13.5px] font-bold text-[#181C20]">
                      {NOTIFICATION_DATA.title}
                    </div>
                    <div className="text-[11px] text-[#444A54] flex items-center gap-1">
                      <MapPin size={11} />
                      <span>
                        {NOTIFICATION_DATA.timeRange} · {NOTIFICATION_DATA.classroom}
                      </span>
                    </div>
                  </div>
                </div>
              </div>

              <div className="rounded-[20px] bg-white p-4 flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-11 h-11 rounded-[14px] bg-[#D6E7FF] text-[#001C3A] flex items-center justify-center">
                    <Sun size={22} />
                  </div>
                  <div>
                    <div className="text-[14px] font-bold text-[#181C20]">27°C 晴朗</div>
                    <div className="text-[11px] text-[#444A54]">高雄市三民區 · 高醫校區</div>
                  </div>
                </div>
                <span className="text-[11px] font-semibold text-[#1B7F5C] bg-[#C6F1DE] px-2.5 py-1 rounded-full">
                  提醒已啟用
                </span>
              </div>
            </div>

            <AppBottomNav activeTab="home" />
          </AndroidPhone>
        </div>

        {/* 下半部：純程式碼繪製方圓形智慧型手錶（大特寫） */}
        <div
          style={{
            transform: `translateY(${watchY}px)`,
            opacity: watchOpacity,
          }}
          className="relative z-20 mt-4"
        >
          <SmartWatch
            isNineOClock={isNineOClock}
            stage={watchStage}
            stageStartFrame={watchStageStart}
            scale={1.34}
          />
        </div>
      </div>
    </AbsoluteFill>
  );
};
