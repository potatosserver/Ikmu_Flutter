import React from 'react';
import { Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from 'remotion';

interface TouchCursorProps {
  x: number;
  y: number;
  /** 觸發點擊的 frame（本地 frame） */
  tapFrame?: number;
  opacity?: number;
}

/**
 * 半透明模擬手指觸控點（含點擊縮放與漣漪 Ripple 效果）
 */
export const TouchCursor: React.FC<TouchCursorProps> = ({
  x,
  y,
  tapFrame,
  opacity = 1,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  let scale = 1;
  let rippleScale = 0;
  let rippleOpacity = 0;

  if (tapFrame !== undefined && frame >= tapFrame) {
    const dt = frame - tapFrame;
    const pressDown = spring({
      frame: dt,
      fps,
      config: { damping: 14, stiffness: 280, mass: 0.6 },
    });
    const release = spring({
      frame: Math.max(0, dt - 7),
      fps,
      config: { damping: 14, stiffness: 240, mass: 0.7 },
    });
    scale = 1 - 0.22 * pressDown + 0.22 * release;

    rippleScale = interpolate(dt, [0, 26], [0.4, 2.3], {
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
      easing: Easing.out(Easing.cubic),
    });
    rippleOpacity = interpolate(dt, [0, 6, 26], [0, 0.55, 0], {
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
    });
  }

  if (opacity <= 0.01) return null;

  return (
    <div
      style={{
        position: 'absolute',
        left: x,
        top: y,
        transform: `translate(-50%, -50%)`,
        opacity,
        pointerEvents: 'none',
        zIndex: 80,
      }}
    >
      {/* 漣漪擴散圈 */}
      {rippleOpacity > 0.01 && (
        <div
          style={{
            position: 'absolute',
            left: '50%',
            top: '50%',
            width: 56,
            height: 56,
            borderRadius: 999,
            border: '3px solid rgba(21, 101, 192, 0.75)',
            backgroundColor: 'rgba(21, 101, 192, 0.16)',
            transform: `translate(-50%, -50%) scale(${rippleScale})`,
            opacity: rippleOpacity,
          }}
        />
      )}

      {/* 半透明手指觸控圓點 */}
      <div
        style={{
          width: 48,
          height: 48,
          borderRadius: 999,
          background: 'radial-gradient(circle, rgba(255,255,255,0.88) 0%, rgba(214,231,255,0.58) 65%, rgba(21,101,192,0.28) 100%)',
          border: '2.5px solid rgba(255,255,255,0.92)',
          boxShadow: '0 8px 24px rgba(15, 23, 42, 0.28), inset 0 1px 4px rgba(255,255,255,0.8)',
          transform: `scale(${scale})`,
        }}
      />
    </div>
  );
};
