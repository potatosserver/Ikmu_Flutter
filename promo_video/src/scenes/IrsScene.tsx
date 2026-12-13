import React from 'react';
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';
import {
  ArrowLeft,
  Bell,
  BellRing,
  CheckCircle2,
  ChevronDown,
  Clock,
  GraduationCap,
  History,
  Search,
  ShieldCheck,
  Sparkles,
  Tv,
  User,
} from 'lucide-react';
import { AndroidPhone } from '../components/AndroidPhone';
import { AppBottomNav } from '../components/AppBottomNav';
import { TitleCard } from '../components/TitleCard';
import { TouchCursor } from '../components/TouchCursor';
import { IRS_NOTIFICATION_DATA, NOTIFICATION_DATA, TIME_TRIGGER } from '../constants';

/**
 * Scene 5: IRS 背景自動偵測與新題目即時通知 (22.5s - 27.5s, 300 frames)
 * - 前半段：忠實還原「IRS 背景自動偵測」設定介面，偵測到老師發題時立即從頂部跳出高優先級通知橫幅
 * - 後半段：模擬手指點擊通知橫幅，無縫跳轉進入真實「IRS 答題系統」介面（已訂閱 + 已連線 + 立即作答）
 */
export const IrsScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const notifTriggerFrame = 52; // 背景偵測到新題目，跳出通知橫幅
  const tapNotifFrame = 130; // 模擬手指點擊通知橫幅
  const enteredIrsPage = frame >= tapNotifFrame + 8;
  const tapOptionBFrame = 222; // 進入 IRS 答題系統後點擊選項 B
  const isOptionBSelected = frame >= tapOptionBFrame + 5;

  // 點擊通知後，IRS 答題系統平滑淡入
  const irsPageSpring = spring({
    frame: Math.max(0, frame - (tapNotifFrame + 8)),
    fps,
    config: { damping: 16, stiffness: 150, mass: 0.8 },
  });

  // 選中選項 B 後的送出回饋彈入
  const answeredSpring = spring({
    frame: Math.max(0, frame - (tapOptionBFrame + 8)),
    fps,
    config: { damping: 15, stiffness: 180, mass: 0.75 },
  });

  // 模擬手指兩段軌跡：
  // 1) 移至頂部「IRS 新題目通知」橫幅點擊 (frame 88 -> 130)
  // 2) 進入 IRS 答題系統後，移至選項 B 點擊 (frame 178 -> 222)
  const cursorOpacity =
    frame < 158
      ? interpolate(frame, [84, 98, 146, 158], [0, 1, 1, 0], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        })
      : interpolate(frame, [172, 186, 255, 272], [0, 1, 1, 0], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        });

  const cursorX =
    frame < 160
      ? interpolate(frame, [88, 124], [295, 200], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
          easing: Easing.out(Easing.cubic),
        })
      : interpolate(frame, [176, 214], [290, 156], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
          easing: Easing.out(Easing.cubic),
        });

  const cursorY =
    frame < 160
      ? interpolate(frame, [88, 124], [320, 86], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
          easing: Easing.out(Easing.cubic),
        })
      : interpolate(frame, [176, 214], [520, 678], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
          easing: Easing.out(Easing.cubic),
        });

  const showIrsHeadsUp = frame >= notifTriggerFrame && !enteredIrsPage;

  return (
    <AbsoluteFill className="flex flex-col items-center justify-start pt-20">
      <TitleCard
        badge="IRS 背景監控 · 即時發題通知"
        title="新題目出現，秒速推播提醒"
        subtitle="課前自動啟動背景偵測，點擊通知直達 IRS 答題"
        delay={4}
      />

      <div className="flex-1 flex items-center justify-center w-full">
        <AndroidPhone
          time={TIME_TRIGGER}
          showNotification={showIrsHeadsUp}
          notificationStartFrame={notifTriggerFrame}
          notificationTitle={IRS_NOTIFICATION_DATA.title}
          notificationBody={IRS_NOTIFICATION_DATA.body}
          scale={1.24}
          overlay={
            <TouchCursor
              x={cursorX}
              y={cursorY}
              tapFrame={frame < 160 ? tapNotifFrame : tapOptionBFrame}
              opacity={cursorOpacity}
            />
          }
        >
          {/* 頁面 A：真實「IRS 背景自動偵測」介面 */}
          {!enteredIrsPage ? (
            <div className="relative flex-1 flex flex-col bg-[#F7F9FC] px-4 pt-2 pb-4 gap-3 overflow-hidden">
              {/* AppBar */}
              <div className="flex items-center gap-3 py-1">
                <ArrowLeft size={20} className="text-[#181C20]" />
                <span className="text-[18px] font-bold text-[#181C20]">IRS 背景自動偵測</span>
              </div>

              {/* 綠色權限就緒卡片（忠實還原真實介面） */}
              <div className="rounded-[20px] bg-[#E8F6F0] border border-[#C6F1DE] p-3.5 flex flex-col gap-2.5">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2 text-[#1B7F5C] font-bold text-[13.5px]">
                    <ShieldCheck size={18} />
                    <span className="text-[#181C20]">背景偵測權限皆已就緒</span>
                  </div>
                  <span className="text-[12px] font-semibold text-[#1565C0]">檢視權限</span>
                </div>
                <div className="flex flex-col gap-1.5 items-start">
                  <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-lg bg-white border border-[#DCE3ED] text-[11.5px] font-semibold text-[#181C20]">
                    <CheckCircle2 size={13} className="text-[#1B7F5C]" />
                    <span>通知權限：已授權</span>
                  </div>
                  <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-lg bg-white border border-[#DCE3ED] text-[11.5px] font-semibold text-[#181C20]">
                    <CheckCircle2 size={13} className="text-[#1B7F5C]" />
                    <span>電池優化豁免：已授權</span>
                  </div>
                </div>
              </div>

              {/* IRS 與通知開關卡片 */}
              <div className="rounded-[20px] bg-white border border-[#DCE3ED] p-3.5 flex flex-col gap-2.5">
                <div className="text-[12px] font-bold text-[#1565C0]">IRS 與通知</div>
                <div className="flex items-center justify-between gap-2">
                  <div className="flex items-center gap-2.5">
                    <BellRing size={20} className="text-[#1565C0] shrink-0" />
                    <div>
                      <div className="text-[14px] font-bold text-[#181C20]">啟用背景自動偵測</div>
                      <div className="text-[11.5px] text-[#444A54] leading-snug">
                        監聽中 · 將於上課前 5 分鐘自動啟動（已選 2 門）
                      </div>
                    </div>
                  </div>
                  {/* M3 Toggle Switch ON */}
                  <div className="w-[46px] h-[26px] rounded-full bg-[#1565C0] p-[3px] flex justify-end items-center shrink-0">
                    <div className="w-[20px] h-[20px] rounded-full bg-white shadow" />
                  </div>
                </div>
              </div>

              {/* 選擇自動偵測課程 */}
              <div className="flex items-center justify-between px-1 mt-0.5">
                <span className="text-[12.5px] font-bold text-[#1565C0]">
                  選擇自動偵測課程（已選 2 門）
                </span>
                <span className="text-[12px] font-semibold text-[#1565C0]">全選</span>
              </div>

              {/* 搜尋列 */}
              <div className="rounded-[14px] bg-[#EBF0F6] px-3 py-2 flex items-center gap-2 text-[#64748B] text-[12px]">
                <Search size={15} />
                <span>搜尋課程名稱或授課老師...</span>
              </div>

              {/* 課程清單卡片 */}
              <div className="rounded-[18px] bg-[#EEF5FF] border border-[#9CC7FF] p-3 flex items-start gap-2.5">
                <div className="w-5 h-5 rounded-[5px] bg-[#1565C0] text-white flex items-center justify-center text-[11px] font-bold mt-0.5 shrink-0">
                  ✓
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between gap-1">
                    <span className="text-[13px] font-bold text-[#181C20] truncate">
                      [MGMT1]{NOTIFICATION_DATA.title}
                    </span>
                    <span className="px-2 py-0.5 rounded-full bg-[#D6E7FF] text-[#1565C0] text-[10px] font-bold shrink-0">
                      監聽中
                    </span>
                  </div>
                  <div className="text-[11px] text-[#444A54] flex items-center gap-1 mt-0.5">
                    <Clock size={11} />
                    <span>
                      週三 {NOTIFICATION_DATA.timeRange} · {NOTIFICATION_DATA.classroom}
                    </span>
                  </div>
                  <div className="text-[11px] text-[#444A54]">
                    授課老師：{NOTIFICATION_DATA.instructor}
                  </div>
                </div>
              </div>
            </div>
          ) : (
            /* 頁面 B：點擊通知後直達真實「IRS 答題系統」介面 */
            <div
              style={{
                opacity: irsPageSpring,
                transform: `translateY(${interpolate(irsPageSpring, [0, 1], [18, 0])}px)`,
              }}
              className="relative flex-1 flex flex-col bg-[#F1F4F9] overflow-hidden"
            >
              {/* AppBar：居中「IRS 答題系統」+ 右側鈴鐺與歷史紀錄 */}
              <div className="relative px-4 py-2.5 flex items-center justify-center bg-[#F1F4F9]">
                <span className="text-[18px] font-bold text-[#181C20]">IRS 答題系統</span>
                <div className="absolute right-4 flex items-center gap-3 text-[#181C20]">
                  <Bell size={19} />
                  <History size={19} />
                </div>
              </div>

              <div className="flex-1 px-4 pb-3 flex flex-col gap-3 overflow-hidden">
                {/* 卡片 1：即時答題設定 + ✓ 已訂閱 */}
                <div className="rounded-[20px] bg-white p-4 flex flex-col gap-3">
                  <div className="flex items-center justify-between">
                    <span className="text-[15px] font-bold text-[#181C20]">即時答題設定</span>
                    <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-[#E8F6F0] text-[#1B7F5C] text-[11px] font-bold">
                      <CheckCircle2 size={12} />
                      已訂閱
                    </span>
                  </div>

                  {/* 依目前時間與課表推薦 */}
                  <div className="rounded-[14px] bg-[#EEF5FF] border border-[#D6E7FF] p-3 flex flex-col gap-2">
                    <div className="flex items-center gap-1.5 text-[11.5px] font-bold text-[#1565C0]">
                      <Sparkles size={13} />
                      <span>依目前時間與課表推薦（點擊快速選取）</span>
                    </div>
                    <div className="rounded-lg bg-[#1565C0] text-white px-3 py-2 text-[12px] font-bold flex items-center gap-2 truncate">
                      <CheckCircle2 size={14} className="shrink-0" />
                      <span className="truncate">
                        [MGMT1]{NOTIFICATION_DATA.title} · 正在上課 09:10
                      </span>
                    </div>
                  </div>

                  {/* 選擇課程 / 選擇老師下拉框 */}
                  <div className="flex flex-col gap-2.5">
                    <div className="relative rounded-[12px] border border-[#C5CCD6] bg-[#F7F9FC] px-3 py-2.5 flex items-center justify-between">
                      <span className="absolute -top-2 left-2.5 px-1 bg-white text-[10px] font-semibold text-[#1565C0]">
                        選擇課程
                      </span>
                      <div className="flex items-center gap-2 text-[13px] font-bold text-[#181C20]">
                        <GraduationCap size={16} className="text-[#444A54]" />
                        <span>[MGMT1]{NOTIFICATION_DATA.title}</span>
                      </div>
                      <ChevronDown size={16} className="text-[#444A54]" />
                    </div>

                    <div className="relative rounded-[12px] border border-[#C5CCD6] bg-[#F7F9FC] px-3 py-2.5 flex items-center justify-between">
                      <span className="absolute -top-2 left-2.5 px-1 bg-white text-[10px] font-semibold text-[#1565C0]">
                        選擇老師
                      </span>
                      <div className="flex items-center gap-2 text-[13px] font-bold text-[#181C20]">
                        <User size={16} className="text-[#444A54]" />
                        <span>{NOTIFICATION_DATA.instructor}</span>
                      </div>
                      <ChevronDown size={16} className="text-[#444A54]" />
                    </div>
                  </div>
                </div>

                {/* 卡片 2：即時答題 + ✓ 已連線 + 新題目已就緒 */}
                <div className="rounded-[20px] bg-white p-4 flex-1 flex flex-col gap-3">
                  <div className="flex items-center justify-between border-b border-[#EBF0F6] pb-2.5">
                    <div className="flex items-center gap-2 text-[15px] font-bold text-[#181C20]">
                      <Tv size={18} className="text-[#1565C0]" />
                      <span>即時答題</span>
                    </div>
                    <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-[#E8F6F0] text-[#1B7F5C] text-[11px] font-bold">
                      <CheckCircle2 size={12} />
                      已連線
                    </span>
                  </div>

                  {/* 新題目即時彈入提示 */}
                  <div className="rounded-[14px] bg-[#EEF5FF] border border-[#9CC7FF] p-3 flex flex-col gap-2">
                    <div className="flex items-center justify-between">
                      <span className="px-2 py-0.5 rounded bg-[#1565C0] text-white text-[10.5px] font-bold">
                        新題目 · 單選題
                      </span>
                      <span className="text-[11.5px] font-bold text-[#1565C0] tabular-nums">
                        剩餘 28 秒
                      </span>
                    </div>
                    <div className="text-[12.5px] font-bold text-[#181C20] leading-snug">
                      老師已發送新題目，請立即選擇答案並送出！
                    </div>
                    <div className="grid grid-cols-4 gap-1.5 mt-1">
                      {['A', 'B', 'C', 'D'].map((opt) => {
                        const isSelected = isOptionBSelected && opt === 'B';
                        return (
                          <div
                            key={opt}
                            className={`py-2 rounded-lg border text-center text-[13px] font-bold transition-all ${
                              isSelected
                                ? 'bg-[#1565C0] border-[#1565C0] text-white shadow-md scale-[1.04]'
                                : 'bg-white border-[#9CC7FF] text-[#1565C0]'
                            }`}
                          >
                            {opt}
                          </div>
                        );
                      })}
                    </div>

                    {/* 選中並送出後的即時回饋徽章 */}
                    {isOptionBSelected && answeredSpring > 0.01 && (
                      <div
                        style={{
                          opacity: answeredSpring,
                          transform: `translateY(${interpolate(answeredSpring, [0, 1], [8, 0])}px)`,
                        }}
                        className="mt-1.5 rounded-lg bg-[#E8F6F0] border border-[#7ADBB6] px-2.5 py-1.5 flex items-center justify-center gap-1.5 text-[11.5px] font-bold text-[#1B7F5C]"
                      >
                        <CheckCircle2 size={13} />
                        <span>已送出作答（選項 B）</span>
                      </div>
                    )}
                  </div>
                </div>
              </div>

              <AppBottomNav activeTab="irs" />
            </div>
          )}
        </AndroidPhone>
      </div>
    </AbsoluteFill>
  );
};
