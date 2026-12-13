import React from 'react';
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import { BellRing, BookOpen, Clock, GraduationCap, Image as ImageIcon, MapPin, User } from 'lucide-react';
import { AndroidPhone } from '../components/AndroidPhone';
import { AppBottomNav } from '../components/AppBottomNav';
import { TitleCard } from '../components/TitleCard';
import { TouchCursor } from '../components/TouchCursor';
import {
  APP_DATE,
  DEMO_SCHEDULE_COURSES,
  NOTIFICATION_DATA,
  TIME_INITIAL,
} from '../constants';

const PERIODS = [
  { num: '1', start: '08:10', end: '09:00' },
  { num: '2', start: '09:10', end: '10:00' },
  { num: '3', start: '10:10', end: '11:00' },
  { num: '4', start: '11:10', end: '12:00' },
  { num: '5', start: '13:10', end: '14:00' },
  { num: '6', start: '14:10', end: '15:00' },
  { num: '7', start: '15:10', end: '16:00' },
];

const WEEKDAYS = [
  { num: 1, label: '週一' },
  { num: 2, label: '週二' },
  { num: 3, label: '週三' }, // 今日 10/21 高亮
  { num: 4, label: '週四' },
  { num: 5, label: '週五' },
];

/**
 * Scene 3: 週課表視覺化 (10.5s - 15.5s, 300 frames)
 * - 100% 忠實還原真實「我的課表」介面（115-1 / 15 門課 / 總學分 25、居中課程卡與教室膠囊）
 * - 週三 (10/21) 膠囊高亮，模擬手指點擊「管理學概論」滑出課程詳情 BottomSheet
 */
export const ScheduleScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const tapFrame = 105;

  // 模擬手指移動至週三第 2-4 節「管理學概論」
  const cursorOpacity = interpolate(frame, [40, 56, 155, 175], [0, 1, 1, 0], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });
  const cursorX = interpolate(frame, [45, 95], [300, 224], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.out(Easing.cubic),
  });
  const cursorY = interpolate(frame, [45, 95], [580, 320], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.out(Easing.cubic),
  });

  // 點擊後滑出 BottomSheet
  const sheetSpring = spring({
    frame: Math.max(0, frame - (tapFrame + 8)),
    fps,
    config: { damping: 16, stiffness: 165, mass: 0.8 },
  });
  const sheetY = interpolate(sheetSpring, [0, 1], [320, 0]);
  const scrimOpacity = interpolate(sheetSpring, [0, 1], [0, 0.35]);

  const rowHeight = 72;

  return (
    <AbsoluteFill className="flex flex-col items-center justify-start pt-20">
      <TitleCard
        badge={`智慧週課表 · ${APP_DATE}`}
        title="馬卡龍色課表一指掌握"
        subtitle="零重複配色方塊，點擊即看教室與提醒設定"
        delay={4}
      />

      <div className="flex-1 flex items-center justify-center w-full">
        <AndroidPhone time={TIME_INITIAL} scale={1.24}>
          <div className="relative flex-1 flex flex-col bg-[#F1F4F9] overflow-hidden">
            {/* 主頁面內容區 */}
            <div className="relative flex-1 flex flex-col overflow-hidden">
            {/* 真實 AppBar：居中標題 + 右側匯出圖片圖示 */}
            <div className="relative px-4 py-2 flex items-center justify-center bg-[#F1F4F9]">
              <span className="text-[18px] font-bold text-[#181C20]">我的課表</span>
              <div className="absolute right-4 text-[#181C20]">
                <ImageIcon size={20} strokeWidth={2} />
              </div>
            </div>

            {/* 學期與學分統計白底圓角膠囊列（忠實還原真實介面） */}
            <div className="mx-3 mb-2 px-3 py-2 rounded-[18px] bg-white flex items-center justify-between shadow-[0_1px_2px_rgba(0,0,0,0.03)]">
              <div className="flex items-center gap-2">
                <span className="px-2.5 py-0.5 rounded-full bg-[#E4EAF2] text-[#181C20] text-[11.5px] font-bold">
                  115-1
                </span>
                <span className="flex items-center gap-1 text-[12px] font-semibold text-[#444A54]">
                  <BookOpen size={13} />
                  15 門課
                </span>
              </div>
              <span className="px-2.5 py-0.5 rounded-full bg-[#D6E7FF] text-[#001C3A] text-[11.5px] font-bold flex items-center gap-1">
                <GraduationCap size={13} />
                總學分 25
              </span>
            </div>

            {/* 星期表頭（週三 10/21 高亮） */}
            <div className="flex items-center px-1.5 py-1.5 bg-[#F1F4F9] border-b border-[#DCE3ED]">
              <div className="w-[40px] shrink-0" />
              {WEEKDAYS.map((d) => {
                const isToday = d.num === 3;
                return (
                  <div key={d.num} className="flex-1 flex items-center justify-center">
                    <span
                      className={`px-2.5 py-1 rounded-full text-[12px] font-bold ${
                        isToday
                          ? 'bg-[#D6E7FF] text-[#001C3A]'
                          : 'text-[#444A54]'
                      }`}
                    >
                      {d.label}
                    </span>
                  </div>
                );
              })}
            </div>

            {/* 課表網格 */}
            <div className="relative flex-1 flex px-1.5 pt-1 bg-white/60 overflow-hidden">
              {/* 左側節次時間欄 */}
              <div className="w-[40px] shrink-0 flex flex-col">
                {PERIODS.map((p) => (
                  <div
                    key={p.num}
                    style={{ height: rowHeight }}
                    className="flex flex-col items-center justify-center text-[#444A54]"
                  >
                    <span className="text-[12.5px] font-bold text-[#181C20]">{p.num}</span>
                    <span className="text-[8.5px] leading-tight">{p.start}</span>
                    <span className="text-[8.5px] leading-tight">{p.end}</span>
                  </div>
                ))}
              </div>

              {/* 5 欄課程區塊 */}
              <div className="relative flex-1 grid grid-cols-5">
                {[1, 2, 3, 4, 5].map((day) => (
                  <div
                    key={day}
                    className={`relative border-l border-[#E4EAF2] ${
                      day === 3 ? 'bg-[#D6E7FF]/15' : ''
                    }`}
                  >
                    {DEMO_SCHEDULE_COURSES.filter((c) => c.weekday === day).map((course) => {
                      const top = (course.startPeriod - 1) * rowHeight + 3;
                      const height = course.span * rowHeight - 6;
                      const isTarget = course.id === 'mgmt';
                      return (
                        <div
                          key={course.id}
                          style={{
                            top,
                            height,
                            backgroundColor: course.bgColor,
                            color: course.textColor,
                            borderColor: isTarget ? '#1565C0' : course.borderColor,
                          }}
                          className={`absolute left-[2.5px] right-[2.5px] rounded-[12px] border px-1 py-1.5 flex flex-col items-center justify-center text-center gap-1 ${
                            isTarget ? 'border-[1.8px] shadow-sm' : ''
                          }`}
                        >
                          <div className="text-[10px] font-bold leading-tight line-clamp-3">
                            {course.name}
                          </div>
                          <div className="text-[9px] font-medium opacity-80 leading-none">
                            {course.teacher}
                          </div>
                          <div
                            style={{ backgroundColor: course.pillBg }}
                            className="px-1.5 py-[2px] rounded-full text-[8.5px] font-bold leading-none"
                          >
                            {course.room}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                ))}
              </div>
            </div>

            <TouchCursor
              x={cursorX}
              y={cursorY}
              tapFrame={tapFrame}
              opacity={cursorOpacity}
            />
            </div>

            <AppBottomNav activeTab="schedule" />

            {/* BottomSheet 背景遮罩（完整覆蓋底部導覽列，僅保留系統手勢條在最上層） */}
            {scrimOpacity > 0.01 && (
              <div
                style={{ opacity: scrimOpacity }}
                className="absolute inset-0 bg-black z-30"
              />
            )}

            {/* M3 課程詳情 BottomSheet（覆蓋底部導覽列） */}
            {sheetSpring > 0.01 && (
              <div
                style={{ transform: `translateY(${sheetY}px)` }}
                className="absolute left-0 right-0 bottom-0 z-40 rounded-t-[28px] bg-[#F1F4F9] px-5 pt-3 pb-9 shadow-2xl"
              >
                <div className="w-10 h-1 rounded-full bg-[#444A54]/30 mx-auto mb-3.5" />
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <div className="text-[18px] font-bold text-[#181C20]">
                      {NOTIFICATION_DATA.title}
                    </div>
                    <div className="text-[12px] text-[#444A54] mt-0.5">
                      週三 ({APP_DATE}) · 第 2–4 節
                    </div>
                  </div>
                  <span className="px-2.5 py-1 rounded-full bg-[#C6F1DE] text-[#002116] text-[11px] font-bold flex items-center gap-1">
                    <BellRing size={12} />
                    課前 10 分鐘提醒
                  </span>
                </div>

                <div className="mt-3.5 rounded-[16px] bg-white p-3.5 flex flex-col gap-2 text-[12.5px] text-[#181C20]">
                  <div className="flex items-center gap-2.5">
                    <Clock size={15} className="text-[#1565C0]" />
                    <span className="font-medium">{NOTIFICATION_DATA.timeRange}</span>
                  </div>
                  <div className="flex items-center gap-2.5">
                    <MapPin size={15} className="text-[#1565C0]" />
                    <span className="font-medium">教室：{NOTIFICATION_DATA.classroom}</span>
                  </div>
                  <div className="flex items-center gap-2.5">
                    <User size={15} className="text-[#1565C0]" />
                    <span className="font-medium">授課教師：{NOTIFICATION_DATA.instructor}</span>
                  </div>
                </div>
              </div>
            )}
          </div>
        </AndroidPhone>
      </div>
    </AbsoluteFill>
  );
};
