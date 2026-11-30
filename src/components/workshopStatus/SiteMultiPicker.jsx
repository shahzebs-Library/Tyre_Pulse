/**
 * SiteMultiPicker - choose one or more sites from the site register of a
 * country. A search box narrows the list; each site is a real checkbox, and
 * the chosen sites show as chips with their own remove button. No free text.
 */
import { useId, useMemo, useState } from 'react'
import { X } from 'lucide-react'

export default function SiteMultiPicker({ label, sites, value, onChange, k, disabled = false }) {
  const uid = useId().replace(/:/g, '')
  const [query, setQuery] = useState('')
  const chosen = useMemo(() => new Set(value || []), [value])
  const q = query.trim().toLowerCase()
  const shown = useMemo(() => (sites || []).filter((s) => !q
    || [s.name, s.site_code, s.region].some((v) => String(v || '').toLowerCase().includes(q))), [sites, q])
  const toggle = (name) => {
    const next = new Set(chosen)
    if (next.has(name)) next.delete(name); else next.add(name)
    onChange((sites || []).map((s) => s.name).filter((n) => next.has(n)))
  }
  return (
    <fieldset className="wks-sites" disabled={disabled}>
      <legend className="wks-intake-field-label">{label}</legend>
      {value?.length > 0 && (
        <ul className="wks-sites-chips" aria-label={k('roster.chosenSites')}>
          {value.map((n) => (
            <li key={n} className="wks-intake-chip">
              {n}
              <button type="button" className="wks-intake-chip-x" onClick={() => toggle(n)} aria-label={k('roster.removeSite', { site: n })}>
                <X size={12} aria-hidden="true" />
              </button>
            </li>
          ))}
        </ul>
      )}
      <input
        id={`sp-${uid}`}
        className="wks-intake-cell"
        type="search"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder={k('roster.searchSite')}
        aria-label={k('roster.searchSite')}
        autoComplete="off"
      />
      <div className="wks-sites-list" role="group" aria-label={label}>
        {shown.map((s) => (
          <label key={s.id} className="wks-sites-opt">
            <input type="checkbox" checked={chosen.has(s.name)} onChange={() => toggle(s.name)} />
            <span>{s.name}{s.region ? <span className="wks-muted"> . {s.region}</span> : null}</span>
          </label>
        ))}
        {!shown.length && <p className="wks-muted">{k('roster.noSite')}</p>}
      </div>
      <p className="wks-muted" role="status">{k('roster.sitesChosen', { n: value?.length || 0 })}</p>
    </fieldset>
  )
}
