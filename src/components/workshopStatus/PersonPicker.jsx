/**
 * PersonPicker - choose one real person, searchable by name, username or
 * employee code. Shows name, employee code, role and site so two people with
 * the same name cannot be confused. No free text: only a listed person can be
 * chosen (the value is the profile id).
 *
 * ARIA: an editable combobox (input role=combobox) with an inline listbox.
 */
import { useId, useMemo, useState } from 'react'
import { personMatches } from '../../lib/workshopStatus/intake'

const LIMIT = 50

export default function PersonPicker({ label, people, value, onChange, k, disabled = false }) {
  const uid = useId().replace(/:/g, '')
  const [query, setQuery] = useState('')
  const [open, setOpen] = useState(false)
  const [active, setActive] = useState(0)
  const chosen = useMemo(() => (people || []).find((p) => p.id === value) || null, [people, value])
  const matches = useMemo(() => (people || []).filter((p) => personMatches(p, query)), [people, query])
  const shown = matches.slice(0, LIMIT)
  const pick = (p) => { onChange(p.id); setQuery(''); setOpen(false) }
  const siteOf = (p) => (p.site || (Array.isArray(p.sites) ? p.sites.join(', ') : '') || '').trim()

  const onKeyDown = (e) => {
    if (e.key === 'ArrowDown') { e.preventDefault(); setOpen(true); setActive((a) => Math.min(a + 1, shown.length - 1)) }
    else if (e.key === 'ArrowUp') { e.preventDefault(); setActive((a) => Math.max(a - 1, 0)) }
    else if (e.key === 'Enter') { if (open && shown[active]) { e.preventDefault(); pick(shown[active]) } }
    else if (e.key === 'Escape') setOpen(false)
  }

  return (
    <div className="wks-person">
      <label htmlFor={`pp-${uid}`} className="wks-intake-field-label">{label}</label>
      {chosen && !open ? (
        <div className="wks-person-chosen">
          <span><strong>{chosen.name}</strong> <bdi dir="ltr" className="wks-mono">{chosen.employee_id || k('roster.noEmpCode')}</bdi></span>
          <span className="wks-muted">{[chosen.role, siteOf(chosen)].filter(Boolean).join(' . ')}</span>
          <button type="button" className="cc-btn-ghost wks-tap" onClick={() => { setOpen(true); setQuery('') }} disabled={disabled}>{k('roster.change')}</button>
        </div>
      ) : (
        <>
          <input
            id={`pp-${uid}`}
            role="combobox"
            aria-expanded={open}
            aria-controls={`pp-list-${uid}`}
            aria-activedescendant={open && shown[active] ? `pp-${uid}-${shown[active].id}` : undefined}
            aria-autocomplete="list"
            className="wks-intake-cell"
            value={query}
            placeholder={k('roster.searchPerson')}
            onChange={(e) => { setQuery(e.target.value); setOpen(true); setActive(0) }}
            onFocus={() => setOpen(true)}
            onKeyDown={onKeyDown}
            disabled={disabled}
            autoComplete="off"
          />
          {open && (
            <ul id={`pp-list-${uid}`} role="listbox" aria-label={label} className="wks-person-list">
              {shown.map((p, i) => (
                <li
                  key={p.id}
                  id={`pp-${uid}-${p.id}`}
                  role="option"
                  aria-selected={p.id === value}
                  className={i === active ? 'is-active' : ''}
                  onMouseDown={(e) => { e.preventDefault(); pick(p) }}
                >
                  <span><strong>{p.name}</strong> <bdi dir="ltr" className="wks-mono">{p.employee_id || k('roster.noEmpCode')}</bdi></span>
                  <span className="wks-muted">{[p.role, siteOf(p)].filter(Boolean).join(' . ')}</span>
                </li>
              ))}
              {!shown.length && <li className="wks-muted" role="presentation">{k('roster.noPerson')}</li>}
              {matches.length > LIMIT && <li className="wks-muted" role="presentation">{k('roster.morePeople', { n: matches.length - LIMIT })}</li>}
            </ul>
          )}
        </>
      )}
    </div>
  )
}
