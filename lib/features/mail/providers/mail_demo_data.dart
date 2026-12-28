import 'dart:convert';
import 'dart:typed_data';

import '../../../core/auth/review_demo_account.dart';
import '../models/mail_models.dart';

/// 商店審查與 Web 模擬器示範帳號用的本機信件與資料夾資料
class MailDemoData {
  MailDemoData._();

  static String get demoEmail =>
      ReviewDemoAccount.demoProfile.email ?? 'u115000001@kmu.edu.tw';

  static String get demoDisplayName => ReviewDemoAccount.demoProfile.userName;

  static List<MailMessage> initialMessages(DateTime now) {
    return <MailMessage>[
      MailMessage(
        uid: 1006,
        sequenceId: 6,
        mailboxPath: 'INBOX',
        subject: '【教務處通知】115 學年度第 1 學期期中考週時程公告',
        fromName: '高雄醫學大學教務處',
        fromAddress: 'academic@kmu.edu.tw',
        toAddresses: <String>[demoEmail],
        date: now.subtract(const Duration(minutes: 28)),
        snippet: '各位同學好：本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表...',
        textBody:
            '各位同學好：\n\n本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表，並攜帶學生證或出示數位學生證應試。\n\n祝 學業順利\n高雄醫學大學教務處',
        htmlBody: '''
<p>各位同學好：</p>
<p>本學期期中考試訂於 <b>第 9 週</b> 舉行，請同學提前確認各科考場與座位表，並攜帶學生證或出示數位學生證應試。</p>
<ul>
  <li>考試期間請遵守考場規則並關閉行動裝置電源。</li>
  <li>若因公假或病假無法應試，請於考前至教務系統申請補考。</li>
</ul>
<p>祝 學業順利<br/><b>高雄醫學大學教務處</b></p>
''',
        isRead: false,
        isStarred: true,
        hasAttachments: true,
        attachments: <MailAttachment>[
          MailAttachment(
            fileName: '115-1_Midterm_Schedule.txt',
            mimeType: 'text/plain',
            sizeBytes: 186,
            bytes: Uint8List.fromList(
              utf8.encode(
                'KMU 115-1 Midterm Exam Schedule\nWeek 9 (Mon - Fri)\nPlease bring your student ID card or digital ID.',
              ),
            ),
          ),
        ],
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 1005,
        sequenceId: 5,
        mailboxPath: 'INBOX',
        subject: 'Python 程式設計 (II) 本週實作作業提醒',
        fromName: '張家豪 老師',
        fromAddress: 'chchang@kmu.edu.tw',
        toAddresses: <String>[demoEmail],
        date: now.subtract(const Duration(hours: 4)),
        snippet: '提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告...',
        textBody:
            '各位同學：\n\n提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告，有任何問題歡迎回信或於課堂上提出。',
        isRead: false,
        isStarred: false,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 1004,
        sequenceId: 4,
        mailboxPath: 'INBOX',
        subject: '圖書資訊處：期中評量期間圖書館延長開館通知',
        fromName: '圖書資訊處',
        fromAddress: 'library@kmu.edu.tw',
        toAddresses: <String>[demoEmail],
        date: now.subtract(const Duration(days: 1, hours: 2)),
        snippet: '期中評量期間，圖書館自習室及部分樓層將延長開放至晚間 23:00...',
        textBody:
            '全校師生您好：\n\n期中評量期間，圖書館自習室及部分樓層將延長開放至晚間 23:00，歡迎多加利用線上席位預約服務。',
        isRead: true,
        isStarred: false,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 1003,
        sequenceId: 3,
        mailboxPath: 'INBOX',
        subject: '【研討會邀請】智慧醫療與生成式 AI 專題講座報名確認',
        fromName: '研究發展處',
        fromAddress: 'rd@kmu.edu.tw',
        toAddresses: <String>[demoEmail],
        date: now.subtract(const Duration(days: 2, hours: 5)),
        snippet: '您已完成「智慧醫療與生成式 AI 臨床決策輔助專題演講」線上報名...',
        textBody:
            '高醫體驗生您好：\n\n您已完成「智慧醫療與生成式 AI 臨床決策輔助專題演講」線上報名，地點為國際學術研究大樓 B2 會議廳，當日請出示學號完成簽到。',
        isRead: true,
        isStarred: true,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 2001,
        sequenceId: 2001,
        mailboxPath: 'Sent',
        subject: 'Re: Python 程式設計 (II) 專題分組名單確認',
        fromName: demoDisplayName,
        fromAddress: demoEmail,
        toAddresses: const <String>['chchang@kmu.edu.tw'],
        date: now.subtract(const Duration(days: 1, hours: 6)),
        snippet: '老師您好，本組專題主題已確認為「醫療影像前處理自動化工具」...',
        textBody:
            '張老師您好：\n\n本組期末專題主題已確認為「醫療影像前處理自動化工具」，成員共 3 位，預計下週課堂報告初步架構。\n\n學生 高醫體驗生 敬上',
        isRead: true,
        isStarred: false,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 3001,
        sequenceId: 3001,
        mailboxPath: 'Drafts',
        subject: '詢問：臨床資料分析實務資料集下載權限',
        fromName: demoDisplayName,
        fromAddress: demoEmail,
        toAddresses: const <String>['cyhsu@kmu.edu.tw'],
        date: now.subtract(const Duration(hours: 6)),
        snippet: '許老師您好，想確認本週實作課使用的去識別化練習資料集是否已開放...',
        textBody:
            '許老師您好：\n\n想確認本週實作課使用的去識別化練習資料集是否已開放下載，謝謝老師！',
        isRead: true,
        isStarred: false,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 4001,
        sequenceId: 4001,
        mailboxPath: 'Trash',
        subject: '【系統測試】上週校園活動電子報（已封存）',
        fromName: '校園電子報',
        fromAddress: 'enews@kmu.edu.tw',
        toAddresses: <String>[demoEmail],
        date: now.subtract(const Duration(days: 5)),
        snippet: '本週校園快訊回顧與社團活動精選...',
        textBody: '本週校園快訊回顧與社團活動精選，感謝您的訂閱。',
        isRead: true,
        isStarred: false,
        isBodyLoaded: true,
      ),
    ];
  }

  /// 依目前本機信件庫動態計算各資料夾未讀與總數，確保徽章與列表完全一致
  static List<MailFolder> buildFoldersFromMessages(List<MailMessage> messages) {
    int countTotal(String path) =>
        messages.where((m) => m.mailboxPath == path).length;
    int countUnread(String path) =>
        messages.where((m) => m.mailboxPath == path && !m.isRead).length;

    return <MailFolder>[
      MailFolder(
        path: 'INBOX',
        name: 'INBOX',
        type: MailFolderType.inbox,
        unreadCount: countUnread('INBOX'),
        totalCount: countTotal('INBOX'),
      ),
      MailFolder(
        path: '__STARRED__',
        name: 'Starred',
        type: MailFolderType.starred,
        totalCount: messages.where((m) => m.isStarred).length,
      ),
      MailFolder(
        path: 'Sent',
        name: 'Sent',
        type: MailFolderType.sent,
        totalCount: countTotal('Sent'),
      ),
      MailFolder(
        path: 'Drafts',
        name: 'Drafts',
        type: MailFolderType.drafts,
        totalCount: countTotal('Drafts'),
      ),
      MailFolder(
        path: 'Trash',
        name: 'Trash',
        type: MailFolderType.trash,
        unreadCount: countUnread('Trash'),
        totalCount: countTotal('Trash'),
      ),
    ];
  }

  static List<MailFolder> initialFolders() =>
      buildFoldersFromMessages(initialMessages(DateTime.now()));
}
