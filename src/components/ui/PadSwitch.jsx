import { Grip } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'

/** The small button beside a field that brings the number pad (back) up. */
export default function PadSwitch({ disabled, label, onClick }) {
  const { t } = useLanguage()
  const name = label ? t('common.numberPad.openFor', { label }) : t('common.numberPad.open')
  return (
    <button type="button" className="tp-numpad-open" disabled={disabled} onClick={onClick}
      aria-label={name} title={t('common.numberPad.open')}>
      <Grip size={20} aria-hidden="true" />
    </button>
  )
}
