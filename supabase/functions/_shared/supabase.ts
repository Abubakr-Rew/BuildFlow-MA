// Clients and responses shared by the Edge Functions.
import { createClient, SupabaseClient } from 'npm:@supabase/supabase-js@2.118.0';

const url = Deno.env.get('SUPABASE_URL')!;

/**
 * The project's `default` publishable or secret key. The platform passes
 * every key as JSON by name, `SUPABASE_SECRET_KEYS={"default":"sb_secret_…"}`;
 * the local stack (CLI 2.122) does the same with its own keys. The legacy
 * SUPABASE_ANON_KEY / SUPABASE_SERVICE_ROLE_KEY are not used: Supabase is
 * retiring them, and a missing key must fail here, not fall back to them.
 */
function apiKey(kind: 'PUBLISHABLE' | 'SECRET'): string {
  const name = `SUPABASE_${kind}_KEYS`;
  let key: unknown;
  try {
    key = JSON.parse(Deno.env.get(name) ?? '{}')?.default;
  } catch {
    // reported below
  }
  if (typeof key !== 'string' || !key) throw new Error(`${name} has no "default" key`);
  return key;
}

const noSession = { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false };

/** Secret key (service_role): bypasses RLS, calls the service-only RPCs and the Auth admin API. */
export function adminClient(): SupabaseClient {
  return createClient(url, apiKey('SECRET'), { auth: noSession });
}

/** Publishable key, as the app: anonymous until it signs in. */
export function appClient(): SupabaseClient {
  return createClient(url, apiKey('PUBLISHABLE'), { auth: noSession });
}

/**
 * Error bodies follow docs/api-contract.md: `error` is for logs, the client
 * decides by the status and `hint`.
 */
export function json(status: number, body: unknown, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', ...headers },
  });
}

export function error(status: number, message: string, hint?: string): Response {
  return json(status, hint ? { error: message, hint } : { error: message });
}

export async function readJson(req: Request): Promise<Record<string, unknown> | null> {
  try {
    const body = await req.json();
    return body && typeof body === 'object' && !Array.isArray(body) ? body : null;
  } catch {
    return null;
  }
}
