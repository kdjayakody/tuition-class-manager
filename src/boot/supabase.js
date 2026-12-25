import { createClient } from '@supabase/supabase-js'

const PLACEHOLDER_URL = 'https://your-project-ref.supabase.co'
const PLACEHOLDER_KEY = 'your-anon-key-here'

function readEnv(name) {
  const fromImportMeta = import.meta.env?.[name]
  const fromProcess = typeof process !== 'undefined' ? process.env?.[name] : undefined
  return String(fromImportMeta || fromProcess || '').trim()
}

const supabaseUrl = readEnv('VITE_SUPABASE_URL')
const supabaseKey = readEnv('VITE_SUPABASE_ANON_KEY')

export const isSupabaseConfigured = Boolean(
  supabaseUrl &&
    supabaseKey &&
    supabaseUrl !== PLACEHOLDER_URL &&
    supabaseKey !== PLACEHOLDER_KEY &&
    /^https?:\/\//i.test(supabaseUrl),
)

export const supabaseConfigMessage =
  'Supabase is not configured. Copy .env.example to .env, add your project URL and anon key, then restart the app.'

function notConfiguredResult() {
  return {
    data: { session: null, user: null },
    error: { message: supabaseConfigMessage },
  }
}

function createQueryStub() {
  const result = Promise.resolve({
    data: null,
    error: { message: supabaseConfigMessage },
  })

  const chain = {
    select: () => chain,
    insert: () => chain,
    update: () => chain,
    upsert: () => chain,
    delete: () => chain,
    eq: () => chain,
    neq: () => chain,
    in: () => chain,
    order: () => chain,
    limit: () => chain,
    single: () => result,
    maybeSingle: () => result,
    then: (...args) => result.then(...args),
    catch: (...args) => result.catch(...args),
    finally: (...args) => result.finally(...args),
  }

  return chain
}

function createUnconfiguredClient() {
  return {
    auth: {
      getSession: async () => notConfiguredResult(),
      getUser: async () => notConfiguredResult(),
      signInWithPassword: async () => notConfiguredResult(),
      signUp: async () => notConfiguredResult(),
      signOut: async () => ({ error: null }),
      onAuthStateChange: () => ({
        data: { subscription: { unsubscribe() {} } },
      }),
    },
    from: () => createQueryStub(),
    rpc: async () => ({
      data: null,
      error: { message: supabaseConfigMessage },
    }),
  }
}

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseKey)
  : createUnconfiguredClient()

export function createTempAuthClient() {
  if (!isSupabaseConfigured) {
    throw new Error(supabaseConfigMessage)
  }

  return createClient(supabaseUrl, supabaseKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
      detectSessionInUrl: false,
    },
  })
}

export default ({ app }) => {
  app.config.globalProperties.$supabase = supabase
  app.config.globalProperties.$isSupabaseConfigured = isSupabaseConfigured
}
