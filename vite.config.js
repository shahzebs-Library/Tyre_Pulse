import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import { VitePWA } from 'vite-plugin-pwa'
import path from 'path'
import { fileURLToPath } from 'url'
import { readFileSync } from 'fs'
import { execSync } from 'child_process'
import { releaseBuild } from './scripts/release-build.mjs'
import { assertPublicEnv } from './src/lib/publicEnvSecurity.js'

const __dirname = path.dirname(fileURLToPath(import.meta.url))

/**
 * The build's release string: `<package.json version>+<short git sha>`.
 * Precedence: an explicit VITE_APP_VERSION wins; otherwise the sha comes from
 * Vercel (VERCEL_GIT_COMMIT_SHA), then `git rev-parse`, and when neither is
 * available it is just the version. It NEVER throws - a missing git binary or
 * a tarball checkout must not fail a production build. Exported for tests.
 */
export function resolveAppVersion({ env = process.env, pkgVersion, gitSha } = {}) {
  const explicit = typeof env.VITE_APP_VERSION === 'string' ? env.VITE_APP_VERSION.trim() : ''
  if (explicit) return explicit.slice(0, 40)
  let version = pkgVersion
  if (version === undefined) {
    try { version = JSON.parse(readFileSync(path.resolve(__dirname, 'package.json'), 'utf8')).version } catch { version = '' }
  }
  version = typeof version === 'string' ? version.trim() : ''
  let sha = typeof env.VERCEL_GIT_COMMIT_SHA === 'string' ? env.VERCEL_GIT_COMMIT_SHA.trim() : ''
  if (!sha && gitSha === undefined) {
    try {
      sha = execSync('git rev-parse --short HEAD', { cwd: __dirname, stdio: ['ignore', 'pipe', 'ignore'], timeout: 5000 }).toString().trim()
    } catch { sha = '' }
  } else if (!sha) {
    sha = typeof gitSha === 'string' ? gitSha.trim() : ''
  }
  sha = /^[0-9a-f]{4,40}$/i.test(sha) ? sha.slice(0, 7).toLowerCase() : ''
  if (version && sha) return `${version}+${sha}`
  return version || sha || ''
}

export default defineConfig(({ mode }) => {
  assertPublicEnv(loadEnv(mode, process.cwd(), 'VITE_'))
  const release = releaseBuild()
  const env = { ...process.env, ...loadEnv(mode, process.cwd(), '') }
  const appVersion = resolveAppVersion({ env })
  // Deployment tier for Sentry: Vercel's production/preview/development when
  // present, otherwise the Vite mode.
  const appEnv = (env.VITE_APP_ENV || env.VERCEL_ENV || mode || '').trim()
  return {
  define: {
    'import.meta.env.TP_RELEASE': JSON.stringify(release.manifest),
    'import.meta.env.VITE_APP_VERSION': JSON.stringify(appVersion),
    'import.meta.env.VITE_APP_ENV': JSON.stringify(appEnv),
  },
  plugins: [
    react(),
    release.plugin,
    VitePWA({
      // 'prompt': a new deploy is DETECTED automatically (PwaUpdatePrompt polls
      // every 15 min + on refocus) but does NOT hijack the page. The new worker
      // WAITS; the "New version available" toast appears so a user finishes their
      // work first. Hidden tabs never activate a waiting update. Previously 'autoUpdate' + skipWaiting force
      // reloaded the page mid-work and bypassed the toast entirely.
      /**
       * SERVICE WORKER RETIREMENT, STAGE 1 OF 2.
       *
       * WHY. Measured 2026-09-21: 19 people have ever created an inspection and
       * 18 of them carry the Android app, 1,342 of 1,348 inspections were signed
       * through the mobile capture path, and 127 devices are active. Field work
       * moved to the store app, so the browser service worker was precaching
       * 56 MB per user (37 MB of it vehicle artwork swept in by the png glob)
       * to serve a workflow almost nobody performs in a browser any more.
       *
       * WHAT IS NOT LOST. Offline inspection capture survives this. The queue in
       * src/lib/offlineQueue.js is IndexedDB backed and already guards its
       * Background Sync registration behind a feature test; Layout.jsx flushes it
       * on mount, on the window 'online' event, and on reopen. Only background
       * retry while the tab is CLOSED goes away, which was Chromium only and
       * never worked on iOS at all.
       *
       * WHY SELF DESTROYING RATHER THAN DELETING THE PLUGIN. A service worker
       * already installed in someone's browser keeps running and keeps serving
       * its old precached build; removing the plugin never reaches those
       * browsers. This ships a worker whose only job is to unregister itself and
       * drop every cache. Leave it in place for a release, then delete the plugin
       * block, PwaUpdatePrompt and the service worker half of chunkRecovery.
       *
       * ORDER MATTERS: this must go out BEFORE the app moves to
       * app.tyrepulse.app. If the marketing site takes www while workers are
       * still installed there, they are torn down only when /sw.js starts
       * 404ing, which is uncontrolled and hard to diagnose from a bug report.
       *
       * The web app manifest is deliberately KEPT. It costs nothing, and it is
       * what lets an already installed icon keep opening the app.
       */
      selfDestroying: true,
      registerType: 'prompt',
      injectRegister: 'auto',
      includeAssets: [
        'favicon.svg',
        'favicon.ico',
        'apple-touch-icon.png',
        'robots.txt',
        'browserconfig.xml',
        'offline.html',
        'icons/*.png',
      ],
      manifest: {
        id: '/?source=pwa',
        name: 'TyrePulse Fleet Intelligence',
        short_name: 'TyrePulse',
        description: 'Enterprise fleet tyre management and AI-powered intelligence platform',
        start_url: '/?source=pwa',
        scope: '/',
        display: 'standalone',
        display_override: ['window-controls-overlay', 'standalone', 'minimal-ui'],
        background_color: '#161616',
        theme_color: '#161616',
        orientation: 'any',
        categories: ['business', 'fleet', 'management'],
        lang: 'en',
        dir: 'ltr',
        icons: [
          { src: '/icons/icon-72x72.png',            sizes: '72x72',   type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-96x96.png',            sizes: '96x96',   type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-128x128.png',          sizes: '128x128', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-144x144.png',          sizes: '144x144', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-152x152.png',          sizes: '152x152', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-192x192.png',          sizes: '192x192', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-384x384.png',          sizes: '384x384', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-512x512.png',          sizes: '512x512', type: 'image/png', purpose: 'any' },
          { src: '/icons/icon-192x192-maskable.png', sizes: '192x192', type: 'image/png', purpose: 'maskable' },
          { src: '/icons/icon-512x512-maskable.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' },
          { src: '/favicon.svg',                     sizes: 'any',     type: 'image/svg+xml', purpose: 'any' },
        ],
        shortcuts: [
          {
            name: 'Dashboard', short_name: 'Home',
            description: 'Fleet overview and KPI dashboard',
            url: '/?source=pwa-shortcut',
            icons: [{ src: '/icons/icon-96x96.png', sizes: '96x96' }],
          },
          {
            name: 'Tyre Records', short_name: 'Tyres',
            description: 'View and manage tyre records',
            url: '/tyres?source=pwa-shortcut',
            icons: [{ src: '/icons/icon-96x96.png', sizes: '96x96' }],
          },
          {
            name: 'Inspections', short_name: 'Inspect',
            description: 'Run and review tyre inspections',
            url: '/inspections?source=pwa-shortcut',
            icons: [{ src: '/icons/icon-96x96.png', sizes: '96x96' }],
          },
          {
            name: 'Alerts', short_name: 'Alerts',
            description: 'Active fleet alerts',
            url: '/alerts?source=pwa-shortcut',
            icons: [{ src: '/icons/icon-96x96.png', sizes: '96x96' }],
          },
        ],
        prefer_related_applications: false,
      },
      workbox: {
        importScripts: [release.filename],
        // Allow large bundles — our app code exceeds the 2MB default
        maximumFileSizeToCacheInBytes: 5 * 1024 * 1024,
        globPatterns: ['**/*.{js,css,html,ico,png,svg,woff,woff2,ttf,eot,json,webmanifest}'],
        navigateFallback: 'index.html',
        // Deny API paths and non-HTML requests from navigate fallback
        navigateFallbackDenylist: [/^\/api\//, /^\/supabase\//],
        offlineGoogleAnalytics: false,
        cleanupOutdatedCaches: true,
        // prompt mode: the new SW must WAIT (do NOT skipWaiting) so the running
        // tab keeps its current build - and its already-loaded lazy chunks stay
        // served from the old precache - until the USER chooses to activate it.
        // This is what stops the abrupt mid-work reload.
        skipWaiting: false,
        // clientsClaim MUST stay false in prompt mode. When it was true, an
        // activating worker seized control of a page that was still running the
        // PREVIOUS build, immediately after cleanupOutdatedCaches had deleted
        // that build's chunks - so the page's next lazy import resolved to
        // nothing and rendered blank. In prompt mode the update path already
        // reloads explicitly, so claiming a live page buys nothing and only
        // creates that window.
        clientsClaim: false,
        runtimeCaching: [
          // SECURITY: authenticated Supabase traffic is NEVER cached in the
          // generic browser/SW cache. Previously /rest/ (data), /auth/, and
          // /storage/ (private signed-URL files) were cached here — that risks
          // one account seeing another's data after a device/account switch.
          // These now go straight to the network (no runtimeCaching entry), and
          // user-scoped app caches are cleared on logout (see AuthContext).
          // Only the app shell (precache), local icons, fonts, and the offline
          // write-queue below are cached.

          // Local icons / images — CacheFirst, 30 days
          {
            urlPattern: /\/icons\/.*\.png$/,
            handler: 'CacheFirst',
            options: {
              cacheName: 'app-icons-v1',
              expiration: { maxEntries: 30, maxAgeSeconds: 30 * 24 * 60 * 60 },
              cacheableResponse: { statuses: [0, 200] },
            },
          },
          // Google Fonts — CacheFirst, 1 year
          {
            urlPattern: /^https:\/\/fonts\.(googleapis|gstatic)\.com\//,
            handler: 'CacheFirst',
            options: {
              cacheName: 'google-fonts-v1',
              expiration: { maxEntries: 20, maxAgeSeconds: 365 * 24 * 60 * 60 },
              cacheableResponse: { statuses: [0, 200] },
            },
          },
          // Supabase REST POST (inspection saves) — Background Sync offline
          // QUEUE. This is a write queue (NetworkOnly), not a response cache: no
          // authenticated data is stored, only pending writes for replay.
          {
            urlPattern: ({ url, request }) =>
              url.hostname.includes('supabase.co') &&
              url.pathname.startsWith('/rest/') &&
              request.method === 'POST',
            handler: 'NetworkOnly',
            options: {
              backgroundSync: {
                name: 'inspection-sync',
                options: {
                  maxRetentionTime: 24 * 60, // 24 hours in minutes
                },
              },
            },
          },
        ],
      },
      // Disable SW in development to avoid interference with hot reload
      devOptions: {
        enabled: false,
      },
    }),
  ],

  build: {
    outDir: 'dist',
    sourcemap: false,
    // Raised from the 500 kB default only AFTER splitting the heavy vendor
    // groups (react / echarts / chart.js / supabase / motion / table) into
    // their own cacheable chunks. This is not the primary fix — the splitting
    // is — it just silences the warning for the remaining app-shell chunk.
    chunkSizeWarningLimit: 900,
    rollupOptions: {
      output: {
        // Chunk vendor libs for better caching.
        // IMPORTANT: No vendor-misc fallback — avoids circular chunk deps that crash
        // iOS Safari (JavaScriptCore TDZ error). React internals like /scheduler/,
        // /use-sync-external-store/, /object-assign/ must be co-located in vendor-react
        // since react-dom imports them; splitting them out creates vendor-misc →
        // vendor-react → vendor-misc cycles that V8 tolerates but JSC does not.
        manualChunks(id) {
          if (!id.includes('node_modules')) return
          // The JSX runtime is pinned FIRST and by exact name, because it is the
          // one module every component in the app imports. Whichever chunk it
          // lands in becomes a static dependency of the entire app.
          //
          // It used to land in vendor-chartjs - measured: that chunk contained
          // getDatasetMeta AND jsxs - so every page statically imported it and
          // 213 kB of chart.js was preloaded before first paint, on the login
          // screen included. The `/react/` test below looks like it should have
          // caught it and does not reliably, so this does not depend on it.
          //
          // If a future change moves it again, the symptom is the same: check
          // that dist/index.html does not modulepreload a vendor-* chunk for a
          // library the first screen never uses.
          if (
            id.includes('/react/jsx-runtime') ||
            id.includes('/react/jsx-dev-runtime') ||
            id.includes('react-jsx-runtime') ||
            id.includes('react-jsx-dev-runtime')
          ) return 'vendor-react'
          if (
            id.includes('/react/') ||
            id.includes('/react-dom/') ||
            id.includes('/react-router') ||
            id.includes('/scheduler/') ||
            id.includes('/object-assign/') ||
            id.includes('/use-sync-external-store/')
          ) return 'vendor-react'
          // chart.js is deliberately NOT pinned, for exactly the reason recorded
          // below for xlsx / jspdf / pptxgenjs - and this one had already bitten.
          //
          // MEASURED before removing the pin: the `vendor-chartjs` chunk exported
          // `C` and `S`, which are jsx and jsxs. React's JSX runtime had been
          // co-located into it, so all 371 emitted chunks statically imported
          // vendor-chartjs, index.html modulepreloaded it, and 213 kB of chart.js
          // was downloaded and parsed before first paint - on the login screen
          // too, which draws no charts at all.
          //
          // Pinning the runtime to vendor-react explicitly did NOT dislodge it;
          // the chunker keeps co-locating the shared dependency with whatever it
          // is grouped beside. Not forcing the group is what fixes it: chart.js
          // is reached by a dynamic import in main.jsx, so Rollup gives it its
          // own async chunk that loads when a chart is first drawn.
          //
          // If a vendor-* chunk ever reappears in index.html's modulepreload list
          // for a library the login screen never uses, this is the shape to look
          // for: check what that chunk EXPORTS, not just what it contains.
          // echarts is the heaviest single vendor (~1 MB) and was previously
          // buried inside the main index chunk. Split it out so it is cached
          // independently and only re-downloaded when echarts itself changes.
          if (id.includes('/echarts/') || id.includes('/echarts-for-react/') || id.includes('/zrender/')) return 'vendor-echarts'
          if (id.includes('/framer-motion/')) return 'vendor-motion'
          // NOTE: xlsx / jspdf / pptxgenjs are intentionally NOT pinned here.
          // They are only ever loaded via dynamic import(), so Rollup gives each
          // its own async chunk that downloads on the first export/parse click.
          // Pinning them into a manual chunk made Rollup co-locate shared interop
          // helpers there, dragging the whole ~400 KB chunk back into every
          // page's initial load.
          if (id.includes('/@supabase/')) return 'vendor-supabase'
          if (id.includes('/@anthropic-ai/')) return 'vendor-ai'
          if (id.includes('/lucide-react/')) return 'vendor-icons'
          // TanStack, split by role rather than by scope. react-query is
          // imported by the app shell (QueryClientProvider), so grouping ALL of
          // @tanstack together dragged react-table and react-virtual into the
          // eager first paint even though only three data-grid pages - all of
          // them lazy - ever use them.
          if (id.includes('/@tanstack/react-query') || id.includes('/@tanstack/query-core')) return 'vendor-query'
          if (id.includes('/@tanstack/')) return 'vendor-table'
          // Remaining packages: Rollup assigns them automatically, no forced grouping
        },
      },
    },
  },

  test: {
    environment: 'jsdom',
    globals: true,
    setupFiles: ['./src/test/setup.js'],
    // Heavy jsdom render tests (e.g. the workflow panels) can exceed the 5s
    // default under parallel CPU load — give them headroom to avoid flakiness.
    //
    // Raised 20s -> 45s on 2026-09-21. The suite is now 693 files, and a full
    // run reported 9 failures of which every one passed in isolation: 5 were
    // "Test timed out in 20000ms", 2 were waitFor render tests failing to find
    // an element they do find when run alone, and 1 was a worker that could not
    // start at all under the load. Measured on that run, jsdom environment
    // setup alone cost 4,389s across the suite, so a render test can genuinely
    // wait tens of seconds for CPU before its own work begins.
    //
    // This is headroom for contention, NOT permission to write slow tests. A
    // real hang still fails, just 25s later. If a single test needs more, pass
    // a per-test timeout rather than raising this again.
    testTimeout: 45000,
    // services/** has its own Node (node:test) suite, and mobile/** has its own
    // jest project (both run as separate CI jobs) — keep them out of vitest.
    // mobile tests use jest.mock to stub react-native at the module boundary,
    // which vitest does not honour, so collecting them here fails on parsing
    // react-native itself. They are NOT skipped: the mobile CI job runs them.
    exclude: ['**/.claude/**', '**/node_modules/**', '**/dist/**', '**/services/**', '**/mobile/**', '**/marketing/**', '**/supabase/tests/**'],
    // Hermetic test env: modules that construct the Supabase client at import
    // time (src/lib/supabase.js) need the two public vars present. These are
    // dummy placeholders — no real project is contacted in unit tests. Only
    // the public URL/anon key are set, so supabase.js's secret-exposure guard
    // (which trips on privileged VITE_* secrets) stays satisfied.
    env: {
      VITE_SUPABASE_URL: 'https://test.supabase.co',
      VITE_SUPABASE_ANON_KEY: 'test-anon-key',
    },
  },

  resolve: {
    alias: [
      { find: /.*\/agent-toolset\/fs-util\.mjs$/, replacement: path.resolve(__dirname, 'src/stubs/empty.js') },
      { find: /.*\/agent-toolset\/node\.mjs$/,    replacement: path.resolve(__dirname, 'src/stubs/empty.js') },
      { find: /.*\/agent-toolset\/skills\.mjs$/,  replacement: path.resolve(__dirname, 'src/stubs/empty.js') },
    ],
  },
  }
})
