import type { Config } from 'tailwindcss';

const config: Config = {
  content: ['./src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        kmu: {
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
        },
      },
      fontFamily: {
        sans: ['"Noto Sans TC"', 'sans-serif'],
      },
    },
  },
  plugins: [],
};

export default config;
