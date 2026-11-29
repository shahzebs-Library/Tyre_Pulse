import { emptyWashDetails } from '../../lib/washDetails'
import { useLanguage } from '../../contexts/LanguageContext'

const CHEMICAL_FIELDS = [['name', 'productName', 160], ['manufacturer', 'manufacturer', 160], ['quantity', 'quantity', 40], ['unit', 'unit', 20], ['dilution', 'dilution', 120], ['sds_url', 'sds', 1000]]

export default function WashDetailsForm({ value, onChange }) {
  const { t } = useLanguage()
  const d = value || emptyWashDetails()
  const update = patch => onChange({ ...d, ...patch })
  const chemical = (i, key, value) => update({ chemicals: d.chemicals.map((c,n) => n === i ? { ...c, [key]: value } : c) })
  return <div className="space-y-4">
    <fieldset className="space-y-3"><legend className="font-semibold">{t('washing.details.chemicals')}</legend>
      <select aria-label={t('washing.details.chemicalUse')} className="input" value={d.chemical_status} onChange={e => update({ chemical_status: e.target.value, chemicals: e.target.value === 'used' ? [{ name: '', manufacturer: '', quantity: '', unit: '', dilution: '', sds_url: '' }] : [] })}>
        <option value="not_recorded">{t('washing.details.notRecorded')}</option><option value="none">{t('washing.details.none')}</option><option value="used">{t('washing.details.used')}</option>
      </select>
      {d.chemicals.map((c,i) => <div key={i} className="grid sm:grid-cols-2 gap-2 rounded border border-[var(--input-border)] p-3">
        {CHEMICAL_FIELDS.map(([key,labelKey,max]) => <label key={key} className="text-sm">{t(`washing.details.${labelKey}`)}<input className="input w-full" value={c[key] || ''} maxLength={max} dir={key === 'sds_url' ? 'ltr' : undefined} onChange={e => chemical(i,key,e.target.value)} /></label>)}
        <button type="button" className="btn-secondary" onClick={() => update({ chemicals: d.chemicals.filter((_,n) => n !== i) })}>{t('washing.details.removeProduct')}</button>
      </div>)}
      {d.chemical_status === 'used' && d.chemicals.length < 10 && <button type="button" className="btn-secondary" onClick={() => update({ chemicals: [...d.chemicals,{ name: '' }] })}>{t('washing.details.addProduct')}</button>}
      <p className="text-xs text-[var(--text-muted)]">{t('washing.details.hint')}</p>
    </fieldset>
  </div>
}
