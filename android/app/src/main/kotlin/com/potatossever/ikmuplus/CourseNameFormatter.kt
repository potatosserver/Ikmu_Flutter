package com.potatossever.ikmuplus

/**
 * 課程顯示名稱清理工具（僅用於顯示層，不修改儲存格式與內部比對／去重鍵）。
 * 去除開頭單一組 [代碼] 前綴及後續空白，不誤刪名稱中間或結尾括號；清理後若為空則回退原值。
 */
object CourseNameFormatter {
    // 僅清除至少含一個數字的 2–20 字元 [代碼] 前綴，保留 [EMI]、[GE]、[Lab] 等純英文標籤
    private val leadingCodePrefixRegex =
        Regex("""^\s*\[(?=[A-Za-z_-]*\d)[A-Za-z0-9_-]{2,20}\]\s*""")

    fun formatDisplayName(raw: String): String {
        val trimmed = raw.trim()
        if (trimmed.isEmpty()) return ""
        val cleaned = leadingCodePrefixRegex.replaceFirst(trimmed, "").trim()
        return cleaned.ifEmpty { trimmed }
    }
}
