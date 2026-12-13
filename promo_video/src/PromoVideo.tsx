import React from 'react';
import { AbsoluteFill, Series } from 'remotion';
import { loadFont } from '@remotion/google-fonts/NotoSansTC';
import { SCENE_DURATIONS } from './constants';
import { IntroScene } from './scenes/IntroScene';
import { HomeShowcaseScene } from './scenes/HomeShowcaseScene';
import { ScheduleScene } from './scenes/ScheduleScene';
import { DualNotificationScene } from './scenes/DualNotificationScene';
import { IrsScene } from './scenes/IrsScene';
import { OutroScene } from './scenes/OutroScene';

const { fontFamily } = loadFont();

/**
 * Ikmu Plus 封閉測試功能介紹主影片 (1080x1920, 60fps, 32 秒)
 */
export const PromoVideo: React.FC = () => {
  return (
    <AbsoluteFill
      style={{
        fontFamily,
        background:
          'linear-gradient(165deg, #071326 0%, #0D2548 42%, #0B1B33 76%, #07111F 100%)',
      }}
    >
      {/* 柔和網格點綴 */}
      <div
        className="pointer-events-none absolute inset-0 opacity-[0.06]"
        style={{
          backgroundImage:
            'radial-gradient(circle at 1px 1px, rgba(255,255,255,0.9) 1px, transparent 0)',
          backgroundSize: '40px 40px',
        }}
      />

      <Series>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.intro}>
          <IntroScene />
        </Series.Sequence>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.home}>
          <HomeShowcaseScene />
        </Series.Sequence>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.schedule}>
          <ScheduleScene />
        </Series.Sequence>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.dualNotification}>
          <DualNotificationScene />
        </Series.Sequence>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.irs}>
          <IrsScene />
        </Series.Sequence>
        <Series.Sequence durationInFrames={SCENE_DURATIONS.outro}>
          <OutroScene />
        </Series.Sequence>
      </Series>
    </AbsoluteFill>
  );
};
