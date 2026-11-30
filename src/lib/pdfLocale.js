import { prepareExportLocale, resetExportLocale, exportIsRtl, exportLang } from './exportLocale.js'
import { enableArabic, hasArabic } from './pdfArabic.js'

/**
 * Prepare the language of one PDF. Arabic or Urdu needs the embedded Arabic
 * font; when it cannot load the file falls back to English rather than print
 * unreadable glyphs. Data that already carries Arabic gets the font too.
 */
async function localiseLanguage(doc, rows) {
  await prepareExportLocale()
  const wantsFont = exportIsRtl() || hasArabic(rows)
  if (!wantsFont) return false
  const ok = await enableArabic(doc).catch(() => false)
  if (!ok && exportIsRtl()) resetExportLocale()
  return ok
}

/** Mark a PDF as built in the user's language (header, footer, labels). */
export async function localisePdfDoc(doc, rows) {
  const font = await localiseLanguage(doc, rows)
  doc.__tpLocalised = true
  doc.__tpArabicFont = font
  return { rtl: exportIsRtl(), font, lang: exportLang() }
}
