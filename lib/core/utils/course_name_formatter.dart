// 課程顯示名稱清理工具（僅用於顯示層，不修改儲存格式與內部比對鍵）

// 僅清除開頭單一組「2–20 字元英數底線連字號、且至少包含一個數字」的 [代碼] 前綴，
// 避免誤刪 [EMI]、[GE]、[Lab]、[Online] 等純英文標籤或中文標籤。
final RegExp _leadingCourseCodePrefixRegExp = RegExp(
  r'^\s*\[(?=[A-Za-z_-]*\d)[A-Za-z0-9_-]{2,20}\]\s*',
);

/// 去除課程名稱開頭單一組 `[代碼]` 前綴及後續空白，保留名稱中段或結尾的括號內容。
///
/// 若去除前綴後為空字串（例如原字串僅包含 `[ABTE4]`），則回退回傳去除首尾空白後的原值。
String formatDisplayCourseName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final cleaned =
      trimmed.replaceFirst(_leadingCourseCodePrefixRegExp, '').trim();
  return cleaned.isNotEmpty ? cleaned : trimmed;
}
