/**
 * Translated label for a stored wash vocabulary value (status, wash type).
 * The stored English token is never changed; only its display is. A value the
 * dictionary does not know (an older or custom entry) shows as stored, never
 * as a raw key path.
 */
export function washLabel(t, group, value) {
  if (value === null || value === undefined || value === '') return ''
  const key = `washing.${group}.${value}`
  const out = t(key)
  return out === key ? String(value) : out
}

/** Who entered a wash, with the "unknown" / "User <id>" fallbacks translated. */
export function washEntryPerson(t, row) {
  if (row?.entry_name) return row.entry_name
  if (row?.entry_username) return row.entry_username
  return row?.created_by ? t('washing.common.user', { id: row.created_by }) : t('washing.common.unknown')
}
