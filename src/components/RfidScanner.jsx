import { useState, useEffect, useRef, useCallback } from 'react'
import { useNavigate } from 'react-router-dom'
import { motion, AnimatePresence } from 'framer-motion'
import {
  X, Radio, Keyboard, CheckCircle, AlertCircle, Loader2, Search,
  RefreshCw, MapPin, Clock, Battery, Signal, Tag, Package,
  Truck, ClipboardCheck, Navigation, History,
} from 'lucide-react'
import { supabase } from '../lib/supabase'
import { sanitizeSearchTerm, escapeLike } from '../lib/searchFilter'
import { useLanguage } from '../contexts/LanguageContext'

// Theme-aware fills: a tint of the theme's own text colour, so the panels read on
// the near-black dark base and on the light base alike. In dark mode these
// resolve to the same white tints the scanner always used.
const TINT = (pct) => `color-mix(in srgb, var(--text-primary) ${pct}%, transparent)`

function barcodeDetectorSupported() {
  return typeof window !== 'undefined' && 'BarcodeDetector' in window
}

const STATUS_STYLES = {
  available:   { bg: 'rgba(59,130,246,0.12)', border: 'rgba(59,130,246,0.35)', text: '#60a5fa', label: 'Available' },
  assigned:    { bg: 'rgba(13,148,136,0.12)',  border: 'rgba(13,148,136,0.35)',  text: '#14b8a6', label: 'Assigned' },
  attached:    { bg: 'rgba(22,163,74,0.12)',   border: 'rgba(22,163,74,0.35)',   text: '#16a34a', label: 'Attached' },
  removed:     { bg: 'rgba(156,163,175,0.12)', border: 'rgba(156,163,175,0.35)',  text: '#9ca3af', label: 'Removed' },
  lost:        { bg: 'rgba(239,68,68,0.12)',   border: 'rgba(239,68,68,0.35)',  text: '#f87171', label: 'Lost' },
  damaged:     { bg: 'rgba(235,104,52,0.12)',  border: 'rgba(235,104,52,0.35)',  text: '#fb923c', label: 'Damaged' },
  // rfid_tags.status CHECK: active | unassigned | retired
  active:      { bg: 'rgba(22,163,74,0.12)',   border: 'rgba(22,163,74,0.35)',   text: '#16a34a', label: 'Active' },
  unassigned:  { bg: 'rgba(59,130,246,0.12)', border: 'rgba(59,130,246,0.35)', text: '#60a5fa', label: 'Unassigned' },
  retired:     { bg: 'rgba(156,163,175,0.12)', border: 'rgba(156,163,175,0.35)',  text: '#9ca3af', label: 'Retired' },
}

const TAG_TYPE_ICONS = {
  UHF: Radio,
  HF:  Radio,
  NFC: Radio,
  Barcode: Tag,
}

export default function RfidScanner({ onClose, onResult }) {
  const navigate = useNavigate()
  const { t } = useLanguage()
  const [mode, setMode] = useState('camera')
  const [scanning, setScanning] = useState(false)
  const [error, setError] = useState(null)
  const [result, setResult] = useState(null)
  const [manualTag, setManualTag] = useState('')
  const [loading, setLoading] = useState(false)
  const [hasBarcodeApi] = useState(barcodeDetectorSupported)
  const [readHistory, setReadHistory] = useState([])

  const videoRef = useRef(null)
  const streamRef = useRef(null)
  const intervalRef = useRef(null)
  const canvasRef = useRef(null)
  const detectorRef = useRef(null)

  const stopCamera = useCallback(() => {
    if (intervalRef.current) { clearInterval(intervalRef.current); intervalRef.current = null }
    streamRef.current?.getTracks().forEach(t => t.stop())
    streamRef.current = null
  }, [])

  const lookupTag = useCallback(async (raw) => {
    const tagUid = (raw || '').trim()
    if (!tagUid) return
    stopCamera()
    setScanning(false)
    setLoading(true)
    try {
      // Primary: RFID tag lookup. The live column is rfid_tags.tag_id, and
      // rfid_tags has no foreign key to tyre_records: the tyre is found by the
      // tag's tyre_serial (serial_no), case-insensitively.
      const { data: tagData } = await supabase
        .from('rfid_tags')
        .select('id,tag_id,tyre_serial,asset_no,site,status,last_scanned_at,notes,country')
        .ilike('tag_id', escapeLike(tagUid))
        .limit(1)
        .maybeSingle()

      let tagTyre = null
      if (tagData?.tyre_serial) {
        const { data: t } = await supabase
          .from('tyre_records')
          .select('id,serial_no,asset_no,brand,site,status,tread_depth,pressure:pressure_reading,risk_level,cost:cost_per_tyre')
          .ilike('serial_no', escapeLike(String(tagData.tyre_serial).trim()))
          .order('created_at', { ascending: false })
          .limit(1)
          .maybeSingle()
        tagTyre = t || null
      }
      let finalResult = { tag_uid: tagUid, tag: tagData, tyre: null }

      if (tagTyre) {
        finalResult.tyre = tagTyre
      } else if (!tagData) {
        // Secondary: Try to find tyre by serial or asset number directly
        const { data: tyreData } = await supabase
          .from('tyre_records')
          .select('id,serial_no,asset_no,brand,site,status,tread_depth,pressure:pressure_reading,risk_level,cost:cost_per_tyre')
          .or(`serial_no.ilike.${sanitizeSearchTerm(tagUid)},asset_no.ilike.${sanitizeSearchTerm(tagUid)}`)
          .limit(1)
          .maybeSingle()
        
        if (tyreData) {
          finalResult.tyre = tyreData
          finalResult.tag = null
        }

        // Third: Try vehicle fleet
        const { data: fleetData } = await supabase
          .from('vehicle_fleet')
          .select('asset_no,vehicle_type,site,registration_no')
          .or(`asset_no.ilike.${sanitizeSearchTerm(tagUid)},registration_no.ilike.${sanitizeSearchTerm(tagUid)}`)
          .limit(1)
          .maybeSingle()
        
        if (fleetData) {
          finalResult.fleet = fleetData
        }
      }

      // Fetch read history for this tag
      if (tagData) {
        const { data: history } = await supabase
          .from('rfid_read_events')
          .select('read_at,zone_name,rssi,antenna')
          .eq('tag_id', tagData.tag_id)
          .order('read_at', { ascending: false })
          .limit(50)
        setReadHistory(history || [])
      }

      setResult(finalResult)
    } catch {
      setResult({ tag_uid: tagUid, tag: null, tyre: null, fleet: null })
    } finally {
      setLoading(false)
    }
  }, [stopCamera])

  const startCamera = useCallback(async () => {
    setError(null)
    setResult(null)
    setReadHistory([])
    setScanning(true)
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: 'environment', width: { ideal: 1280 }, height: { ideal: 720 } },
      })
      streamRef.current = stream
      if (videoRef.current) {
        videoRef.current.srcObject = stream
        await videoRef.current.play()
      }

      if (hasBarcodeApi) {
        detectorRef.current = new window.BarcodeDetector({
          formats: ['qr_code', 'code_128', 'code_39', 'ean_13', 'ean_8', 'upc_a', 'data_matrix'],
        })
        if (!canvasRef.current) canvasRef.current = document.createElement('canvas')
        const ctx = canvasRef.current.getContext('2d')

        intervalRef.current = setInterval(async () => {
          const vid = videoRef.current
          if (!vid || vid.readyState < 2 || !streamRef.current) return
          canvasRef.current.width = vid.videoWidth
          canvasRef.current.height = vid.videoHeight
          ctx.drawImage(vid, 0, 0)
          try {
            const codes = await detectorRef.current.detect(canvasRef.current)
            if (codes.length > 0) {
              clearInterval(intervalRef.current)
              lookupTag(codes[0].rawValue)
            }
          } catch {
            // ignore individual frame errors
          }
        }, 200)
      }
    } catch (err) {
      setScanning(false)
      setError(
        err.name === 'NotAllowedError' ? 'denied' : 'unavailable',
      )
    }
  }, [hasBarcodeApi, lookupTag])

  useEffect(() => {
    if (mode === 'camera') startCamera()
    return stopCamera
  }, [mode, startCamera, stopCamera])

  useEffect(() => () => stopCamera(), [stopCamera])

  function handleFileCapture(e) {
    const file = e.target.files?.[0]
    if (!file) return
    if (!hasBarcodeApi) {
      setError('unsupported')
      return
    }
    const img = new Image()
    const url = URL.createObjectURL(file)
    img.onload = async () => {
      try {
        const det = new window.BarcodeDetector({ formats: ['qr_code', 'code_128', 'code_39', 'ean_13'] })
        const codes = await det.detect(img)
        if (codes.length > 0) lookupTag(codes[0].rawValue)
        else setError('noBarcode')
      } catch {
        setError('unreadable')
      } finally {
        URL.revokeObjectURL(url)
      }
    }
    img.src = url
  }

  async function handleManualSubmit(e) {
    e.preventDefault()
    await lookupTag(manualTag)
  }

  function handleUse() {
    onResult?.(result)
    onClose?.()
  }

  function resetScan() {
    setResult(null)
    setError(null)
    setManualTag('')
    setReadHistory([])
    if (mode === 'camera') startCamera()
    else setScanning(false)
  }

  function switchMode(m) {
    stopCamera()
    setScanning(false)
    setResult(null)
    setError(null)
    setManualTag('')
    setReadHistory([])
    setMode(m)
  }

  const TagTypeIcon = result?.tag?.tag_type ? TAG_TYPE_ICONS[result.tag.tag_type] || Tag : Tag
  const statusKey = result?.tag?.status ? String(result.tag.status).toLowerCase() : ''
  const statusKnown = Boolean(STATUS_STYLES[statusKey])
  const statusStyle = (statusKnown && STATUS_STYLES[statusKey]) || STATUS_STYLES.attached
  const statusText = t(`rfidScanner.status.${statusKnown ? statusKey : 'attached'}`)

  return (
    <motion.div
      className="fixed inset-0 z-[70] flex flex-col"
      style={{ background: 'var(--bg-base)', color: 'var(--text-primary)', touchAction: 'none' }}
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: 20 }}
      transition={{ duration: 0.22, ease: [0.22, 1, 0.36, 1] }}
    >
      {/* Header */}
      <div
        className="flex items-center justify-between px-4 py-3 flex-shrink-0"
        style={{ borderBottom: '1px solid rgba(22,163,74,0.15)' }}
      >
        <div className="flex items-center gap-3">
          <div
            className="w-9 h-9 rounded-xl flex items-center justify-center"
            style={{ background: 'rgba(22,163,74,0.12)', border: '1px solid rgba(22,163,74,0.3)' }}
          >
            <Radio className="w-4.5 h-4.5 text-green-400" style={{ width: 18, height: 18 }} />
          </div>
          <div>
            <p className="text-sm font-bold text-white leading-tight">{t('rfidScanner.title')}</p>
            <p className="text-[10px] text-gray-500">{t('rfidScanner.subtitle')}</p>
          </div>
        </div>
        <button
          onClick={() => { stopCamera(); onClose?.() }}
          className="w-8 h-8 flex items-center justify-center rounded-xl text-gray-500 hover:text-white transition-colors"
          style={{ background: TINT(6), border: `1px solid ${TINT(8)}` }}
          aria-label={t('rfidScanner.close')}
        >
          <X className="w-4 h-4" />
        </button>
      </div>

      {/* Mode switcher */}
      <div className="flex gap-2 px-4 pt-3 pb-1 flex-shrink-0">
        {[
          { id: 'camera', label: t('rfidScanner.mode.camera'), Icon: Radio },
          { id: 'manual', label: t('rfidScanner.mode.manual'), Icon: Keyboard },
        ].map(({ id, label, Icon }) => (
          <button
            key={id}
            onClick={() => switchMode(id)}
            className="flex-1 flex items-center justify-center gap-1.5 py-2 rounded-xl text-xs font-semibold transition-all"
            style={mode === id
              ? { background: 'rgba(22,163,74,0.14)', border: '1px solid rgba(22,163,74,0.35)', color: '#16a34a' }
              : { background: TINT(4), border: `1px solid ${TINT(6)}`, color: 'var(--text-muted)' }}
          >
            <Icon className="w-3.5 h-3.5" /> {label}
          </button>
        ))}
      </div>

      {/* Scrollable body */}
      <div className="flex-1 overflow-y-auto px-4 pb-6 pt-2 flex flex-col gap-4">

        {/* Camera view */}
        {mode === 'camera' && !result && !loading && (
          <div className="flex flex-col gap-3">
            <div
              className="relative rounded-2xl overflow-hidden w-full"
              style={{
                aspectRatio: '4/3',
                // A grey panel, not pure black, while the camera starts or when
                // it cannot open (owner rule: dark is charcoal, never black).
                background: 'var(--surface-2)',
                border: '1px solid var(--border-dim)',
                boxShadow: '0 8px 24px rgba(0,0,0,0.25)',
              }}
            >
              <video
                ref={videoRef}
                className="w-full h-full object-cover"
                playsInline
                muted
                autoPlay
              />

              {scanning && !error && (
                <>
                  {/* Corner guides */}
                  <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
                    <div className="relative" style={{ width: 200, height: 200 }}>
                      {[
                        ['top-0 left-0 border-t-2 border-l-2 rounded-tl-lg'],
                        ['top-0 right-0 border-t-2 border-r-2 rounded-tr-lg'],
                        ['bottom-0 left-0 border-b-2 border-l-2 rounded-bl-lg'],
                        ['bottom-0 right-0 border-b-2 border-r-2 rounded-br-lg'],
                      ].map(([cls], i) => (
                        <div key={i} className={`absolute w-7 h-7 ${cls}`} style={{ borderColor: '#4ade80' }} />
                      ))}

                      {/* Animated scan line */}
                      <motion.div
                        className="absolute left-0 right-0 h-0.5"
                        style={{ background: 'linear-gradient(90deg, transparent, #4ade80, transparent)' }}
                        animate={{ top: ['15%', '85%', '15%'] }}
                        transition={{ duration: 2.4, repeat: Infinity, ease: 'easeInOut' }}
                      />
                    </div>
                  </div>
                  <p className="absolute bottom-3 inset-x-0 text-center text-[11px] text-green-400 font-semibold">
                    {hasBarcodeApi ? t('rfidScanner.camera.point') : t('rfidScanner.camera.capturePrompt')}
                  </p>
                </>
              )}

              {error && (
                <div className="absolute inset-0 flex flex-col items-center justify-center gap-3 p-6">
                  <AlertCircle className="w-10 h-10 text-red-400" />
                  <p className="text-sm text-red-300 text-center font-medium leading-relaxed">{t(`rfidScanner.errors.${error}`)}</p>
                </div>
              )}
            </div>

            {/* iOS file-capture fallback */}
            {!error && (
              <label
                className="flex items-center justify-center gap-2 py-3 rounded-xl text-sm font-semibold cursor-pointer active:opacity-70 transition-opacity"
                style={{ background: 'rgba(22,163,74,0.08)', border: '1px solid rgba(22,163,74,0.25)', color: '#16a34a' }}
              >
                <Radio className="w-4 h-4" />
                {hasBarcodeApi ? t('rfidScanner.camera.capture') : t('rfidScanner.camera.captureIos')}
                <input
                  type="file"
                  accept="image/*"
                  capture="environment"
                  className="sr-only"
                  onChange={handleFileCapture}
                />
              </label>
            )}
          </div>
        )}

        {/* Manual entry */}
        {mode === 'manual' && !result && !loading && (
          <form onSubmit={handleManualSubmit} className="flex flex-col gap-3">
            <div
              className="rounded-2xl p-4 flex flex-col gap-2"
              style={{ background: TINT(4), border: `1px solid ${TINT(8)}` }}
            >
              <label className="text-[10px] font-bold text-gray-500 uppercase tracking-widest">
                {t('rfidScanner.manual.label')}
              </label>
              <p className="text-[10px] text-gray-600">{t('rfidScanner.manual.hint')}</p>
              <input
                type="text"
                value={manualTag}
                onChange={e => setManualTag(e.target.value.toUpperCase())}
                placeholder={t('rfidScanner.manual.placeholder')}
                className="w-full bg-transparent text-white placeholder-gray-700 focus:outline-none text-base font-mono caret-green-400"
                autoFocus
                autoCapitalize="characters"
                autoCorrect="off"
                spellCheck={false}
                inputMode="text"
              />
            </div>
            <button
              type="submit"
              disabled={!manualTag.trim() || loading}
              className="flex items-center justify-center gap-2 py-3.5 rounded-xl text-sm font-bold text-[#fff] transition-opacity disabled:opacity-40"
              style={{ background: 'linear-gradient(135deg, #16a34a, #15803d)', boxShadow: '0 0 20px rgba(22,163,74,0.3)' }}
            >
              {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : <Search className="w-4 h-4" />}
              {t('rfidScanner.manual.lookup')}
            </button>
          </form>
        )}

        {/* Loading */}
        {loading && (
          <div className="flex flex-col items-center justify-center py-16 gap-4">
            <motion.div
              animate={{ rotate: 360 }}
              transition={{ duration: 1, repeat: Infinity, ease: 'linear' }}
            >
              <Loader2 className="w-8 h-8 text-green-400" />
            </motion.div>
            <p className="text-sm text-gray-400 font-medium">{t('rfidScanner.loading')}</p>
          </div>
        )}

        {/* Result */}
        {result && !loading && (
          <div className="flex flex-col gap-3">
            <motion.div
              className="rounded-2xl overflow-hidden"
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.25 }}
              style={{
                border: `1px solid ${
                  result.tag ? statusStyle.border :
                  result.tyre ? 'rgba(22,163,74,0.35)' :
                  result.fleet ? 'rgba(59,130,246,0.35)' :
                  'rgba(239,68,68,0.35)'
                }`,
              }}
            >
              {/* Result header */}
              <div
                className="flex items-center gap-3 px-4 py-3.5"
                style={{
                  background: result.tag ? statusStyle.bg :
                    result.tyre ? 'rgba(22,163,74,0.08)' :
                    result.fleet ? 'rgba(59,130,246,0.08)' :
                      'rgba(239,68,68,0.08)',
                }}
              >
                {result.tag ? (
                  <TagTypeIcon className="w-5 h-5 text-green-400 flex-shrink-0" />
                ) : result.tyre ? (
                  <CheckCircle className="w-5 h-5 text-green-400 flex-shrink-0" />
                ) : result.fleet ? (
                  <ClipboardCheck className="w-5 h-5 text-blue-400 flex-shrink-0" />
                ) : (
                  <AlertCircle className="w-5 h-5 text-red-400 flex-shrink-0" />
                )}
                <div>
                  <p className="text-sm font-bold text-white font-mono leading-tight">{result.tag_uid}</p>
                  <p className={`text-xs mt-0.5 ${
                    result.tag ? `text-white` :
                    result.tyre ? 'text-green-400' :
                    result.fleet ? 'text-blue-400' :
                    'text-red-400'
                  }`}>
                    {result.tag ? t('rfidScanner.result.tag', { status: statusText }) :
                     result.tyre ? t('rfidScanner.result.tyre') :
                     result.fleet ? t('rfidScanner.result.fleet') :
                       t('rfidScanner.result.none')}
                  </p>
                </div>
                {result.tag?.status && (
                  <span
                    className="ml-auto text-[10px] font-bold px-2 py-0.5 rounded-full flex-shrink-0"
                    style={{ background: statusStyle.bg, border: `1px solid ${statusStyle.border}`, color: statusStyle.text }}
                  >
                    {statusKnown ? statusText : result.tag.status}
                  </span>
                )}
              </div>

              {/* RFID Tag details grid */}
              {result.tag && (
                <div
                  className="px-4 py-3 grid grid-cols-2 gap-3"
                  style={{ borderTop: `1px solid ${TINT(5)}` }}
                >
                  {[
                    [t('rfidScanner.field.tag'), result.tag.tag_id],
                    [t('rfidScanner.field.tyreSerial'), result.tag.tyre_serial],
                    [t('rfidScanner.field.asset'), result.tag.asset_no],
                    [t('rfidScanner.field.site'), result.tag.site],
                    [t('rfidScanner.field.lastSeen'), result.tag.last_scanned_at ? new Date(result.tag.last_scanned_at).toLocaleString() : null],
                    [t('rfidScanner.field.notes'), result.tag.notes],
                  ].filter(([, v]) => v).map(([label, value]) => (
                    <div key={label}>
                      <p className="text-[9px] font-bold text-gray-600 uppercase tracking-widest">{label}</p>
                      <p className="text-sm font-semibold text-white mt-0.5">{value}</p>
                    </div>
                  ))}
                </div>
              )}

              {/* Tyre details grid */}
              {result.tyre && (
                <div
                  className="px-4 py-3 grid grid-cols-2 gap-3"
                  style={{ borderTop: `1px solid ${TINT(5)}` }}
                >
                  {[
                    [t('rfidScanner.field.asset'), result.tyre.asset_no],
                    [t('rfidScanner.field.brand'), result.tyre.brand],
                    [t('rfidScanner.field.site'), result.tyre.site],
                    [t('rfidScanner.field.status'), result.tyre.status],
                    [t('rfidScanner.field.tread'), result.tyre.tread_depth != null ? `${result.tyre.tread_depth} mm` : null],
                    [t('rfidScanner.field.pressure'), result.tyre.pressure != null ? `${result.tyre.pressure} PSI` : null],
                  ].filter(([, v]) => v).map(([label, value]) => (
                    <div key={label}>
                      <p className="text-[9px] font-bold text-gray-600 uppercase tracking-widest">{label}</p>
                      <p className="text-sm font-semibold text-white mt-0.5">{value}</p>
                    </div>
                  ))}
                </div>
              )}

              {/* Fleet/asset details grid */}
              {result.fleet && (
                <div
                  className="px-4 py-3 grid grid-cols-2 gap-3"
                  style={{ borderTop: `1px solid ${TINT(5)}` }}
                >
                  {[
                    [t('rfidScanner.field.assetNo'), result.fleet.asset_no],
                    [t('rfidScanner.field.vehicleType'), result.fleet.vehicle_type],
                    [t('rfidScanner.field.site'), result.fleet.site],
                    [t('rfidScanner.field.registration'), result.fleet.registration_no],
                  ].filter(([, v]) => v).map(([label, value]) => (
                    <div key={label}>
                      <p className="text-[9px] font-bold text-gray-600 uppercase tracking-widest">{label}</p>
                      <p className="text-sm font-semibold text-white mt-0.5">{value}</p>
                    </div>
                  ))}
                </div>
              )}
            </motion.div>

            {/* Read History */}
            {readHistory.length > 0 && (
              <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="rounded-2xl overflow-hidden"
                style={{ background: TINT(4), border: `1px solid ${TINT(8)}` }}
              >
                <div className="px-4 py-3 border-b border-white/5 flex items-center gap-2">
                  <History className="w-4 h-4 text-green-400" />
                  <p className="text-sm font-bold text-white">{t('rfidScanner.reads.title')}</p>
                </div>
                <div className="max-h-48 overflow-y-auto">
                  <table className="w-full text-xs">
                    <thead className="bg-white/2">
                      <tr className="text-left text-[10px] text-gray-500 uppercase">
                        <th className="px-3 py-2">{t('rfidScanner.reads.dateTime')}</th>
                        <th className="px-3 py-2">{t('rfidScanner.reads.zone')}</th>
                        <th className="px-3 py-2">{t('rfidScanner.reads.rssi')}</th>
                      </tr>
                    </thead>
                    <tbody>
                      {readHistory.map((read, idx) => (
                        <tr key={idx} className="border-t border-white/3">
                          <td className="px-3 py-1.5 text-white font-mono">
                            {new Date(read.read_at).toLocaleString()}
                          </td>
                          <td className="px-3 py-1.5 text-gray-400">{read.zone_name || '-'}</td>
                          <td className="px-3 py-1.5">
                            {read.rssi ? (
                              <span className={`text-[10px] px-1.5 py-0.5 rounded ${
                                read.rssi > -50 ? 'text-green-400 bg-green-400/10' :
                                read.rssi > -70 ? 'text-yellow-400 bg-yellow-400/10' :
                                'text-red-400 bg-red-400/10'
                              }`}>
                                {read.rssi} dBm
                              </span>
                            ) : '-'}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </motion.div>
            )}

            {/* Actions */}
            <div className="flex gap-2">
              <button
                onClick={resetScan}
                className="flex-1 flex items-center justify-center gap-1.5 py-3.5 rounded-xl text-sm font-bold text-gray-300 transition-opacity active:opacity-75"
                style={{ background: TINT(6), border: `1px solid ${TINT(8)}` }}
              >
                <RefreshCw className="w-3.5 h-3.5" /> {t('rfidScanner.actions.scanAgain')}
              </button>
              {result.tyre && (
                <button
                  onClick={() => { stopCamera(); onClose?.(); navigate(`/tyres?search=${encodeURIComponent(result.tyre.serial_no || result.tag_uid)}`) }}
                  className="flex-1 flex items-center justify-center gap-2 py-3.5 rounded-xl text-sm font-bold text-[#fff] transition-opacity active:opacity-75"
                  style={{ background: 'linear-gradient(135deg, #2563eb, #1d4ed8)', boxShadow: '0 0 20px rgba(59,130,246,0.3)' }}
                >
                  <Package className="w-4 h-4" /> {t('rfidScanner.actions.viewTyre')}
                </button>
              )}
              {result.fleet && (
                <button
                  onClick={() => { stopCamera(); onClose?.(); navigate(`/fleet-master?search=${encodeURIComponent(result.tag_uid)}`) }}
                  className="flex-1 flex items-center justify-center gap-2 py-3.5 rounded-xl text-sm font-bold text-[#fff] transition-opacity active:opacity-75"
                  style={{ background: 'linear-gradient(135deg, #2563eb, #1d4ed8)', boxShadow: '0 0 20px rgba(59,130,246,0.3)' }}
                >
                  <Truck className="w-4 h-4" /> {t('rfidScanner.actions.viewVehicle')}
                </button>
              )}
            </div>
          </div>
        )}
      </div>
    </motion.div>
  )
}
