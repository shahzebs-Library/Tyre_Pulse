/**
 * Arabic text in jsPDF documents.
 *
 * jsPDF's built-in fonts (helvetica etc.) have no Arabic glyphs, so Arabic
 * names, notes and sites printed through them come out as unreadable symbols.
 * jsPDF itself does the Arabic shaping (processArabic) and the right-to-left
 * ordering (its bidi engine) as long as the text is drawn with a font that has
 * the glyphs. This module embeds Noto Naskh Arabic (SIL Open Font License,
 * public/fonts/NotoNaskhArabic-OFL.txt) - fetched lazily, only for a document
 * that actually carries Arabic - and switches to it for exactly the strings
 * that contain Arabic. Noto Naskh Arabic also has Latin glyphs, so a mixed
 * string ("TM-01 السائق") prints whole.
 */
export const ARABIC_FONT = 'NotoNaskhArabic'
const ARABIC_RE = /[؀-ۿݐ-ݿࢠ-ࣿﭐ-﷿ﹰ-﻿]/

/** True when a string (or any string inside an array/object) contains Arabic script. */
export function hasArabic(value, depth = 0) {
  if (value == null || depth > 6) return false
  if (typeof value === 'string') return ARABIC_RE.test(value)
  if (Array.isArray(value)) return value.some((v) => hasArabic(v, depth + 1))
  if (typeof value === 'object') return Object.values(value).some((v) => hasArabic(v, depth + 1))
  return false
}

let fontPromise = null
/** The font file as base64, fetched once per session. Resolves to null on any failure. */
export function loadArabicFontBase64() {
  if (!fontPromise) {
    fontPromise = (async () => {
      try {
        if (typeof fetch !== 'function') return null
        const base = (typeof import.meta !== 'undefined' && import.meta.env && import.meta.env.BASE_URL) || '/'
        const res = await fetch(`${base.replace(/\/?$/, '/')}fonts/NotoNaskhArabic-Regular.ttf`)
        if (!res.ok) return null
        const bytes = new Uint8Array(await res.arrayBuffer())
        let bin = ''
        for (let i = 0; i < bytes.length; i += 0x8000) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000))
        return btoa(bin)
      } catch {
        return null
      }
    })().then((b64) => { if (!b64) fontPromise = null; return b64 })
  }
  return fontPromise
}

/**
 * Register the Arabic font on `doc` and make text, splitTextToSize and
 * getTextWidth use it for any string containing Arabic (the current font is
 * restored right after). Returns true when Arabic will print correctly.
 * @param {object} doc jsPDF instance
 * @param {{ loadFont?: () => Promise<string|null> }} [opts]
 */
export async function enableArabic(doc, { loadFont = loadArabicFontBase64 } = {}) {
  const b64 = await loadFont()
  if (!b64) return false
  try {
    doc.addFileToVFS('NotoNaskhArabic-Regular.ttf', b64)
    for (const style of ['normal', 'bold', 'italic', 'bolditalic']) doc.addFont('NotoNaskhArabic-Regular.ttf', ARABIC_FONT, style)
  } catch {
    return false
  }
  const wrap = (name) => {
    const original = doc[name]
    doc[name] = function arabicAware(text, ...rest) {
      if (!hasArabic(text)) return original.call(this, text, ...rest)
      const { fontName, fontStyle } = this.getFont()
      if (fontName === ARABIC_FONT) return original.call(this, text, ...rest)
      this.setFont(ARABIC_FONT, 'normal')
      try { return original.call(this, text, ...rest) } finally { this.setFont(fontName, fontStyle) }
    }
  }
  wrap('text'); wrap('splitTextToSize'); wrap('getTextWidth')
  return true
}

/**
 * jspdf-autotable didParseCell hook: a cell with Arabic is measured and drawn
 * with the Arabic font and aligned right (its natural reading edge).
 */
export function arabicCellHook(data) {
  const raw = data?.cell?.raw ?? data?.cell?.text
  if (hasArabic(raw)) {
    data.cell.styles.font = ARABIC_FONT
    data.cell.styles.fontStyle = 'normal'
    data.cell.styles.halign = 'right'
  }
}
