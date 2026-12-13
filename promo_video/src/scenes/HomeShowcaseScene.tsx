import React from 'react';
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import {
  Bell,
  Calendar,
  ChevronRight,
  Clock,
  Droplets,
  Globe,
  HelpCircle,
  Mail,
  QrCode,
  Sun,
  Thermometer,
  User,
  Wind,
} from 'lucide-react';
import { AndroidPhone } from '../components/AndroidPhone';
import { AppBottomNav } from '../components/AppBottomNav';
import { TitleCard } from '../components/TitleCard';
import { TouchCursor } from '../components/TouchCursor';
import { NOTIFICATION_DATA, TIME_INITIAL } from '../constants';

/**
 * Scene 2: 首頁總覽與即時校園資訊 (4.0s - 10.5s, 390 frames)
 * - 忠實還原 lib/features/home/pages/home_page.dart
 * - 模擬手指向下捲動瀏覽，再點擊底部「課表」分頁
 */
export const HomeShowcaseScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  // 手機進場動畫
  const phoneEnter = spring({
    frame,
    fps,
    config: { damping: 16, stiffness: 120, mass: 0.9 },
  });
  const phoneY = interpolate(phoneEnter, [0, 1], [220, 0]);
  const phoneOpacity = interpolate(phoneEnter, [0, 0.4, 1], [0, 1, 1]);

  // 模擬手指捲動首頁 (frame 95 -> 195)
  const scrollOffset = interpolate(frame, [95, 195], [0, -118], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.inOut(Easing.cubic),
  });

  // 手指游標移動軌跡：捲動 -> 移到底部導覽列「課表」(中間第3個 tab) -> 點擊並同步轉場
  const tapScheduleFrame = 358;
  const cursorOpacity = interpolate(frame, [75, 92, 376, 388], [0, 1, 1, 0], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });
  const cursorX = interpolate(frame, [95, 195, 250, 342], [220, 220, 220, 200], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.inOut(Easing.cubic),
  });
  const cursorY = interpolate(frame, [95, 195, 250, 342], [560, 390, 390, 792], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.inOut(Easing.cubic),
  });

  const activeTab = frame >= tapScheduleFrame + 4 ? 'schedule' : 'home';
  // 點擊課表瞬間同步平滑淡出首頁內容，與下一幕課表無縫銜接
  const contentTransitionOpacity = interpolate(
    frame,
    [tapScheduleFrame + 4, 388],
    [1, 0],
    {
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
      easing: Easing.out(Easing.cubic),
    }
  );
  const contentTransitionX = interpolate(
    frame,
    [tapScheduleFrame + 4, 388],
    [0, -28],
    {
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
      easing: Easing.out(Easing.cubic),
    }
  );

  const quickActions = [
    { label: '最新消息', Icon: Bell, bg: '#DBEAFE', fg: '#1565C0' },
    { label: '校園信箱', Icon: Mail, bg: '#D1FAE5', fg: '#1B7F5C' },
    { label: '常用網站', Icon: Globe, bg: '#E0E7FF', fg: '#3730A3' },
    { label: '行事曆', Icon: Calendar, bg: '#FEF3C7', fg: '#B45309' },
    { label: '我的課表', Icon: Clock, bg: '#FCE7F3', fg: '#BE185D' },
    { label: 'IRS 答題', Icon: HelpCircle, bg: '#EDE9FE', fg: '#6D28D9' },
  ];

  return (
    <AbsoluteFill className="flex flex-col items-center justify-start pt-20">
      <TitleCard
        badge="首頁總覽 · Material 3"
        title="校園資訊一目了然"
        subtitle="即時天氣 × 下一堂課 × 一鍵掃碼點名"
        delay={6}
      />

      <div
        style={{
          transform: `translateY(${phoneY}px)`,
          opacity: phoneOpacity,
        }}
        className="flex-1 flex items-center justify-center w-full"
      >
        <AndroidPhone time={TIME_INITIAL} scale={1.24}>
          {/* 可捲動首頁內容 */}
          <div className="relative flex-1 overflow-hidden bg-[#F1F4F9]">
            <div
              style={{
                transform: `translate(${contentTransitionX}px, ${scrollOffset}px)`,
                opacity: contentTransitionOpacity,
              }}
              className="px-4 pt-3 pb-6 flex flex-col gap-3.5"
            >
              {/* 歡迎卡片 + 整合式下一堂課橫幅 */}
              <div className="rounded-[20px] bg-white p-4 flex flex-col gap-3.5">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 rounded-full bg-[#D6E7FF] flex items-center justify-center text-[#001C3A] shrink-0">
                    <User size={24} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="text-[16px] font-bold text-[#181C20] leading-tight">
                      歡迎回來，林小明
                    </div>
                    <div className="text-[12px] text-[#444A54] mt-0.5">
                      學號：112000123
                    </div>
                  </div>
                  {/* QR 掃描點名按鈕 */}
                  <div className="w-10 h-10 rounded-full bg-[#D9E3F1] text-[#101D2B] flex items-center justify-center shrink-0">
                    <QrCode size={19} />
                  </div>
                </div>

                {/* 下一堂課整合橫幅 */}
                <div className="rounded-[14px] bg-[#DCE3ED]/60 px-3 py-2.5 flex items-center gap-2.5">
                  <div className="w-9 h-9 rounded-[11px] bg-[#D9E3F1] text-[#101D2B] flex items-center justify-center shrink-0">
                    <Clock size={18} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="text-[10.5px] font-bold text-[#1565C0]">
                      下一堂課 · 11 分鐘後
                    </div>
                    <div className="text-[13.5px] font-bold text-[#181C20] truncate">
                      {NOTIFICATION_DATA.title}
                    </div>
                    <div className="text-[11px] text-[#444A54]">
                      {NOTIFICATION_DATA.timeRange} · {NOTIFICATION_DATA.classroom}
                    </div>
                  </div>
                  <ChevronRight size={18} className="text-[#444A54]" />
                </div>
              </div>

              {/* 高雄天氣卡片 */}
              <div className="rounded-[20px] bg-white p-4 flex flex-col gap-3.5">
                <div className="flex items-center gap-2">
                  <Sun size={19} className="text-[#1565C0]" />
                  <span className="text-[15.5px] font-bold text-[#181C20]">高雄天氣</span>
                </div>
                <div className="flex items-center gap-3.5">
                  <div className="w-14 h-14 rounded-[16px] bg-[#D6E7FF] text-[#001C3A] flex items-center justify-center shrink-0">
                    <Sun size={30} />
                  </div>
                  <div className="flex-1">
                    <div className="flex items-baseline gap-2">
                      <span className="text-[28px] font-bold text-[#181C20] leading-none">
                        27°C
                      </span>
                      <span className="text-[14px] font-medium text-[#444A54]">晴朗</span>
                    </div>
                    <div className="text-[11.5px] text-[#444A54] mt-1">
                      高雄市三民區 · 高醫校區
                    </div>
                  </div>
                </div>
                {/* 濕度 / 風速 / 體感 */}
                <div className="rounded-[14px] bg-[#DCE3ED]/45 py-2.5 px-2 grid grid-cols-3 divide-x divide-[#C5CCD6]/70">
                  <div className="flex flex-col items-center gap-0.5">
                    <Droplets size={13} className="text-[#1565C0]" />
                    <span className="text-[10px] text-[#444A54]">濕度</span>
                    <span className="text-[12px] font-bold text-[#181C20]">64%</span>
                  </div>
                  <div className="flex flex-col items-center gap-0.5">
                    <Wind size={13} className="text-[#1565C0]" />
                    <span className="text-[10px] text-[#444A54]">風速</span>
                    <span className="text-[12px] font-bold text-[#181C20]">11 km/h</span>
                  </div>
                  <div className="flex flex-col items-center gap-0.5">
                    <Thermometer size={13} className="text-[#1565C0]" />
                    <span className="text-[10px] text-[#444A54]">體感</span>
                    <span className="text-[12px] font-bold text-[#181C20]">29°C</span>
                  </div>
                </div>
              </div>

              {/* 快速功能 3x2 */}
              <div className="flex flex-col gap-2">
                <span className="text-[14px] font-bold text-[#181C20] px-1">快速功能</span>
                <div className="grid grid-cols-3 gap-2.5">
                  {quickActions.map(({ label, Icon, bg, fg }) => (
                    <div
                      key={label}
                      className="rounded-[18px] bg-white py-3.5 px-2 flex flex-col items-center gap-2"
                    >
                      <div
                        style={{ backgroundColor: bg, color: fg }}
                        className="w-10 h-10 rounded-[13px] flex items-center justify-center"
                      >
                        <Icon size={20} />
                      </div>
                      <span className="text-[12px] font-semibold text-[#181C20]">{label}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>

            {/* 模擬手指觸控游標 */}
            <TouchCursor
              x={cursorX}
              y={cursorY}
              tapFrame={tapScheduleFrame}
              opacity={cursorOpacity}
            />
          </div>

          <AppBottomNav activeTab={activeTab} />
        </AndroidPhone>
      </div>
    </AbsoluteFill>
  );
};
