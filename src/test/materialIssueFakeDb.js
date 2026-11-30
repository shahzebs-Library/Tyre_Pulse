/**
 * A small in-memory stand-in for the PostgREST builder, for the material issue
 * register tests. It APPLIES the filters it is given, so a test can prove which
 * rows a read returns rather than only which methods were called. `match` is run
 * as a case-sensitive regular expression, as `~` would; `in` reads a quoted list.
 */
const unquote = (list) => [...list.matchAll(/"((?:\\[\s\S]|[^"\\])*)"/g)]
  .map((m) => m[1].replace(/\\([\s\S])/g, '$1'))

function orPredicate(expr) {
  const parts = expr.split(',').map((p) => /^(\w+)\.ilike\.%([\s\S]*)%$/.exec(p))
  return (r) => parts.some(([, col, term]) => String(r[col] ?? '').toLowerCase().includes(term.toLowerCase()))
}

export function createFakeDb() {
  const db = { rows: [], queries: [], failWhen: null }

  db.reset = (rows = []) => { db.rows = rows; db.queries = []; db.failWhen = null }

  db.from = (table) => {
    const query = { table, steps: [] }
    const tests = []
    const orders = []
    let range = null
    let head = false
    const q = {}
    const add = (name, fn) => {
      q[name] = (...args) => { query.steps.push([name, ...args]); fn(...args); return q }
    }
    add('select', (_cols, opts) => { head = Boolean(opts?.head) })
    add('not', (col) => tests.push((r) => r[col] != null))
    add('is', (col) => tests.push((r) => r[col] == null))
    add('eq', (col, v) => tests.push((r) => r[col] === v))
    add('gte', (col, v) => tests.push((r) => r[col] != null && r[col] >= v))
    add('lte', (col, v) => tests.push((r) => r[col] != null && r[col] <= v))
    add('filter', (col, op, pattern) => {
      if (op === 'match') {
        const re = new RegExp(pattern)
        tests.push((r) => r[col] != null && re.test(r[col]))
      } else if (op === 'in') {
        const values = new Set(unquote(pattern))
        tests.push((r) => values.has(r[col]))
      } else throw new Error(`unsupported operator ${op}`)
    })
    add('or', (expr) => tests.push(orPredicate(expr)))
    add('order', (col, opts) => orders.push([col, opts?.ascending === false ? -1 : 1]))
    add('range', (from, to) => { range = [from, to] })
    add('limit', (n) => { range = [0, n - 1] })
    const run = () => {
      const error = db.failWhen?.(query)
      if (error) return { data: null, count: null, error }
      const found = db.rows.filter((r) => tests.every((t) => t(r)))
      found.sort((a, b) => {
        for (const [col, dir] of orders) {
          if (a[col] !== b[col]) return a[col] < b[col] ? -dir : dir
        }
        return 0
      })
      if (head) return { data: null, count: found.length, error: null }
      return { data: range ? found.slice(range[0], range[1] + 1) : found, error: null }
    }
    q.then = (resolve, reject) => Promise.resolve().then(run).then(resolve, reject)
    db.queries.push(query)
    return q
  }

  /** The reads that fetch the lines of already-chosen slips. */
  db.lineReads = () => db.queries.filter((q) => q.steps.some((s) => s[0] === 'filter' && s[2] === 'in'))
  db.spellingReads = () => db.queries.filter((q) => q.steps.some((s) => s[0] === 'filter' && s[2] === 'match'))

  return db
}

let nextId = 0
export function line(over = {}) {
  nextId += 1
  return {
    id: String(nextId).padStart(6, '0'),
    issue_number: 'GC/MIS/0001/0326',
    work_order_no: 'GCKR/JC/1',
    event_date: '2026-03-10',
    country: 'KSA',
    currency: 'SAR',
    site: 'NHC',
    store_code: 'ST-1',
    item_code: 'P-1',
    item_description: 'Oil filter',
    qty: 1,
    line_cost: 10,
    ...over,
  }
}
