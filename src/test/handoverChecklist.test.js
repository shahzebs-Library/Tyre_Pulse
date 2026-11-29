import { describe, expect, it } from 'vitest'
import {
  HANDOVER_TYPES, NEW_HANDOVER_TYPES, driverReceives, legacyTypeFor, signersFor, vehicleClassFor,
  checklistFor, emptyChecklist, syncChecklist, emptyEquipment, emptyDocuments, defectsFromChecklist,
  validateHandoverDetails, validateMeters, meterWarnings, validateChecklist, validateEquipment,
  validateDocuments, validateOutcome, validateOpenIssues, validateReceiverDecision, openIssuesFrom,
  isExpired, equipmentIssues, checklistSummary, cleanChecklist, cleanEquipment, legacyDetailsText,
  hasFullHandoverColumns, asShift,
} from '../lib/handoverChecklist'
import { partiesFor, PARTY_HANDING, PARTY_RECEIVING } from '../lib/handoverAuthorization'
import en from '../locales/en/handover.json'
import ar from '../locales/ar/handover.json'

const answered = (cls, result = 'ok') => emptyChecklist(cls).map((c) => ({ ...c, result }))

describe('handover types', () => {
  it('offers the seven field types and keeps checkout / checkin readable', () => {
    expect(NEW_HANDOVER_TYPES.map((t) => t.key)).toEqual(['shift_change', 'reassignment', 'to_workshop', 'from_workshop', 'site_transfer', 'yard_in', 'yard_out'])
    expect(HANDOVER_TYPES.map((t) => t.key)).toContain('checkout')
  })

  it('knows who is the picked driver and folds to the legacy type', () => {
    expect(driverReceives('shift_change')).toBe(true)
    expect(driverReceives('to_workshop')).toBe(false)
    expect(driverReceives('yard_in')).toBe(false)
    expect(legacyTypeFor('from_workshop')).toBe('checkout')
    expect(legacyTypeFor('yard_in')).toBe('checkin')
    expect(legacyTypeFor('checkin')).toBe('checkin')
    expect(partiesFor('to_workshop')).toEqual({ driverParty: PARTY_HANDING, otherParty: PARTY_RECEIVING })
    expect(partiesFor('shift_change')).toEqual({ driverParty: PARTY_RECEIVING, otherParty: PARTY_HANDING })
  })

  it('names the signers and who must accept', () => {
    expect(signersFor('shift_change')).toEqual({ handing: 'Outgoing driver', receiving: 'Incoming driver', supervisor: true, receiverAccepts: true })
    expect(signersFor('to_workshop').receiverAccepts).toBe(false)
  })

  it('every type, check, item and document has an English and Arabic label', () => {
    for (const t of HANDOVER_TYPES) for (const f of ['label', 'sub', 'handing', 'receiving']) {
      expect(typeof en.types[t.key][f]).toBe('string')
      expect(typeof ar.types[t.key][f]).toBe('string')
    }
    for (const c of [...checklistFor('mixer'), ...checklistFor('pump')]) {
      expect(typeof en.checklist.items[c.key]).toBe('string')
      expect(typeof ar.checklist.items[c.key]).toBe('string')
    }
    for (const e of emptyEquipment()) expect(typeof ar.equipment.items[e.key]).toBe('string')
    for (const d of emptyDocuments()) expect(typeof ar.documents.items[d.key]).toBe('string')
  })

  it('no user text uses an em or en dash', () => {
    expect(JSON.stringify(en)).not.toMatch(/[–—]/)
    expect(JSON.stringify(ar)).not.toMatch(/[–—]/)
  })
})

describe('vehicle class and checklist', () => {
  it('reads the class from the fleet type, then the asset prefix', () => {
    expect(vehicleClassFor('TR-MIXER')).toBe('mixer')
    expect(vehicleClassFor('PUMPS')).toBe('pump')
    expect(vehicleClassFor('Spider pump')).toBe('pump')
    expect(vehicleClassFor('Line Pump')).toBe('pump')
    expect(vehicleClassFor('', 'TM514')).toBe('mixer')
    expect(vehicleClassFor(null, 'MP083')).toBe('pump')
    expect(vehicleClassFor('Pickup', 'PL077')).toBe('general')
  })

  it('mixers add drum and chute, pumps add boom and outriggers', () => {
    const mixer = checklistFor('mixer').map((c) => c.key)
    expect(mixer).toContain('tyres_wheel_nuts')
    expect(mixer).toContain('chute_pins')
    expect(mixer).not.toContain('boom')
    expect(checklistFor('pump').map((c) => c.key)).toContain('outriggers')
    expect(checklistFor('general')).toHaveLength(10)
  })

  it('switching class keeps answers that still apply', () => {
    const list = emptyChecklist('general').map((c) => (c.key === 'horn' ? { ...c, result: 'defect', note: 'Weak' } : c))
    const mixer = syncChecklist(list, 'mixer')
    expect(mixer).toHaveLength(15)
    expect(mixer.find((c) => c.key === 'horn')).toMatchObject({ result: 'defect', note: 'Weak' })
    expect(mixer.find((c) => c.key === 'drum').result).toBe('')
  })

  it('a defect needs a note and a photo; every check must be answered', () => {
    expect(validateChecklist(emptyChecklist('general')).join(' ')).toMatch(/10 left/)
    expect(validateChecklist(answered('general'))).toEqual([])
    const bad = answered('general').map((c) => (c.key === 'mirrors' ? { ...c, result: 'defect' } : c))
    const errs = validateChecklist(bad)
    expect(errs.some((e) => /Describe the defect/.test(e))).toBe(true)
    expect(errs.some((e) => /Add a photo/.test(e))).toBe(true)
    const fixed = bad.map((c) => (c.key === 'mirrors' ? { ...c, note: 'Cracked', photo: 'tp-storage://tyre-photos/x.jpg' } : c))
    expect(validateChecklist(fixed)).toEqual([])
    expect(defectsFromChecklist(fixed)).toEqual([{ key: 'mirrors', item: 'Mirrors', note: 'Cracked', photo: 'tp-storage://tyre-photos/x.jpg', source: 'checklist' }])
    expect(checklistSummary(fixed)).toMatchObject({ ok: 9, defect: 1, unanswered: 0 })
  })
})

describe('details, meters, equipment, documents, outcome', () => {
  it('a shift change needs a shift, a site transfer a different to-site', () => {
    expect(validateHandoverDetails({ handover_type: 'shift_change' }).join(' ')).toMatch(/shift/)
    expect(validateHandoverDetails({ handover_type: 'shift_change', shift: 'day' })).toEqual([])
    expect(validateHandoverDetails({ handover_type: 'site_transfer' }).join(' ')).toMatch(/site the vehicle is moving to/)
    expect(validateHandoverDetails({ handover_type: 'site_transfer', to_site: 'nhc', site: 'NHC' }).join(' ')).toMatch(/different/)
    expect(validateHandoverDetails({ handover_type: 'nope' })).toEqual(['Choose a handover type.'])
    expect(asShift('NIGHT')).toBe('night')
    expect(asShift('evening')).toBeNull()
  })

  it('meters refuse a lower reading and a bad AdBlue level, and warn on a big jump', () => {
    expect(validateMeters({ odometer_km: '90' }, { prevOdometer: 100 }).join(' ')).toMatch(/lower than the previous/)
    expect(validateMeters({ adblue_pct: '101' }).join(' ')).toMatch(/AdBlue/)
    expect(validateMeters({ adblue_pct: 'x' }).join(' ')).toMatch(/must be a number/)
    expect(validateMeters({ odometer_km: '', fuel_level_pct: '', hour_meter: '' }, { prevOdometer: 5 })).toEqual([])
    expect(meterWarnings({ odometer_km: '5000' }, { prevOdometer: 1000 })).toHaveLength(1)
    expect(meterWarnings({ odometer_km: '1100' }, { prevOdometer: 1000 })).toHaveLength(0)
  })

  it('equipment must be answered and keys counted', () => {
    expect(validateEquipment(emptyEquipment()).join(' ')).toMatch(/9 left/)
    const all = emptyEquipment().map((e) => ({ ...e, present: true }))
    expect(validateEquipment(all).join(' ')).toMatch(/how many keys/)
    expect(validateEquipment(all.map((e) => (e.key === 'keys' ? { ...e, count: '2' } : e)))).toEqual([])
    const now = new Date('2026-11-28T10:00:00Z')
    expect(isExpired('2026-11-01', now)).toBe(true)
    expect(isExpired('2027-01-01', now)).toBe(false)
    expect(isExpired('', now)).toBe(false)
    const eq = all.map((e) => (e.key === 'jack' ? { ...e, present: false } : e.key === 'fire_extinguisher' ? { ...e, expiry: '2026-01-01' } : e))
    expect(equipmentIssues(eq, now)).toEqual({ missing: ['Jack'], expired: ['Fire extinguisher'] })
  })

  it('documents must be answered', () => {
    expect(validateDocuments(emptyDocuments()).length).toBe(1)
    expect(validateDocuments(emptyDocuments().map((d) => ({ ...d, present: false })))).toEqual([])
  })

  it('outcome needs fit or unfit, and an unfit vehicle needs a reason', () => {
    expect(validateOutcome({}).length).toBe(1)
    expect(validateOutcome({ fit_to_drive: false }).join(' ')).toMatch(/not fit/)
    expect(validateOutcome({ fit_to_drive: false, notes: 'Brakes' })).toEqual([])
    expect(validateOutcome({ fit_to_drive: true })).toEqual([])
  })

  it('a refusal needs a reason', () => {
    expect(validateReceiverDecision('refused', '').length).toBe(1)
    expect(validateReceiverDecision('refused', 'Brakes soft')).toEqual([])
    expect(validateReceiverDecision('accepted', '')).toEqual([])
    expect(validateReceiverDecision('accepted_with_notes', '').length).toBe(1)
    expect(validateReceiverDecision('maybe', 'x').length).toBe(1)
  })
})

describe('open issues', () => {
  it('summarises the previous handover and asks for a review only when there are issues', () => {
    expect(openIssuesFrom(null)).toBeNull()
    expect(openIssuesFrom({})).toBeNull()
    const clean = openIssuesFrom({ handover_id: 'h1', defects: [], damages: [], equipment: [], fit_to_drive: true })
    expect(clean.hasIssues).toBe(false)
    expect(validateOpenIssues({}, clean)).toEqual([])
    const dirty = openIssuesFrom({ id: 'h2', defects: [{ item: 'Horn' }], equipment: [{ key: 'jack', item: 'Jack', present: false }], fit_to_drive: false })
    expect(dirty).toMatchObject({ handoverId: 'h2', unfit: true, missingEquipment: ['Jack'], hasIssues: true })
    expect(validateOpenIssues({}, dirty).length).toBe(1)
    expect(validateOpenIssues({ open_issues_reviewed: true }, dirty)).toEqual([])
  })
})

describe('storage shape', () => {
  it('cleans unknown results, unsafe photos and bad counts', () => {
    expect(cleanChecklist([{ key: 'horn', result: 'broken', photo: 'javascript:x' }, null, { result: 'ok' }]))
      .toEqual([{ key: 'horn', item: 'Horn', result: null, note: null, photo: null }])
    expect(cleanEquipment([{ key: 'keys', present: true, count: '3.7', expiry: 'soon' }]))
      .toEqual([{ key: 'keys', item: 'Keys', present: true, count: 3, expiry: null }])
  })

  it('writes the details into a notes summary for an old database', () => {
    const text = legacyDetailsText({ handover_type: 'site_transfer', to_site: 'NHC', adblue_pct: 30, fit_to_drive: true, checklist: [{ result: 'ok' }] })
    expect(text).toMatch(/Site transfer/)
    expect(text).toMatch(/Moving to site: NHC/)
    expect(text).toMatch(/AdBlue: 30%/)
    expect(text).toMatch(/1 OK/)
    expect(legacyDetailsText({ handover_type: 'checkout' })).toBe('')
  })

  it('tells a full row from an old one', () => {
    expect(hasFullHandoverColumns({ receiver_decision: 'pending' })).toBe(true)
    expect(hasFullHandoverColumns({ handover_type: 'checkout' })).toBe(false)
  })
})
