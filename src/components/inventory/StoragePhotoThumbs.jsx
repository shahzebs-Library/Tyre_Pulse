/**
 * Real thumbnails for stored evidence photos (count lines, delivery notes).
 *
 * Each `tp-storage://` reference is signed through the shared resolver (one
 * request per distinct ref, cached, bounded concurrency) under the viewer's
 * own Storage RLS. A click opens the full photo in a dialog. A photo that
 * cannot be signed says so in words, never as an empty box that reads like
 * "no photo was taken".
 */
import { useEffect, useState } from 'react'
import { ImageOff, Loader2, X } from 'lucide-react'
import { photoUrlResolver } from '../../lib/photoUrlCache'
import { safeImageSrc } from '../../lib/safeUrl'
import { useLanguage } from '../../contexts/LanguageContext'

function useSignedUrl(ref) {
  const [state, setState] = useState({ url: null, failed: false })
  useEffect(() => {
    let alive = true
    setState({ url: null, failed: false })
    if (!ref) { setState({ url: null, failed: true }); return undefined }
    photoUrlResolver.get(ref).then((url) => {
      if (alive) setState({ url: safeImageSrc(url) || null, failed: !url })
    })
    return () => { alive = false }
  }, [ref])
  return state
}

function Thumb({ photoRef, label, size, onOpen }) {
  const { t } = useLanguage()
  const { url, failed } = useSignedUrl(photoRef)
  const box = { width: size, height: size, borderRadius: 8, overflow: 'hidden', flex: 'none' }
  if (failed) {
    return (
      <span className="inline-flex items-center justify-center text-xs text-center"
        style={{ ...box, background: 'var(--panel-2)', color: 'var(--text-secondary)', padding: 4 }}
        title={t('inventory.photos.unavailable')}>
        <ImageOff size={16} aria-hidden="true" />
        <span className="sr-only">{t('inventory.photos.unavailable')}</span>
      </span>
    )
  }
  if (!url) {
    return (
      <span className="inline-flex items-center justify-center" style={{ ...box, background: 'var(--panel-2)' }}
        aria-label={t('inventory.photos.loading')} role="img">
        <Loader2 size={16} className="animate-spin" aria-hidden="true" />
      </span>
    )
  }
  return (
    <button type="button" onClick={() => onOpen(url)} style={{ ...box, padding: 0, border: '1px solid var(--border-subtle)' }}
      aria-label={t('inventory.photos.open', { label })}>
      <img src={url} alt={label} loading="lazy" decoding="async"
        style={{ width: '100%', height: '100%', objectFit: 'cover', display: 'block' }} />
    </button>
  )
}

export default function StoragePhotoThumbs({ refs = [], label = '', size = 40 }) {
  const { t } = useLanguage()
  const [open, setOpen] = useState(null)
  const list = (refs || []).filter((r) => typeof r === 'string' && r.trim())
  if (!list.length) return null
  return (
    <>
      <span className="inline-flex flex-wrap gap-1 align-middle">
        {list.map((r, i) => (
          <Thumb key={r} photoRef={r} size={size}
            label={list.length > 1 ? t('inventory.photos.nOfM', { label, n: i + 1, m: list.length }) : label}
            onOpen={setOpen} />
        ))}
      </span>
      {open && (
        <div role="dialog" aria-modal="true" aria-label={label}
          className="fixed inset-0 z-50 flex items-center justify-center p-4"
          style={{ background: 'rgba(0,0,0,0.7)' }} onClick={() => setOpen(null)}
          onKeyDown={(e) => { if (e.key === 'Escape') setOpen(null) }}>
          <div className="relative" onClick={(e) => e.stopPropagation()}>
            <button type="button" autoFocus className="cc-btn-ghost absolute" style={{ insetInlineEnd: 8, top: 8, minHeight: 44, minWidth: 44 }}
              onClick={() => setOpen(null)} aria-label={t('inventory.photos.close')}>
              <X size={18} aria-hidden="true" />
            </button>
            <img src={open} alt={label} style={{ maxWidth: 'min(92vw, 1100px)', maxHeight: '86vh', borderRadius: 12 }} />
          </div>
        </div>
      )}
    </>
  )
}

/** A delivery-note path (tyre-photos bucket) as a storage reference. */
export const deliveryNoteRef = (path) => (path ? `tp-storage://tyre-photos/${path}` : null)
