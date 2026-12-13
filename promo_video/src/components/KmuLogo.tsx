import React from 'react';

interface KmuLogoProps {
  size?: number;
  className?: string;
}

/**
 * 純向量還原 lib/shared/widgets/kmu_logo.dart
 * 高雄醫學大學校徽（外環 × 經緯地球 × 盾徽玉山）
 */
export const KmuLogo: React.FC<KmuLogoProps> = ({ size = 96, className = '' }) => {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 600 600"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className={className}
    >
      <defs>
        <clipPath id="kmu-globe-clip">
          <circle cx="300" cy="300" r="226" />
        </clipPath>
        <clipPath id="kmu-shield-clip">
          <path d="M300 465 C288 465 156 232 152 220 C146 203 156 162 178 162 L422 162 C444 162 454 203 448 220 C444 232 312 465 300 465 Z" />
        </clipPath>
      </defs>

      {/* 外層柔和底圈 */}
      <circle cx="300" cy="300" r="285" fill="#F8FAFC" />
      <circle cx="300" cy="300" r="275" fill="#FFFFFF" stroke="#CBD5E1" strokeWidth="2" />

      {/* 地球球體 */}
      <circle cx="300" cy="300" r="226" fill="#F0F9FF" />

      {/* 經緯線網格 */}
      <g clipPath="url(#kmu-globe-clip)">
        <line x1="300" y1="74" x2="300" y2="526" stroke="#0284C7" strokeOpacity="0.6" strokeWidth="2.5" />
        <ellipse cx="300" cy="300" rx="75" ry="226" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" />
        <ellipse cx="300" cy="300" rx="140" ry="226" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" />
        <ellipse cx="300" cy="300" rx="190" ry="226" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" />
        <line x1="74" y1="300" x2="526" y2="300" stroke="#0284C7" strokeOpacity="0.6" strokeWidth="2.5" />
        <path d="M81 245 Q300 220 519 245" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
        <path d="M103 190 Q300 155 497 190" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
        <path d="M140 140 Q300 102 460 140" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
        <path d="M81 355 Q300 380 519 355" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
        <path d="M103 410 Q300 445 497 410" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
        <path d="M140 460 Q300 498 460 460" stroke="#0284C7" strokeOpacity="0.45" strokeWidth="2" fill="none" />
      </g>
      <circle cx="300" cy="300" r="226" stroke="#0F172A" strokeWidth="3" />

      {/* 中央盾徽 */}
      <g transform="translate(0, 5)">
        <path
          d="M300 488 C283 488 139 233 134 216 C126 193 139 144 167 144 L433 144 C461 144 474 193 466 216 C461 233 317 488 300 488 Z"
          fill="#FFFFFF"
        />
        <path
          d="M300 480 C285 480 145 230 140 215 C133 195 145 150 170 150 L430 150 C455 150 467 195 460 215 C455 230 315 480 300 480 Z"
          fill="#1E293B"
        />
        <path
          d="M300 465 C288 465 156 232 152 220 C146 203 156 162 178 162 L422 162 C444 162 454 203 448 220 C444 232 312 465 300 465 Z"
          fill="#1E3A8A"
        />
        <g clipPath="url(#kmu-shield-clip)">
          <path
            d="M300 465 L130 310 L185 270 L245 305 L300 256 L355 305 L415 270 L470 310 L470 480 L130 480 Z"
            fill="#B91C1C"
          />
          <path
            d="M140 305 L185 270 L245 305 L300 256 L355 305 L415 270 L460 305"
            stroke="#FFFFFF"
            strokeWidth="5"
            strokeLinecap="round"
            strokeLinejoin="round"
            fill="none"
          />
        </g>

        <text
          x="300"
          y="218"
          textAnchor="middle"
          fill="#FFFFFF"
          fontSize="38"
          fontWeight="700"
          letterSpacing="6"
          fontFamily="Noto Sans TC, sans-serif"
        >
          學醫雄高
        </text>
        <text
          x="300"
          y="354"
          textAnchor="middle"
          fill="#FFFFFF"
          fontSize="38"
          fontWeight="700"
          fontFamily="Noto Sans TC, sans-serif"
        >
          大
        </text>
        <text
          x="300"
          y="406"
          textAnchor="middle"
          fill="#FFFFFF"
          fontSize="38"
          fontWeight="700"
          fontFamily="Noto Sans TC, sans-serif"
        >
          學
        </text>
      </g>
    </svg>
  );
};

interface AppIconBadgeProps {
  size?: number;
  className?: string;
}

/**
 * 通知列與手錶通知專用圓角白底 App 圖示（忠實還原參考影片中的 Ikmu Plus 圖示）
 */
export const AppIconBadge: React.FC<AppIconBadgeProps> = ({ size = 48, className = '' }) => {
  return (
    <div
      style={{ width: size, height: size, borderRadius: size * 0.26 }}
      className={`bg-white flex items-center justify-center shadow-md overflow-hidden shrink-0 ${className}`}
    >
      <KmuLogo size={size * 0.88} />
    </div>
  );
};
