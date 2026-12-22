import 'dart:convert';
import 'dart:typed_data';

import '../models/mail_models.dart';

/// 商店審查示範帳號用的本機信件與資料夾資料
class MailDemoData {
  MailDemoData._();

  static List<MailMessage> initialMessages(DateTime now) {
    return <MailMessage>[
      MailMessage(
        uid: 1005,
        sequenceId: 5,
        mailboxPath: 'INBOX',
        subject: '【教務處通知】114 學年度第二學期期中考週時程公告',
        fromName: '高雄醫學大學教務處',
        fromAddress: 'academic@kmu.edu.tw',
        toAddresses: const <String>['u112000000@kmu.edu.tw'],
        date: now.subtract(const Duration(minutes: 28)),
        snippet: '各位同學好：本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表...',
        textBody:
            '各位同學好：\n\n本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表，並攜帶學生證應試。\n\n祝 學業順利\n高雄醫學大學教務處',
        htmlBody: '''
<p>各位同學好：</p>
<p>本學期期中考試訂於 <b>第 9 週</b> 舉行，請同學提前確認各科考場與座位表，並攜帶學生證應試。</p>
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
            fileName: '114-2_Midterm_Schedule.txt',
            mimeType: 'text/plain',
            sizeBytes: 186,
            bytes: Uint8List.fromList(
              utf8.encode(
                'KMU 114-2 Midterm Exam Schedule\nWeek 9 (Mon - Fri)\nPlease bring your student ID card.',
              ),
            ),
          ),
        ],
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 1004,
        sequenceId: 4,
        mailboxPath: 'INBOX',
        subject: 'Python 程式設計(II) 本週實作作業提醒',
        fromName: '授課教師',
        fromAddress: 'instructor@kmu.edu.tw',
        toAddresses: const <String>['u112000000@kmu.edu.tw'],
        date: now.subtract(const Duration(hours: 4)),
        snippet: '提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告...',
        textBody:
            '各位同學：\n\n提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告，有任何問題歡迎回信或於課堂上提出。',
        isRead: false,
        isStarred: false,
        isBodyLoaded: true,
      ),
      MailMessage(
        uid: 1003,
        sequenceId: 3,
        mailboxPath: 'INBOX',
        subject: '圖書資訊處：校內電子資源與圖書館延長開館通知',
        fromName: '圖書資訊處',
        fromAddress: 'library@kmu.edu.tw',
        toAddresses: const <String>['u112000000@kmu.edu.tw'],
        date: now.subtract(const Duration(days: 1, hours: 2)),
        snippet: '期中評量期間，圖書館自習室及部分樓層將延長開放至晚間 23:00...',
        textBody:
            '全校師生您好：\n\n期中評量期間，圖書館自習室及部分樓層將延長開放至晚間 23:00，歡迎多加利用。',
        isRead: true,
        isStarred: false,
        isBodyLoaded: true,
      ),
    ];
  }

  static List<MailFolder> initialFolders() {
    return const <MailFolder>[
      MailFolder(
        path: 'INBOX',
        name: 'INBOX',
        type: MailFolderType.inbox,
        unreadCount: 2,
        totalCount: 3,
      ),
      MailFolder(
        path: '__STARRED__',
        name: 'Starred',
        type: MailFolderType.starred,
      ),
      MailFolder(
        path: 'Sent',
        name: 'Sent',
        type: MailFolderType.sent,
      ),
      MailFolder(
        path: 'Drafts',
        name: 'Drafts',
        type: MailFolderType.drafts,
        totalCount: 1,
      ),
      MailFolder(
        path: 'Trash',
        name: 'Trash',
        type: MailFolderType.trash,
      ),
    ];
  }
}
