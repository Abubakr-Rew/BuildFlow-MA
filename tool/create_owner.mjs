// Creates a company and its owner (director). Sign-up in the app is closed:
// owners come only from here, the rest of the team joins with invite codes.
//
//   Local stack (key from `supabase status`):
//     node tool/create_owner.mjs --email owner@firma.kg --name "Асан Бекович" --company "СтройБишкек"
//   Hosted project (URL from env/cloud.env, secret key from env/admin.env, both not in git):
//     node --env-file=env/cloud.env --env-file=env/admin.env tool/create_owner.mjs --email … --name … --company …
//
// env/admin.env holds one line, SUPABASE_SECRET_KEY=sb_secret_… (dashboard → Project Settings → API Keys).
// The key bypasses every access rule: keep it on this computer, never in the app or in git.
//
// Prints a temporary password once (or takes --password). The owner signs in
// with it and can set their own with «Забыли пароль?» on the login screen.
import { execSync } from 'node:child_process';
import { randomBytes } from 'node:crypto';

function arg(name) {
  const i = process.argv.indexOf(`--${name}`);
  return i > 0 ? process.argv[i + 1]?.trim() : undefined;
}

function fail(message) {
  console.error(message);
  process.exit(1);
}

const email = arg('email')?.toLowerCase();
const name = arg('name');
const company = arg('company');
const password = arg('password') ?? randomBytes(9).toString('base64url');
if (!email || !name || !company) {
  fail('Usage: node tool/create_owner.mjs --email <email> --name "<Имя Фамилия>" --company "<Компания>" [--password <пароль>]');
}
if (password.length < 6) fail('The password must have at least 6 characters.');

let url = process.env.SUPABASE_URL;
let key = process.env.SUPABASE_SECRET_KEY;
if (!url && !key) {
  // The local stack: its own well-known keys, read from the CLI, never stored here.
  try {
    const status = JSON.parse(
      execSync('npx supabase@2.122.0 status -o json', { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }),
    );
    url = status.API_URL;
    key = status.SECRET_KEY;
  } catch {
    fail('Supabase is not running: start it with `npx supabase@2.122.0 start`, or pass the hosted project (see the header).');
  }
}
if (!url) fail('SUPABASE_URL is not set.');
if (!key) fail('SUPABASE_SECRET_KEY is not set: put it into env/admin.env (see the header).');
if (!key.startsWith('sb_secret_')) fail('SUPABASE_SECRET_KEY must be the secret key (sb_secret_…).');

const res = await fetch(`${url}/auth/v1/admin/users`, {
  method: 'POST',
  headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
  body: JSON.stringify({
    email,
    password,
    email_confirm: true,
    user_metadata: { name },
    // App metadata: only the server can set it, and only it creates a company
    // (migration 20261203120000_closed_signup).
    app_metadata: { company_name: company },
  }),
});
const body = await res.json().catch(() => null);
if (!res.ok) {
  const code = body?.error_code ?? body?.code;
  if (code === 'email_exists' || code === 'user_already_exists') fail(`${email} is already registered.`);
  fail(`Auth refused (${res.status}): ${body?.msg ?? body?.message ?? JSON.stringify(body)}`);
}

console.log(`Owner created: ${name} <${email}>, company «${company}», user id ${body.id}`);
if (!arg('password')) console.log(`Temporary password (shown once, hand it over in person): ${password}`);
