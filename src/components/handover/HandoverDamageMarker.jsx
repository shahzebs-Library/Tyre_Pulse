/**
 * HandoverDamageMarker - the 360 damage marking surface of the Vehicle
 * Handover wizard.
 *
 * Shows the asset's own five-view picture (the same boards the Flutter app
 * uses, public/vehicle-views), a view switcher with arrows and thumbnails, and
 * numbered markers dropped by clicking the picture. Each marker carries its
 * side, x/y as a percentage of the image, damage type, level, note and an
 * optional photo link. Pure model logic lives in src/lib/vehicleHandoverMarks.js.
 *
 * `onChange` null = read-only (handover detail, review step).
 *
 * When the asset has no approved drawing the side is drawn as a plain outline
 * and markers still work; another vehicle's picture is never borrowed.
 */
import { useEffect, useMemo, useState } from 'react'
import { ChevronLeft, ChevronRight, Crosshair, ImageOff, Trash2, Camera } from 'lucide-react'
import {
  DAMAGE_TYPES, DAMAGE_LEVELS, DAMAGE_NOTE_MAX, viewImageUrl, viewName, damageTypeName, levelName,
  newMarker, normalizeMarker, numberMarks, markCountByView, percentFromClick,
} from '../../lib/vehicleHandoverMarks'
import { safeHref } from '../../lib/safeUrl'
import { useLanguage } from '../../contexts/LanguageContext'

/** Translated side / damage-type / level names; unknown tokens keep the engine's English. */
function useMarkerText() {
  const { t, isRTL } = useLanguage()
  const m = (k, v) => t(`handover.marker.${k}`, v)
  const pick = (group, key, fallback) => {
    const path = `handover.marker.${group}.${key}`
    const r = key ? t(path) : ''
    return r && r !== path ? r : fallback
  }
  return {
    m,
    isRTL,
    side: (v) => pick('views', v, viewName(v)),
    type: (v) => pick('types', v, damageTypeName(v)),
    level: (v) => pick('levels', v, levelName(v)),
  }
}

function MarkerPin({ mark, selected, onSelect, readOnly }) {
  const tx = useMarkerText()
  const common = {
    className: `vhm-pin vhm-lv-${mark.level}${selected ? ' on' : ''}`,
    style: { left: `${mark.x}%`, top: `${mark.y}%` },
    'data-testid': `handover-marker-${mark.number}`,
  }
  if (readOnly) return <span {...common} aria-hidden="true">{mark.number}</span>
  return (
    <button
      type="button"
      {...common}
      aria-label={tx.m('pin', { n: mark.number, type: tx.type(mark.type), level: tx.level(mark.level) })}
      onClick={(e) => { e.stopPropagation(); onSelect(mark.id) }}
    >
      {mark.number}
    </button>
  )
}

export default function HandoverDamageMarker({ stem, views, marks = [], onChange = null, compact = false }) {
  const readOnly = typeof onChange !== 'function'
  const tx = useMarkerText()
  const { m: mt } = tx
  const viewList = useMemo(() => (views && views.length ? views : ['front', 'rear', 'left', 'right', 'top']), [views])
  const numbered = useMemo(() => numberMarks(marks), [marks])
  const counts = useMemo(() => markCountByView(marks), [marks])
  const firstMarked = viewList.find((v) => counts[v]) || viewList[0]
  const [view, setView] = useState(readOnly ? firstMarked : viewList[0])
  const [selectedId, setSelectedId] = useState(null)
  const [imgFailed, setImgFailed] = useState({})

  useEffect(() => { if (!viewList.includes(view)) setView(viewList[0]) }, [viewList, view])

  const idx = Math.max(0, viewList.indexOf(view))
  const url = viewImageUrl(stem, view)
  const hasArt = !!url && !imgFailed[view]
  const onView = numbered.filter((m) => m.view === view && m.x != null && m.y != null)

  const go = (d) => setView(viewList[(idx + d + viewList.length) % viewList.length])
  const commit = (next) => onChange(next.map(normalizeMarker).filter(Boolean))
  const drop = (pos) => {
    if (readOnly || !pos) return
    const m = newMarker({ view, x: pos.x, y: pos.y })
    if (!m) return
    commit([...marks, m])
    setSelectedId(m.id)
  }
  const onSurfaceClick = (e) => drop(percentFromClick(e.clientX, e.clientY, e.currentTarget.getBoundingClientRect()))
  const update = (id, patch) => commit(marks.map((m) => (m.id === id ? { ...m, ...patch } : m)))
  const remove = (id) => { commit(marks.filter((m) => m.id !== id)); if (selectedId === id) setSelectedId(null) }

  return (
    <div className={`vhm${compact ? ' compact' : ''}`}>
      <div className="vhm-bar">
        <button type="button" className="cc-icon-btn" onClick={() => go(-1)} aria-label={mt('prevSide')}>{tx.isRTL ? <ChevronRight size={16} /> : <ChevronLeft size={16} />}</button>
        <div className="vhm-bar-title">
          <b>{tx.side(view)}</b>
          <span>{mt('sideOf', { n: idx + 1, total: viewList.length })}{counts[view] ? mt('marked', { count: counts[view] }) : ''}</span>
        </div>
        <button type="button" className="cc-icon-btn" onClick={() => go(1)} aria-label={mt('nextSide')}>{tx.isRTL ? <ChevronLeft size={16} /> : <ChevronRight size={16} />}</button>
      </div>

      <div
        className={`vhm-surface${readOnly ? '' : ' editable'}${hasArt ? '' : ' plain'}`}
        onClick={readOnly ? undefined : onSurfaceClick}
        data-testid="handover-damage-surface"
        data-surface={hasArt ? 'artwork' : 'no-artwork'}
      >
        {hasArt ? (
          <img
            src={url}
            alt={mt('viewAlt', { side: tx.side(view) })}
            draggable={false}
            onError={() => setImgFailed((f) => ({ ...f, [view]: true }))}
          />
        ) : (
          <div className="vhm-plain">
            <ImageOff size={20} aria-hidden="true" />
            <span>{mt('noDrawing')} {readOnly ? mt('sideRead', { side: tx.side(view) }) : mt('clickOutline', { side: tx.side(view) })}</span>
          </div>
        )}
        {onView.map((m) => (
          <MarkerPin key={m.id} mark={m} selected={selectedId === m.id} onSelect={setSelectedId} readOnly={readOnly} />
        ))}
      </div>

      {!readOnly && (
        <div className="vhm-hint">
          <span>{mt('clickHint')}</span>
          <button type="button" className="cc-btn-ghost" onClick={() => drop({ x: 50, y: 50 })}>
            <Crosshair size={14} aria-hidden="true" /> {mt('addCentre')}
          </button>
        </div>
      )}

      <div className="vhm-thumbs" role="tablist" aria-label={mt('sides')}>
        {viewList.map((v) => {
          const t = viewImageUrl(stem, v)
          return (
            <button
              key={v}
              type="button"
              role="tab"
              aria-selected={v === view}
              className={`vhm-thumb${v === view ? ' on' : ''}`}
              onClick={() => setView(v)}
            >
              {t && !imgFailed[v] ? <img src={t} alt="" loading="lazy" /> : <span className="vhm-thumb-plain" aria-hidden="true" />}
              <small>{tx.side(v)}</small>
              {counts[v] ? <em>{counts[v]}</em> : null}
            </button>
          )
        })}
      </div>

      <div className="vhm-list">
        {numbered.length === 0 ? (
          <p className="cc-na">{readOnly ? mt('none') : mt('noneYet')}</p>
        ) : numbered.map((m) => {
          const placed = m.x != null && m.y != null
          const link = safeHref(m.photo_url)
          return (
            <div key={m.id} className={`vhm-row${selectedId === m.id ? ' on' : ''}`}>
              <span className={`vhm-num vhm-lv-${m.level}`}>{m.number}</span>
              <div className="vhm-row-main">
                <button type="button" className="vhm-row-side" onClick={() => { setView(m.view); setSelectedId(m.id) }}>
                  {tx.side(m.view)}{placed ? '' : mt('noPosition')}{m.legacy ? mt('legacy') : ''}
                </button>
                <span className={`cc-pill ${m.carried ? 'muted' : 'warn'} vhm-origin`}>{m.carried ? mt('carried') : mt('new')}</span>
                {readOnly ? (
                  <p>
                    {tx.type(m.type)}, {tx.level(m.level)}{m.note ? `: ${m.note}` : ''}
                    {link && <> <a href={link} target="_blank" rel="noopener noreferrer"><Camera size={12} aria-hidden="true" /> {mt('photo')}</a></>}
                  </p>
                ) : (
                  <div className="vhm-row-edit">
                    <select className="vh-input" aria-label={mt('typeAria', { n: m.number })} value={m.type} onChange={(e) => update(m.id, { type: e.target.value })}>
                      {DAMAGE_TYPES.map((d) => <option key={d.key} value={d.key}>{tx.type(d.key)}</option>)}
                    </select>
                    <select className="vh-input" aria-label={mt('levelAria', { n: m.number })} value={m.level} onChange={(e) => update(m.id, { level: e.target.value })}>
                      {DAMAGE_LEVELS.map((l) => <option key={l.key} value={l.key}>{tx.level(l.key)}</option>)}
                    </select>
                    <input className="vh-input" aria-label={mt('noteAria', { n: m.number })} placeholder={mt('notePh')} maxLength={DAMAGE_NOTE_MAX} value={m.note} onChange={(e) => update(m.id, { note: e.target.value })} />
                    <input className="vh-input" type="url" aria-label={mt('linkAria', { n: m.number })} placeholder={mt('linkPh')} maxLength={2000} defaultValue={m.photo_url} onBlur={(e) => update(m.id, { photo_url: e.target.value })} />
                    <button type="button" className="cc-icon-btn" onClick={() => remove(m.id)} aria-label={mt('deleteAria', { n: m.number })}><Trash2 size={14} /></button>
                  </div>
                )}
              </div>
            </div>
          )
        })}
      </div>
    </div>
  )
}
