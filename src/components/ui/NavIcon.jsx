/**
 * Page icon for the sidebar sub-menu and the Ctrl+K palette: the route's lucide
 * line icon on a small neutral tile, the same quiet style as the module rail.
 * Decorative only (aria-hidden); the label beside it names the page.
 */
export default function NavIcon({ icon: Icon, size = 14, tile = 22, className = '', iconProps = {} }) {
  if (!Icon) return null
  return (
    <span
      className={`nav-icon-tile inline-grid place-items-center flex-shrink-0 rounded-md ${className}`}
      style={{ width: tile, height: tile }}
      aria-hidden="true"
    >
      <Icon size={size} aria-hidden="true" {...iconProps} />
    </span>
  )
}
