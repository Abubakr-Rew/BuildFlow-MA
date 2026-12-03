// End-to-end check of the Edge Functions, Storage and Realtime over HTTP.
// Against the local stack:
//   npx supabase@2.122.0 start
//   node supabase/tests/edge/smoke.mjs
// Against the hosted project (URL and publishable key from env/cloud.env,
// the secret key for creating owners from env/admin.env, both not in git):
//   node --env-file=env/cloud.env --env-file=env/admin.env supabase/tests/edge/smoke.mjs
// Creates its own users with unique emails, so it can run any number of
// times; on the hosted project they stay (companies «Смоук …», *@smoke.kg).
// Exits with 1 if a check fails.
import { execSync } from 'node:child_process';

// The local stack's well-known publishable key (the same for every
// `supabase start`). Everything the app does goes with the publishable key.
const url = process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321';
const publishableKey = process.env.SUPABASE_PUBLISHABLE_KEY ?? 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH';
if (!publishableKey.startsWith('sb_publishable_')) {
  console.error('SUPABASE_PUBLISHABLE_KEY must be the publishable key (sb_publishable_…).');
  process.exit(1);
}
// The seed (supabase/seed.sql) is only in the local stack.
const local = ['127.0.0.1', 'localhost', '10.0.2.2'].includes(new URL(url).hostname);
console.log(`${url}${local ? '' : ' (hosted: no demo data)'}\n`);

// Sign-up is closed: owners are created by the admin (tool/create_owner.mjs),
// which needs the secret key. Locally it comes from the CLI; it is never
// printed and never stored in the repository.
function secretKey() {
  if (process.env.SUPABASE_SECRET_KEY) return process.env.SUPABASE_SECRET_KEY;
  if (!local) {
    console.error('Creating owners needs SUPABASE_SECRET_KEY: pass --env-file=env/admin.env (see the header).');
    process.exit(1);
  }
  const status = JSON.parse(
    execSync('npx supabase@2.122.0 status -o json', { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }),
  );
  return status.SECRET_KEY;
}
const adminKey = secretKey();
if (!adminKey?.startsWith('sb_secret_')) {
  console.error('SUPABASE_SECRET_KEY must be the secret key (sb_secret_…).');
  process.exit(1);
}

const run = Date.now().toString(36);
let failed = 0;
let passed = 0;

function check(name, condition, details) {
  if (condition) {
    passed++;
    console.log(`ok   ${name}`);
  } else {
    failed++;
    console.log(`FAIL ${name}${details === undefined ? '' : `\n     ${JSON.stringify(details)}`}`);
  }
}

async function call(path, { method = 'POST', token, body, headers = {} } = {}) {
  const res = await fetch(`${url}${path}`, {
    method,
    headers: {
      apikey: publishableKey,
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...headers,
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  let data = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch {
    data = text;
  }
  return { status: res.status, data, headers: res.headers };
}

const rpc = (name, token, args = {}) => call(`/rest/v1/rpc/${name}`, { token, body: args });
const joinOnce = (body, headers) => call('/functions/v1/join', { body, headers });

// Locally every request comes from one IP, so a run right after another one
// can hit the limit of 10 joins a minute: wait it out once.
async function join(body, headers) {
  const res = await joinOnce(body, headers);
  if (res.status !== 429) return res;
  console.log('     (join limit reached by an earlier run, waiting a minute)');
  await new Promise((resolve) => setTimeout(resolve, 61_000));
  return joinOnce(body, headers);
}
const removeMember = (token, memberId) => call('/functions/v1/remove-member', { token, body: { memberId } });

// What tool/create_owner.mjs does: the admin API, the company name in the
// app metadata. Then the owner signs in like anyone else.
async function createOwner(email) {
  const res = await call('/auth/v1/admin/users', {
    headers: { apikey: adminKey, Authorization: `Bearer ${adminKey}` },
    body: {
      email,
      password: '123456',
      email_confirm: true,
      user_metadata: { name: 'Директор' },
      app_metadata: { company_name: `Смоук ${run}` },
    },
  });
  if (res.status !== 200) return { created: res };
  const signedIn = await call('/auth/v1/token?grant_type=password', { body: { email, password: '123456' } });
  return { created: res, token: signedIn.data?.access_token };
}

async function invite(ownerToken, role) {
  const res = await rpc('create_invite', ownerToken, { p_role: role });
  return res.data.code;
}

// ── Demo data (supabase/seed.sql) ────────────────────────────

async function signIn(email) {
  const res = await call('/auth/v1/token?grant_type=password', { body: { email, password: '123456' } });
  return res.data?.access_token;
}

if (local) {
  const demoOwner = await signIn('owner@buildflow.kg');
  check('the demo owner signs in with 123456', !!demoOwner);
  if (demoOwner) {
    const chats = (await rpc('get_chats', demoOwner)).data ?? [];
    check('the demo owner sees 4 projects, 5 reports and 3 unread messages in 5 chats',
      (await rpc('get_projects', demoOwner)).data?.length === 4 &&
        (await rpc('get_reports', demoOwner)).data?.length === 5 &&
        chats.length === 5 && chats.reduce((sum, c) => sum + c.unreadCount, 0) === 3,
      chats.map((c) => [c.title, c.unreadCount]));
  }
  const demoWorker = await signIn('worker3@buildflow.kg');
  check('a demo worker sees only the own project',
    (await rpc('get_projects', demoWorker)).data?.map((p) => p.name).join() === 'Офис «Байтик»');
} else {
  console.log('skip demo data: the seed is not pushed to the hosted project');
}

// ── Closed sign-up ───────────────────────────────────────────

const selfSignUp = await call('/auth/v1/signup', {
  body: { email: `self-${run}@smoke.kg`, password: '123456', data: { name: 'Сам', company_name: `Сам ${run}` } },
});
check('sign-up is closed: /auth/v1/signup is refused',
  selfSignUp.status >= 400 && !selfSignUp.data?.access_token, selfSignUp);

const noCompany = await call('/auth/v1/admin/users', {
  headers: { apikey: adminKey, Authorization: `Bearer ${adminKey}` },
  body: {
    email: `nocompany-${run}@smoke.kg`, password: '123456', email_confirm: true,
    // In the user metadata, as a self sign-up would put it: creates nothing.
    user_metadata: { name: 'Без компании', company_name: `Чужая ${run}` },
  },
});
check('even the admin API creates no owner without company_name in app metadata',
  noCompany.status >= 400, noCompany);

const owner = await createOwner(`owner-${run}@smoke.kg`);
const ownerToken = owner.token;
check('the admin creates an owner with the company; the owner signs in', !!ownerToken, owner.created);
const ownerMe = (await rpc('get_me', ownerToken)).data;
check('the owner has the new company',
  ownerMe?.user?.role === 'owner' && ownerMe?.company?.name === `Смоук ${run}`, ownerMe);

// ── Join ─────────────────────────────────────────────────────

const code = await invite(ownerToken, 'worker');
const joinBody = (email, inviteCode) => ({ email, password: '123456', name: 'Новый Строитель', inviteCode });

const joined = await join(joinBody(`worker-${run}@smoke.kg`, `${code.slice(0, 3).toLowerCase()}-${code.slice(3)}`));
check('join with a code typed in lower case with a dash: 201', joined.status === 201, joined);
check('join returns a session, the user as a worker and the company',
  !!joined.data?.session?.access_token && joined.data?.user?.role === 'worker' &&
    joined.data?.company?.name === `Смоук ${run}`, joined.data);

const reused = await join(joinBody(`worker2-${run}@smoke.kg`, code));
check('a used code: 404 invalid_invite_code', reused.status === 404 && reused.data?.hint === 'invalid_invite_code', reused);

const unknown = await join(joinBody(`worker3-${run}@smoke.kg`, 'ZZZZZZ'));
check('an unknown code: 404', unknown.status === 404 && unknown.data?.hint === 'invalid_invite_code', unknown);

const code2 = await invite(ownerToken, 'foreman');
const taken = await join(joinBody(`worker-${run}@smoke.kg`, code2));
check('a taken email: 409 email_taken', taken.status === 409 && taken.data?.hint === 'email_taken', taken);
const afterTaken = await join(joinBody(`foreman-${run}@smoke.kg`, code2));
check('the code survives a taken email and works with another one',
  afterTaken.status === 201 && afterTaken.data?.user?.role === 'foreman', afterTaken);

const incomplete = await join({ email: `x-${run}@smoke.kg`, inviteCode: code2 });
check('missing fields: 400', incomplete.status === 400, incomplete);

// Locally the IP and the device limits both allow 10 a minute; the joins
// above already count. Per-device and per-IP counting is covered by pgTAP.
const device = { 'X-Device-Id': `smoke-device-${run}` };
const statuses = [];
let limited;
for (let i = 0; i < 12; i++) {
  const res = await joinOnce(joinBody(`flood-${i}-${run}@smoke.kg`, 'ZZZZZZ'), device);
  statuses.push(res.status);
  if (res.status === 429) {
    limited = res;
    break;
  }
}
check('too many attempts: 429 with Retry-After: 60, the rest were 404',
  limited?.headers.get('retry-after') === '60' && statuses.slice(0, -1).every((s) => s === 404), statuses);

const spoofed = await joinOnce(joinBody(`spoof-${run}@smoke.kg`, 'ZZZZZZ'), {
  'X-Forwarded-For': `10.${Math.floor(Math.random() * 250)}.0.1`,
  'X-Device-Id': `another-device-${run}`,
});
check('a made-up X-Forwarded-For and device id do not reset the limit', spoofed.status === 429, spoofed);

// join trusts cf-connecting-ip. Locally Kong passes on whatever the client
// sends; on the hosted project Cloudflare must refuse it before join.
if (!local) {
  const cloudflare = await joinOnce(joinBody(`spoof-cf-${run}@smoke.kg`, 'ZZZZZZ'), {
    'CF-Connecting-IP': `10.${Math.floor(Math.random() * 250)}.0.2`,
    'X-Device-Id': `third-device-${run}`,
  });
  check('hosted: a made-up CF-Connecting-IP is refused before join (403 from Cloudflare)',
    cloudflare.status === 403 && /error code: 1000|errorCode: 1000/.test(String(cloudflare.data)),
    cloudflare.status);
}

// ── Storage and reports ──────────────────────────────────────

const worker = joined.data.user;
const workerSession = joined.data.session;
const foremanToken = afterTaken.data.session.access_token;
const foremanId = afterTaken.data.user.id;

async function storage(path, { method = 'POST', token, body, contentType } = {}) {
  const res = await fetch(`${url}/storage/v1/${path}`, {
    method,
    headers: {
      apikey: publishableKey,
      Authorization: `Bearer ${token}`,
      ...(contentType ? { 'Content-Type': contentType } : {}),
    },
    body,
  });
  const text = await res.text();
  let data = text;
  try {
    data = JSON.parse(text);
  } catch {
    // binary or empty
  }
  return { status: res.status, data, text };
}

const project = (await rpc('create_project', ownerToken, { p_name: `Объект ${run}` })).data;
await rpc('update_project', ownerToken, { p_id: project.id, p_foreman_ids: [foremanId] });

const jpeg = Buffer.from(`ffd8ffe000104a46494600010100000100010000ffd9${'00'.repeat(64)}`, 'hex');
const upload = (await rpc('create_upload', foremanToken, {
  p_content_type: 'image/jpeg', p_bytes: jpeg.length, p_width: 1600, p_height: 1200,
})).data;
check('create_upload returns where to upload', upload?.bucket === 'photos' && !!upload?.path, upload);

const objectPath = `${upload.bucket}/${upload.path}`;
const byOther = await storage(`object/${objectPath}`, { token: ownerToken, body: jpeg, contentType: 'image/jpeg' });
check('nobody else can upload to that path', byOther.status >= 400, byOther);

const uploaded = await storage(`object/${objectPath}`, { token: foremanToken, body: jpeg, contentType: 'image/jpeg' });
check('the foreman uploads the photo straight to Storage', uploaded.status === 200, uploaded);

const overwrite = await storage(`object/${objectPath}`, {
  method: 'PUT', token: foremanToken, body: jpeg, contentType: 'image/jpeg',
});
check('an uploaded file cannot be replaced', overwrite.status >= 400, overwrite);

const gif = (await rpc('create_upload', foremanToken, {
  p_content_type: 'image/jpeg', p_bytes: 10, p_width: 1, p_height: 1,
})).data;
const wrongType = await storage(`object/${gif.bucket}/${gif.path}`, {
  token: foremanToken, body: Buffer.from('GIF89a'), contentType: 'image/gif',
});
check('the bucket refuses a type it does not allow', wrongType.status >= 400, wrongType);

const report = await rpc('submit_report', foremanToken, {
  p_project_id: project.id,
  p_text: 'Смоук',
  p_photos: [{ attachmentId: upload.attachmentId, takenAt: '2026-11-02T08:12:40Z' }],
});
check('the foreman submits a report with the uploaded photo',
  report.status === 200 && report.data?.photos?.[0]?.path === upload.path, report);

const signed = await storage(`object/sign/${objectPath}`, {
  token: ownerToken, body: JSON.stringify({ expiresIn: 3600 }), contentType: 'application/json',
});
const download = signed.data?.signedURL ? await fetch(`${url}/storage/v1${signed.data.signedURL}`) : null;
const downloaded = download ? Buffer.from(await download.arrayBuffer()) : null;
check('the owner gets a signed link to the photo and downloads it',
  download?.status === 200 && downloaded?.equals(jpeg), signed);

const notVisible = await storage(`object/sign/${objectPath}`, {
  token: workerSession.access_token, body: JSON.stringify({ expiresIn: 3600 }), contentType: 'application/json',
});
check('a worker not on the project gets no link', notVisible.status >= 400, notVisible);

// ── Realtime ─────────────────────────────────────────────────

// Joins the private channel `user:<userId>` over the Realtime websocket
// (Phoenix protocol). Resolves with the join status and collects broadcasts.
function listen(token, userId) {
  const ws = new WebSocket(`${url.replace(/^http/, 'ws')}/realtime/v1/websocket?apikey=${publishableKey}&vsn=1.0.0`);
  const events = [];
  const joined = new Promise((resolve) => {
    ws.addEventListener('open', () => {
      ws.send(JSON.stringify({
        topic: `realtime:user:${userId}`,
        event: 'phx_join',
        payload: { config: { broadcast: { self: false }, presence: { key: '' }, private: true }, access_token: token },
        ref: '1',
        join_ref: '1',
      }));
    });
    ws.addEventListener('message', (e) => {
      const frame = JSON.parse(e.data);
      if (frame.event === 'phx_reply' && frame.ref === '1') resolve(frame.payload.status);
      if (frame.event === 'system' && frame.payload?.status === 'error') resolve('error');
      if (frame.event === 'broadcast') events.push(frame.payload);
    });
    ws.addEventListener('error', () => resolve('error'));
    // The hosted Realtime can take a while to wake up on the first connection.
    setTimeout(() => resolve('timeout'), local ? 5000 : 15000);
  });
  return { joined, events, close: () => ws.close() };
}

async function waitFor(predicate, ms = 5000) {
  for (let waited = 0; waited < ms; waited += 100) {
    if (predicate()) return true;
    await new Promise((resolve) => setTimeout(resolve, 100));
  }
  return predicate();
}

const ownerId = (await rpc('get_me', ownerToken)).data.user.id;
const ownerListener = listen(ownerToken, ownerId);
const ownerJoined = await ownerListener.joined;
check('the owner joins the own private channel', ownerJoined === 'ok', ownerJoined);

const spy = listen(workerSession.access_token, ownerId);
check('a worker cannot join the owner\'s channel', (await spy.joined) !== 'ok');
spy.close();

const projectChat = (await rpc('get_chats', foremanToken)).data.find((c) => c.projectId === project.id);
const sent = await rpc('send_message', foremanToken, {
  p_chat_id: projectChat.id, p_client_id: crypto.randomUUID(), p_kind: 'text', p_text: 'Бетон привезли',
});
const delivered = await waitFor(() => ownerListener.events.some(
  (e) => e.event === 'message.created' && e.payload?.message?.id === sent.data?.id,
));
check('a message reaches the owner over Realtime as message.created', delivered, ownerListener.events.map((e) => e.event));
ownerListener.close();

// ── Remove member ────────────────────────────────────────────

const byForeman = await removeMember(foremanToken, worker.id);
check('a foreman cannot remove members: 403', byForeman.status === 403, byForeman);

const removed = await removeMember(ownerToken, worker.id);
check('the owner removes the worker: 204', removed.status === 204, removed);

const again = await removeMember(ownerToken, worker.id);
check('removing again: 404', again.status === 404, again);

const self = await removeMember(ownerToken, ownerId);
check('removing yourself: 400', self.status === 400, self);

const oldToken = await rpc('get_me', workerSession.access_token);
check('the still valid access token gets 403 account_removed',
  oldToken.status === 403 && oldToken.data?.hint === 'account_removed', oldToken);

const refresh = await call('/auth/v1/token?grant_type=refresh_token', {
  body: { refresh_token: workerSession.refresh_token },
});
check('the session cannot be refreshed: signed out on every device', refresh.status >= 400, refresh);

const login = await call('/auth/v1/token?grant_type=password', {
  body: { email: `worker-${run}@smoke.kg`, password: '123456' },
});
check('the removed member cannot sign in', login.status >= 400 && !login.data?.access_token, login);

// verify_jwt = true lets an API key through (supabase.com/docs/guides/functions/auth-headers):
// the function itself must turn away a caller without a user's token.
const noToken = await call('/functions/v1/remove-member', { body: { memberId: worker.id } });
check('remove-member without a token: 401', noToken.status === 401, noToken);

const keyAsToken = await removeMember(publishableKey, worker.id);
check('remove-member with the publishable key as the bearer (a client before sign-in): 401',
  keyAsToken.status === 401, keyAsToken);

const forged = await removeMember(`${ownerToken.slice(0, -4)}AAAA`, worker.id);
check('remove-member with a forged token: 401', forged.status === 401, forged);

console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
