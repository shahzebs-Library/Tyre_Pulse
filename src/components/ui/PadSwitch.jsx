import { Grip } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'

/** The small button beside a field that brings the number pad (back) up. */
export default function PadSwitch({ disabled, label, onClick }) {
  const { t } = useLanguage()
  const name = label ? t('common.numberPad.openFor', { label }) : t('common.numberPad.open')
  return (
    // A tap leaves the focus in the field, so a field that saves when it is left
    // does not save half-way through a switch.
    <button type="button" className="tp-numpad-open" disabled={disabled} onClick={onClick}
      onMouseDown={(e) => e.preventDefault()}
      aria-label={name} title={t('common.numberPad.open')}>
      <Grip size={20} aria-hidden="true" />
    </button>
  )
}
