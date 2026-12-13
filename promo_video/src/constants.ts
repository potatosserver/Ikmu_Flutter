export const VIDEO_FPS = 60;
export const VIDEO_WIDTH = 1080;
export const VIDEO_HEIGHT = 1920;

export const SCENE_DURATIONS = {
  intro: 240, // 4.0s (0.0s - 4.0s)
  home: 390, // 6.5s (4.0s - 10.5s)
  schedule: 300, // 5.0s (10.5s - 15.5s)
  dualNotification: 420, // 7.0s (15.5s - 22.5s)
  irs: 300, // 5.0s (22.5s - 27.5s)
  outro: 270, // 4.5s (27.5s - 32.0s)
} as const;

export const TOTAL_DURATION_FRAMES =
  SCENE_DURATIONS.intro +
  SCENE_DURATIONS.home +
  SCENE_DURATIONS.schedule +
  SCENE_DURATIONS.dualNotification +
  SCENE_DURATIONS.irs +
  SCENE_DURATIONS.outro;

export const APP_DATE = '10/21';
export const APP_WEEKDAY_EN = 'WED';
export const APP_WEEKDAY_ZH = '三';
export const TIME_INITIAL = '8:59';
export const TIME_TRIGGER = '9:00';

export const NOTIFICATION_DATA = {
  appName: 'Ikmu Plus',
  title: '管理學概論',
  body: '10 分鐘後上課 · W21 · 09:10',
  timestamp: '剛剛',
  classroom: 'W21',
  timeRange: '09:10–12:00',
  instructor: '高浩雲',
} as const;

export const IRS_NOTIFICATION_DATA = {
  appName: 'Ikmu Plus',
  title: 'IRS 新題目通知 · 管理學概論',
  body: '偵測到老師發送新題目，點擊立即前往作答！',
  timestamp: '剛剛',
} as const;

export const KMU_COLORS = {
  primary: '#1565C0',
  primaryContainer: '#D6E7FF',
  onPrimaryContainer: '#001C3A',
  secondary: '#526072',
  secondaryContainer: '#D9E3F1',
  onSecondaryContainer: '#101D2B',
  tertiary: '#1B7F5C',
  tertiaryContainer: '#C6F1DE',
  surface: '#F7F9FC',
  surfaceLow: '#F1F4F9',
  surfaceContainer: '#EBF0F6',
  surfaceHigh: '#E4EAF2',
  surfaceHighest: '#DCE3ED',
  onSurface: '#181C20',
  onSurfaceVariant: '#444A54',
  outlineVariant: '#C5CCD6',
} as const;

export interface ScheduleCourse {
  id: string;
  name: string;
  teacher: string;
  room: string;
  weekday: number; // 1=Mon ... 5=Fri
  startPeriod: number; // 1-based
  span: number;
  bgColor: string;
  textColor: string;
  borderColor: string;
  pillBg: string;
}

export const DEMO_SCHEDULE_COURSES: ScheduleCourse[] = [
  {
    id: 'esp',
    name: '基礎科學英文(1)(ESP)',
    teacher: '曾彩楣',
    room: 'CS310',
    weekday: 1,
    startPeriod: 1,
    span: 2,
    bgColor: '#FEF3C7',
    textColor: '#78350F',
    borderColor: '#1565C0',
    pillBg: '#FDE68A',
  },
  {
    id: 'ai',
    name: 'AI法律、未來應用與趨勢探...',
    teacher: '陳朝政',
    room: 'CS406',
    weekday: 2,
    startPeriod: 3,
    span: 2,
    bgColor: '#FFE4DC',
    textColor: '#7C2D12',
    borderColor: '#FDBA74',
    pillBg: '#FECACA',
  },
  {
    id: 'mgmt',
    name: '管理學概論',
    teacher: '高浩雲',
    room: 'W21',
    weekday: 3,
    startPeriod: 2,
    span: 3,
    bgColor: '#FCE1E4',
    textColor: '#881337',
    borderColor: '#FDA4AF',
    pillBg: '#FBCFE8',
  },
  {
    id: 'pe',
    name: '體育-籃球',
    teacher: '曾銀助',
    room: '00',
    weekday: 4,
    startPeriod: 1,
    span: 2,
    bgColor: '#E0F2FE',
    textColor: '#0C4A6E',
    borderColor: '#93C5FD',
    pillBg: '#BAE6FD',
  },
  {
    id: 'medcare',
    name: '醫療照護體系概論',
    teacher: '許弘毅',
    room: 'CS407',
    weekday: 5,
    startPeriod: 1,
    span: 2,
    bgColor: '#E0F2FE',
    textColor: '#0C4A6E',
    borderColor: '#7DD3FC',
    pillBg: '#BAE6FD',
  },
  {
    id: 'eap',
    name: '基礎學術英文(1)(EAP)',
    teacher: '黃淑秀',
    room: 'CS308',
    weekday: 4,
    startPeriod: 3,
    span: 2,
    bgColor: '#FFEDD5',
    textColor: '#7C2D12',
    borderColor: '#FDBA74',
    pillBg: '#FED7AA',
  },
  {
    id: 'calc',
    name: '微積分(一)',
    teacher: '鮑永誠',
    room: 'CS407',
    weekday: 5,
    startPeriod: 3,
    span: 2,
    bgColor: '#EBF0F6',
    textColor: '#1E293B',
    borderColor: '#CBD5E1',
    pillBg: '#DCE3ED',
  },
  {
    id: 'sec',
    name: '數位公民資訊安全素養',
    teacher: '陳以德',
    room: 'W12',
    weekday: 2,
    startPeriod: 5,
    span: 2,
    bgColor: '#CCFBF1',
    textColor: '#115E59',
    borderColor: '#5EEAD4',
    pillBg: '#99F6E4',
  },
  {
    id: 'python',
    name: 'Python程式設計(II)',
    teacher: '呂怡緯',
    room: 'IR503',
    weekday: 3,
    startPeriod: 5,
    span: 2,
    bgColor: '#D1FAE5',
    textColor: '#065F46',
    borderColor: '#6EE7B7',
    pillBg: '#A7F3D0',
  },
  {
    id: 'cs',
    name: '計算機概論',
    teacher: '陳以德',
    room: 'IR503',
    weekday: 4,
    startPeriod: 5,
    span: 3,
    bgColor: '#FAE8FF',
    textColor: '#701A75',
    borderColor: '#E879F9',
    pillBg: '#F5D0FE',
  },
];
