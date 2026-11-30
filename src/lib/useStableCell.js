import { useCallback, useRef } from 'react'

/**
 * Gives each table column one cell function for the life of the table, calling
 * the newest renderer. The table renders a cell function as a component, so a
 * new function on every render remounts the cell, which drops the focus (and the
 * number pad) from a field being typed into.
 *
 * `render` is `(id, context) => node`; the result is `(id) => cellFunction`.
 */
export default function useStableCell(render) {
  const live = useRef(render)
  live.current = render
  const cache = useRef(new Map())
  return useCallback((id) => {
    if (!cache.current.has(id)) cache.current.set(id, (context) => live.current(id, context))
    return cache.current.get(id)
  }, [])
}
