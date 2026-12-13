import React from 'react';
import { Calendar, Clock, HelpCircle, Home, LucideIcon, Settings } from 'lucide-react';

export type NavTab = 'home' | 'calendar' | 'schedule' | 'irs' | 'settings';

interface AppBottomNavProps {
  activeTab: NavTab;
}

const NAV_ITEMS: Array<{ id: NavTab; label: string; Icon: LucideIcon }> = [
  { id: 'home', label: '首頁', Icon: Home },
  { id: 'calendar', label: '行事曆', Icon: Calendar },
  { id: 'schedule', label: '課表', Icon: Clock },
  { id: 'irs', label: 'IRS 答題', Icon: HelpCircle },
  { id: 'settings', label: '設定', Icon: Settings },
];

/**
 * 忠實還原 lib/shared/widgets/app_scaffold.dart 的 Material 3 NavigationBar
 */
export const AppBottomNav: React.FC<AppBottomNavProps> = ({ activeTab }) => {
  return (
    <div
      className="w-full bg-[#EBF0F6] border-t border-[#DCE3ED]/70 px-2 pt-2 pb-6 flex items-center justify-around shrink-0"
      style={{ height: 84 }}
    >
      {NAV_ITEMS.map(({ id, label, Icon }) => {
        const isSelected = id === activeTab;
        return (
          <div key={id} className="flex flex-col items-center justify-center flex-1 gap-1">
            <div
              className={`flex items-center justify-center rounded-full transition-colors ${
                isSelected ? 'bg-[#D9E3F1] text-[#101D2B]' : 'text-[#444A54]'
              }`}
              style={{ width: 54, height: 28 }}
            >
              <Icon size={19} strokeWidth={isSelected ? 2.4 : 1.9} />
            </div>
            <span
              className={`text-[11px] leading-none tracking-tight ${
                isSelected ? 'font-bold text-[#181C20]' : 'font-medium text-[#444A54]'
              }`}
            >
              {label}
            </span>
          </div>
        );
      })}
    </div>
  );
};
