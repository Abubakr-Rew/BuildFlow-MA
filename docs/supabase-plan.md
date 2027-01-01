# Бэкенд на Supabase

План принят 2026-11-02, этапы 1–8 сделаны в тот же день, клиент подключён тогда же (этап 9). Локально приложение со
сборкой `BACKEND=supabase` ходит в стек на компьютере (README, «Запуск с сервером на компьютере»). С 2026-12-02 есть
облачный проект (Frankfurt, Free), см. «Облачный проект».
Контракт, который бэкенд воспроизводит, — [api-contract.md](api-contract.md). Код — в [supabase/](../supabase/).
Как запустить и прогнать тесты — в разделе «Локальный запуск» в конце.

## Решения
- Клиент ходит в Supabase через `supabase_flutter` 2.18 (см. «Клиент»).
- Supabase CLI запускается через `npx supabase@2.122.0`, глобально не ставится.
- Подтверждение email выключено (`[auth.email] enable_confirmations = false`). **Пересмотреть перед пилотом.**
- Срок access-токена — 15 минут (`[auth] jwt_expiry = 900`).
- **Ключи API — только новые** (2026-12-02): в приложении publishable (`sb_publishable_…`, роль `anon` /
  `authenticated`), в Edge Functions secret (`sb_secret_…`, `service_role`) из `SUPABASE_SECRET_KEYS` — JSON по имени
  ключа, берётся `default`. Так передаёт и облако, и локальный стек (CLI 2.122 кладёт свои постоянные ключи в те же
  переменные). Legacy `anon` / `service_role` Supabase выключает (срок не назван: «late 2026» / «early 2027»), код на
  них не опирается и без нового ключа падает с понятной ошибкой, а не берёт старый.
- `verify_jwt` у `remove-member` остаётся `true`: так советует документация для функций, которые зовут с JWT
  пользователя, и проверка принимает токены на асимметричных ключах. Но она пропускает и голый API-ключ, поэтому
  вызывающего проверяет сама функция (`auth.getUser`); смоук шлёт ей запрос без токена, с publishable-ключом
  вместо токена и с поддельным токеном — всё 401.
- **Регистрация закрыта** (2026-12-03): `[auth] enable_signup = false`. Компанию и директора заводит админ скриптом
  `tool/create_owner.mjs` (admin API Auth с secret-ключом, `company_name` — в `app_metadata`), остальные входят по коду
  приглашения. Миграция `closed_signup` повторяет это в базе: компанию создаёт только `company_name` из
  `app_metadata`, поэтому самостоятельная регистрация, включённая по ошибке, профиля не получит и отклоняется.
  `[auth.email] enable_signup` при этом остаётся `true`: CLI превращает его в «вход по email включён», и `false`
  выключил бы вход по паролю.
- **Сброс пароля — код из письма** (2026-12-04), а не ссылка: в приложении нет deep link, `detectSessionInUri: false`.
  `/recover` → письмо по шаблону `supabase/templates/recovery.html` с `{{ .Token }}` → `verify` (`type: recovery`) →
  сессия → `updateUser(password)` → `get_me`. Неверный, использованный или истёкший код — `otp_expired` (403) →
  `invalidResetCode`. Локально письма ловит Mailpit (порт 54324).
- В `auth.users` и `auth.sessions` SQL не пишет. Блокировку входа и выход со всех устройств делает Edge Function
  `remove-member` через admin API.

**Перед пилотом:**
- подтверждение email.

## Облачный проект
Привязан 2026-12-02: `npx supabase@2.122.0 link --project-ref <ref>` (вход и пароль базы вводит владелец, привязка
лежит в `supabase/.temp`, не в git). URL и publishable-ключ для сборки и смоука — в `env/cloud.env` (не в git,
образец `env/cloud.env.example`).
- **Схема:** `npx supabase@2.122.0 db push --linked` (сначала `--dry-run`). Seed не идёт: без `--include-seed` CLI его
  не берёт. Пароль базы не нужен, CLI заходит временной ролью через Management API.
- **Функции:** `npx supabase@2.122.0 functions deploy join remove-member --use-api` (без Docker). `verify_jwt`
  берётся из `config.toml`.
- **Настройки Auth — вручную в дашборде, не `config push`.** `config push` подтверждается на весь раздел `auth`
  сразу и унёс бы в облако локальные значения шаблона: `max_frequency = "1s"`, `otp_length = 6`, `127.0.0.1` в
  `site_url` и разрешённых редиректах, выключенный TOTP, размеры пула. Поэтому в дашборде выставлены только
  «Confirm email» выкл. и срок access-токена 900 с; регистрация открыта и лимиты Auth совпадали и так.
  `npx supabase@2.122.0 config diff` (только чтение) после этого показывает 12 намеренных отличий: перечисленные
  выше и `storage.vector`.
- **IP клиента в Edge Functions** (проверено 2026-12-02 временной функцией с компьютера и с телефона по мобильному
  интернету): настоящий адрес — `cf-connecting-ip`. Запрос со своим `CF-Connecting-IP` Cloudflare отклоняет (403,
  «error code: 1000») до функции, смоук это проверяет. `X-Forwarded-For` там кончается адресом внутреннего прокси
  из пула (`99.82.…`), поэтому он только запасной вариант для локального стека. `True-Client-IP`, `X-Client-IP` и
  `Forwarded` доходят такими, какими их прислал клиент. Мобильные операторы часто выпускают многих абонентов с одного
  адреса: лимит 10 в минуту на IP для пилота хватает, но помнить об этом.
- **Смоук:** `node --env-file=env/cloud.env --env-file=env/admin.env supabase/tests/edge/smoke.mjs` (с закрытой
  регистрацией директоров он заводит secret-ключом из `env/admin.env`) — было 32 проверки, после этапа A — 35 (без демо-данных, с
  `remove-member` и проверкой Cloudflare). Оставляет в облаке компании «Смоук …» и пользователей `*@smoke.kg`.
  Интеграционный тест на облаке не идёт: он входит демо-аккаунтами из seed.

### Ждёт в облаке: закрытая регистрация (этап A)
Делает владелец проекта, в этом порядке. Edge Functions не менялись, деплой не нужен.
1. **Миграция.** `npx supabase@2.122.0 db push --linked --dry-run` должен показать одну миграцию,
   `20261203120000_closed_signup.sql` (проверено 2026-12-04), затем `npx supabase@2.122.0 db push --linked`. Данные
   она не меняет. После неё самостоятельная регистрация в облаке уже не создаёт профиль, даже пока в дашборде она
   открыта.
2. **Дашборд:** Authentication → Sign In / Providers → выключить «Allow new users to sign up». Провайдер Email
   не выключать: без него не войти и по паролю.
3. **Secret-ключ для админа:** скопировать `env/admin.env.example` в `env/admin.env` и вписать ключ из
   Project Settings → API Keys → Secret keys (`sb_secret_…`). Файл не в git, ключ в чат не присылать.
4. **Смоук:** `node --env-file=env/cloud.env --env-file=env/admin.env supabase/tests/edge/smoke.mjs` — 35 проверок,
   среди них «sign-up is closed» (до шага 2 она упадёт: регистрация ещё открыта).
5. **Первый директор:** `node --env-file=env/cloud.env --env-file=env/admin.env tool/create_owner.mjs --email …
   --name … --company …`, временный пароль — лично директору.

### Ждёт в облаке: снабжение
Две миграции: `20270102120000_supply_roles.sql` (роли) и `20270102120100_supply.sql`. Данные не меняют, только
добавляют. Порядок важен:
1. `npx supabase@2.122.0 db push --linked --dry-run` — должны быть ровно эти две, затем `db push --linked`.
2. Новый APK (0.1.0+7) поставить **всем**. Старая версия не знает новых ролей: как только в компании появится
   снабженец или бухгалтер, список команды и имена в чатах в ней перестанут загружаться.
3. Только потом директор приглашает снабженца и бухгалтера (профиль → «Команда»).

Новый APK без миграций покажет ошибку на вкладке «Снабжение», остальное работает.

### Ждёт в облаке: сброс пароля (этап B)
Делает владелец проекта. Без шагов 1–2 письма в облаке либо не уходят (встроенная почта Supabase шлёт только членам
команды проекта и не больше пары писем в час), либо приходят со ссылкой без кода.
1. **Gmail SMTP.**
   - В аккаунте Google, с которого пойдут письма, включить двухэтапную проверку и создать пароль приложения:
     https://myaccount.google.com/apppasswords. 16 символов, без пробелов.
   - Дашборд → Authentication → Emails → SMTP Settings → «Enable custom SMTP»:
     - Sender email — этот адрес Gmail, Sender name — `BuildFlow`;
     - Host `smtp.gmail.com`, Port `587`;
     - Username — тот же адрес Gmail, Password — пароль приложения.
   - Пароль приложения вводится только в дашборде: ни в репозиторий, ни в чат. Gmail разрешает около 500 писем в
     сутки — для пилота хватит, потом лучше сервис транзакционной почты.
2. **Шаблон:** Authentication → Emails → Templates → «Reset password»: тема `BuildFlow: код для нового пароля`, текст —
   содержимое `supabase/templates/recovery.html` (в нём `{{ .Token }}` — код, `{{ .Email }}` — адрес).
3. **Длина кода:** Authentication → Sign In / Providers → Email → «Email OTP Length» = 6, «Email OTP Expiration» = 3600.
   Приложение примет и 8, но в письме и на экране удобнее 6.
4. **Лимиты:** Authentication → Rate Limits → «Rate limit for sending emails» — после включения SMTP его можно поднять
   (например, 30 в час). Повторное письмо одному адресу — не чаще раза в минуту, приложение ждёт столько же.
5. **Проверка:** новая сборка приложения (в облачной сборке пока нет экрана сброса), «Забыли пароль?» с настоящим
   адресом: письмо на русском с кодом, новый пароль, вход. Если письма нет — папка «Спам».

## Структура
```
supabase/
  config.toml                 jwt_expiry 900, без подтверждения email, настройки Edge Functions
  migrations/                 по файлу на этап: foundation, projects, team, reports, chats, realtime
  functions/join/             POST /auth/join
  functions/remove-member/    DELETE /team/members/:id
  functions/_shared/          клиенты supabase-js 2.118.0 и JSON-ответы
  seed.sql                    демо-данные как в Fake
  tests/database/*.sql        pgTAP: 000_setup ставит хелперы в схему tests (только в локальной базе)
  tests/edge/smoke.mjs        сквозная проверка по HTTP и WebSocket на запущенном стеке (Node, без пакетов)
```

## Принципы
- **Источник правды — Postgres.** RLS включён на каждой таблице `public`. У `anon` нет прав ни на одну таблицу,
  у `authenticated` есть только `SELECT`. Всё, что меняет данные, идёт через RPC.
- **Чтение под RLS.** Функции чтения (`get_*`) выполняются с правами вызывающего (`security invoker`), поэтому
  видимость задают только политики, и pgTAP проверяет именно их. JSON собирают функции `private.*_json`;
  у сообщений и чатов они принимают зрителя (`status`, `listened`, `unreadCount` зависят от него), и триггеры
  Realtime собирают ими то же самое для каждого получателя.
- **Запись через RPC с `security definer`.** Такие функции сами проверяют права и роль и меняют связанные данные
  в одной транзакции: состав чата вместе с составом объекта, системные сообщения, погашение кода приглашения.
- **Права на функции.** Ни одна функция не выполняется по умолчанию: `alter default privileges` снимает `EXECUTE`
  с `public`, `anon` и `authenticated`. Каждая функция явно делает `revoke execute … from public, anon`, а
  `grant execute … to authenticated` получают только те, что вызывает клиент. Служебные RPC для Edge Functions
  доступны только `service_role`. Тест сверяет списки.
- **Первая строка каждой клиентской функции — `private.require_user()`.** Она проверяет, что `auth.uid()` не
  `null` (иначе 401), что у пользователя есть профиль и что он не удалён из компании (иначе 403).
- **Хелперы RLS, триггеры и служебные таблицы лежат в схеме `private`.** PostgREST её не публикует.
  `authenticated` получает `USAGE` на схему и `EXECUTE` только на хелперы, которые вызываются из политик.
- **`user_metadata` не влияет на права.** Пользователь может сам её поменять (`auth.updateUser`). Роль и компания
  берутся только из `profiles`. Триггер регистрации читает из метаданных только `name` (`raw_user_meta_data`),
  `company_name` и `invite_code` (`raw_app_meta_data`: её задаёт только сервер — `tool/create_owner.mjs` и Edge Function
  `join`, поэтому ни компанию не создать, ни код не погасить в обход них). `role` и `company_id` из любых метаданных
  игнорируются.
- **RPC отдают JSON в формате контракта.** Список — массив объектов, один объект — объект. `Supabase*Repository`
  разбирают его готовыми `fromJson`.
- **Ошибки.** Функции бросают `raise sqlstate 'PT404' using hint = 'not_found'`, и PostgREST отвечает
  HTTP 404. Таблица «HTTP → `FailureCode`» из контракта остаётся в силе, а в `hint` лежит машинный код причины.

## Схема
| Таблица | Суть |
|---|---|
| `companies` | `name` |
| `profiles` | `id = auth.users.id`, `company_id`, `name`, `email`, `role`, `removed_at`. `Member.id` совпадает с `userId` |
| `projects` | `name`, `address`, `status`, `progress` (0–100), `company_id` |
| `project_members` | `project_id`, `user_id`; `foremanIds` и `workerIds` выводятся из роли в профиле |
| `invites` | `code` (6 символов из `inviteCodeAlphabet`), `role` (только foreman или worker), `expires_at` (+7 дней), `used_at`, `used_by` |
| `attachments` | владелец, `kind` (photo или voice), `bucket` и `path` в Storage, mime, bytes, width/height, `duration_ms`, `waveform` (40 × 0–100); `message_id` **или** `report_id`, `position`, `taken_at` |
| `reports` | `project_id`, `author_id`, `text`, `created_at` |
| `chats` | `type`, `project_id` (уникальный), `direct_key` (пара id, порядок не важен), `updated_at` |
| `chat_members` | `chat_id`, `user_id`, `last_read_seq`, `removed_at` (отметка прочтения сохраняется, если человека вернут в объект) |
| `messages` | `id uuid`, `seq` (identity, для страниц `before` и `after`), `kind`, `text`, `system_event`, `subject_user_id`, `report_id`; `(sender_id, client_id)` уникальна. У системных `sender_id is null`, в JSON — `"system"` |
| `message_listens` | `message_id`, `user_id` |
| `private.rate_limit_hits` | ключ и время; `private.hit_rate_limit(key, max, window)` |

**Видимость:**
- директор видит все объекты компании, прораб и строитель — только те, где они в `project_members`;
- отчёты, фото и чаты объекта видны тем, кому виден объект;
- чат виден активным участникам, личный — обоим;
- удалённый из компании (`removed_at`) не видит ничего, а в списках коллег его нет.

**Триггеры:**
- `auth.users` insert создаёт профиль: по `company_name` из `app_metadata` — новую компанию с директором; по `invite_code` —
  участника с ролью и компанией из кода, а код гасится атомарно; иначе ошибка, и пользователь не создаётся;
- объект создаётся вместе с чатом, в котором сразу все директора;
- изменения `project_members` и удаление профиля синхронизируют `chat_members` и пишут системные сообщения
  `memberAdded` / `memberRemoved`;
- сообщения, прочтения, прослушивания и изменения состава рассылают события Realtime.

## RPC и эндпоинты контракта
| Контракт | Supabase |
|---|---|
| login / logout / restore | GoTrue: `signInWithPassword`, `signOut`, обновление сессии; профиль — `get_me()` |
| register | закрыта: директора заводит админ (`tool/create_owner.mjs`, admin API, `app_metadata.company_name`) |
| join | Edge Function `join` |
| `GET /projects`, `/:id` | `get_projects()`, `get_project(p_id)` |
| `POST /projects` | `create_project(p_name, p_address)` |
| `PUT /projects/:id` | `update_project(p_id, p_name?, p_address?, p_status?, p_progress?, p_foreman_ids?, p_worker_ids?)`. `null` означает «не менять», так что это частичное обновление |
| `POST/DELETE /projects/:id/foremen` | `assign_foreman(p_project_id, p_foreman_id)`, `remove_foreman(...)` |
| `GET /team/members?query=&role=` | `get_members(p_query?, p_role?)`. Правила `matchName` перенесены в `private.fold_name()` и `private.latin_to_cyrillic()` |
| `POST /team/invite` | `create_invite(p_role)` |
| `DELETE /team/members/:id` | Edge Function `remove-member` → служебная RPC `remove_member(p_actor_id, p_member_id)` + admin API |
| `GET /reports`, `/:id` | `get_reports(p_project_id?)`, `get_report(p_id)` |
| `POST /reports` | `submit_report(p_project_id, p_text, p_photos)`, где `p_photos` — `[{attachmentId, takenAt}]`, до 5 |
| Заявки на материалы | `get_supply_requests()`, `get_supply_request(p_id)` и по функции на шаг — таблица в api-contract.md, «Supply» |
| `POST /uploads` | `create_upload(p_content_type, p_bytes, p_width?, p_height?, p_duration_ms?, p_waveform?)` → `{attachmentId, bucket, path}` |
| `GET /chats` | `get_chats()` |
| `GET /chats/:id/messages` | `get_messages(p_chat_id, p_before?, p_after?, p_limit?)` → `{messages, truncated}` |
| `POST /chats/:id/messages` | `send_message(p_chat_id, p_client_id, p_kind, p_text?, p_attachment_ids?)`; повтор с тем же `clientId` возвращает то же сообщение |
| `POST /chats/direct` | `get_or_create_direct(p_user_id)` |
| `POST …/read`, `…/listened` | `mark_read(p_chat_id, p_up_to)`, `mark_listened(p_chat_id, p_message_id)` |

HTTP-статусы 200/201 у RPC не различаются: PostgREST отвечает 200. Повтор отправки клиенту отличать не нужно.

## Авторизация
- **Регистрации нет** (с 2026-12-03). Директора с компанией создаёт `tool/create_owner.mjs`: `admin/users` с
  `user_metadata: {name}` и `app_metadata: {company_name}`, временный пароль печатается один раз. Если триггер
  отклонил вставку, GoTrue отвечает 500 «Database error creating new user».
- **Триггер регистрации отложен до `COMMIT`** (`constraint trigger … initially deferred`). `admin.createUser`
  вставляет пользователя без `app_metadata` и дописывает её вторым запросом той же транзакции, поэтому обычный
  `AFTER INSERT` не видел `invite_code`. Отложенный триггер перечитывает строку при `COMMIT`, а его исключение
  по-прежнему откатывает всю регистрацию. В pgTAP `tests.create_user` повторяет этот порядок.
- **Edge Function `join`** (`verify_jwt = false`):
  1. Ограничивает попытки: 10 в минуту с IP и с устройства (`X-Device-Id`). Сверх — 429 и `Retry-After: 60`.
     IP берётся из `cf-connecting-ip`, иначе из **последнего** адреса `X-Forwarded-For`: первый подставляет
     сам клиент. Смоук-тест проверяет, что выдуманный `X-Forwarded-For` лимит не сбрасывает.
  2. Вызывает `admin.createUser` с `email_confirm`, `user_metadata: {name}`, `app_metadata: {invite_code}`.
     GoTrue проверяет email раньше триггера, поэтому занятый email даёт 409, а код не тратится.
  3. Триггер гасит код одним `UPDATE … WHERE used_at IS NULL AND expires_at > now() RETURNING`. Если код
     не подошёл, триггер бросает исключение, и пользователь не создаётся. Функция тогда отвечает 404.
     Из двух одновременных запросов с одним кодом успешен один.
  4. Входит под новым пользователем и отвечает `201 {session, user, company}`.
- **Edge Function `remove-member`** (JWT директора, тело `{memberId}`):
  1. Проверяет токен (`auth.getUser`) и вызывает служебную RPC `remove_member(p_actor_id, p_member_id)`:
     проверка, что вызывающий — директор, `removed_at`, чистка `project_members` и чатов, системные сообщения —
     одной транзакцией. RPC доступна только `service_role`: если бы клиент мог вызвать её сам, удаление прошло бы
     без блокировки.
  2. Через admin API блокирует пользователя (`ban_duration`). У GoTrue нет admin-метода «выйти со всех устройств»
     по id пользователя: `admin.signOut` принимает JWT самого пользователя. Но заблокированному GoTrue не обновляет
     сессию (`Invalid Refresh Token: User Banned`) и не даёт войти (`user_banned`), а это и есть выход со всех
     устройств. Через ≤ 15 минут истекает и access-токен. Проверено смоук-тестом.
  3. Повтор после сбоя на шаге 2: RPC отвечает `already_removed`, функция ещё раз ставит блокировку и отвечает
     404, как требует контракт.
- **Удалённый участник до истечения access-токена** получает от RPC 403 с `hint: "account_removed"`. Прямые
  чтения таблиц под RLS возвращают ему пустой результат.

### Клиент
Подключён 2026-11-02 (ветка `feat/supabase-client`). Устройство — в CLAUDE.md («Репозитории и DI», «Фото», «Чат»).
- **Сборка:** `--dart-define` `BACKEND=supabase`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, локально из `env/local.env`
  (`node tool/local_env.mjs`, файл не в git). Release без `BACKEND` не запускается, а показывает, чего не хватает.
  Телефон по USB видит стек через `adb reverse tcp:54321 tcp:54321`; Android пускает открытый HTTP только на
  `127.0.0.1`, `localhost` и `10.0.2.2`.
- **Сессия:** хранит и обновляет supabase_flutter, в secure storage (`SecureSessionStorage`); поток паролей без PKCE
  (`AuthFlowType.implicit`). Профиль — `get_me`, последний кэшируется для старта без сети.
- **Ошибки** (`failureFromSupabase`): `PT<статус>` + `hint` по таблице контракта. 403 `account_removed` / `no_profile`
  на запросах данных — `sessionExpired` и выход на этом устройстве; на входе и восстановлении сессии
  `account_removed` — `accountDisabled` («Доступ закрыт. Обратитесь к директору компании»), как и GoTrue
  `user_banned`. Выход, который делает сам Auth (refresh-токен отозван, бан), тоже возвращает на экран входа.
- **Файлы:** RPC отдают `bucket` и `path` вложения, клиент пишет их в `url` как `storage:<bucket>/<path>`, подписывает
  одним `createSignedUrls(paths, 3600)` на бакет и экран и кэширует ссылку и файл по `attachmentId`
  (`RemoteFiles`). Загрузка: `create_upload`, затем `POST /storage/v1/object/<bucket>/<path>` с JWT пользователя (Dio,
  прогресс по `onSendProgress`). Перезаписи нет: повтор уже сохранённого файла (409 `Duplicate`) клиент считает успехом.
- **Реальное время:** приватный канал `user:<id>` (`RealtimeChannelConfig(private: true)`). После повторного входа
  в канал и возврата приложения из фона — `get_chats()` и `get_messages(after:)` открытых чатов. Выход или смена
  пользователя закрывают канал.
- Отличия JSON от контракта: у фото отчёта и вложений сообщений вместо `url` и `thumbnailUrl` — `bucket` и `path`;
  у системного сообщения `senderId` — `"system"` (`systemSenderId` клиента); `get_messages` отдаёт объект
  `{messages, truncated}`, остальные `get_*` — сразу массив или объект без обёртки (`projects`, `reports`…).
- Проект меняется частично: клиент шлёт в `update_project` только изменённые поля.
- Интеграционный тест `integration/supabase` (не входит в `flutter test`) прогоняет настоящие репозитории по HTTP
  и WebSocket: код приглашения → вход по коду → чат объекта с фото и голосовым → отчёт → удаление участника.

## Storage
- **Бакеты** (оба закрытые, создаются миграцией):
  - `photos` — до 10 МБ, `image/jpeg`, `image/png`, `image/webp`;
  - `voice` — до 2 МБ, `audio/mp4`.
- **Путь:** `{company_id}/{user_id}/{attachment_id}.{jpg|png|webp|m4a}`.
- **Политики `storage.objects`:**
  - `insert` — только по своему неприкреплённому вложению с таким путём;
  - `select` — владельцу и тем, кто видит сообщение или отчёт;
  - `update` и `delete` не заданы.
- «Загружено до конца» = объект есть в `storage.objects`. Это проверяется при прикреплении к сообщению или отчёту.

## Реальное время
Realtime Broadcast из базы: триггеры вызывают `realtime.send(payload, event, 'user:<id>', true)`.
`message.created` собирается при `COMMIT` (отложенный триггер, миграция `…120600`): `send_message` прикрепляет
фото и голосовое после вставки сообщения, и событие при вставке уходило без вложений. Политика
на `realtime.messages` пускает пользователя только в свой канал `user:<id>` и только пока он активен в компании.
Политики на запись нет: клиенты в эти каналы ничего не шлют. Это та же модель «одна очередь на пользователя»,
что у STOMP в контракте, и то же тело событий. Переподключение работает как в контракте: `get_chats()` и
`get_messages(after=…)`.

| Событие | Кому |
|---|---|
| `message.created` + `chat.updated` | всем активным участникам чата, включая отправителя (его другие устройства) |
| `message.status` | авторам сообщений, которые только что прочитали; читателю — `chat.updated` с новым `unreadCount` |
| `message.listened` | автору голосового |
| `chat.removed` | тому, кого убрали из объекта; остальным — системное сообщение и `chat.updated` |
| `supply.updated` | всем, кто видит заявку на материалы, включая автора шага; только id, клиент перечитывает список |
| `chat.updated` | обоим при создании личного чата, всем при смене названия объекта |

Кадр в канале — `{"event": "broadcast", "payload": {"event": "message.created", "payload": {...}}}`. Внутреннее
`payload` — тело из контракта (`{"type": "message.created", "chatId": …, "message": …}`) плюс `id`, который
добавляет `realtime.send`.

## Ограничения частоты
`private.hit_rate_limit`: `join` — 10 в минуту на IP и устройство, `create_upload` — 60 в минуту
на пользователя, `send_message` — 30 в минуту на пользователя. Сверх лимита — 429.

## Отклонения от контракта (MVP)
- Сервер не проверяет содержимое файлов: тип по байтам, повторную вырезку EXIF, длительность голосового.
  Миниатюр нет: Image Transformations есть только на платном плане. Сервер доверяет клиентскому сжатию, тип
  и размер ограничивает бакет. `thumbnailUrl` клиент берёт равным `url`.
- Неприкреплённые вложения через сутки не удаляются. Позже это сделают pg_cron и Edge Function: файлы удаляются
  только через Storage API, а не через `DELETE` из `storage.objects`.
- Лимит по IP есть только у `join`. Остальные лимиты считаются по пользователю.
- Пути — `/rest/v1/rpc/<функция>` вместо REST-путей контракта. Вместо STOMP — Supabase Realtime.

## Этапы
Все сделаны 2026-11-02, по коммиту на этап.
1. Каркас: схемы, enum'ы, `companies`, `profiles`, триггер регистрации, хелперы, права, `get_me`, хелперы pgTAP.
2. Объекты и составы, частичный `update_project`.
3. Команда: приглашения, `join`, `remove_member` и `remove-member`, поиск, ограничения частоты.
4. Вложения, Storage, отчёты.
5. Чаты: составы, системные сообщения, отправка, история, прочтение и «прослушано», личные чаты.
6. Realtime.
7. `seed.sql` — демо-данные как в Fake.
8. Документация.

9. Клиент: `Supabase*Repository` поверх `supabase_flutter`, файлы, Realtime, интеграционный тест (см. «Клиент»).
   Исправление по его итогам: `message.created` с вложениями (`…120600_message_events_on_commit`).

## Тесты
- **pgTAP** (`supabase test db`, 225 проверок) — каждый файл в транзакции с откатом:
  - `010_privileges` — сверяет с каталогом списки клиентских и служебных функций. Каждую клиентскую функцию
    вызывает с `null` от `anon` (42501), от `authenticated` без пользователя (`PT401`) и от пользователя без
    профиля (`PT403 no_profile`); каждую служебную — от обычного пользователя (42501). Проверяет, что RLS включён
    везде и что у `authenticated` нет записи ни в одну таблицу;
  - `020_foundation` — регистрация, метаданные (`role` и `company_id` игнорируются), `get_me`, видимость
    без профиля и после удаления;
  - `030_projects` … `070_realtime` — по этапам.
- **Смоук** (`node supabase/tests/edge/smoke.mjs`, 37 проверок) — то, что SQL не проверит: демо-вход через
  GoTrue, Edge Functions (`join`: 201/404/409/400/429, подделанный `X-Forwarded-For`; `remove-member`: 204/404/403/400,
  401 без токена, с publishable-ключом вместо токена и с поддельным токеном,
  отказ в обновлении сессии и во входе после блокировки), загрузка в Storage и подписанные ссылки, подписка
  на канал Realtime и доставка сообщения. Ждёт `db reset` (демо-данные) и сам создаёт свои данные, поэтому
  запускается сколько угодно раз. Если лимит `join` исчерпан прошлым запуском, ждёт минуту.

Новую клиентскую функцию добавлять в `client_functions` в `010_privileges.sql`, служебную — в `service_functions`.
Тестовые пользователи — `tests.new_owner` / `tests.new_member`, вход — `tests.login_as`, ошибка —
`tests.error_of(sql)` → `'PT403 owner_only'`.

## Демо-данные
`seed.sql` повторяет Fake: «СтройБишкек», входы `owner@`, `foreman1@`, `foreman2@`, `worker1@`, `worker2@`,
`worker3@buildflow.kg` с паролем `123456` (директор регистрирует компанию, остальные входят по кодам приглашения),
четыре объекта с составами, пять отчётов, переписка: «Ала-Тоо» — 66 сообщений, у директора 3 непрочитанных.
Только текст: фото и голосовым нужны настоящие файлы в Storage. Id постоянные: пользователи
`a0000000-0000-4000-8000-00000000000N` (1 — директор, 2–3 — прорабы, 4–6 — строители), объекты
`b0000000-…-00000000000N`, личные чаты `c0000000-…`.

## Локальный запуск
Нужны Docker Desktop (запущен) и Node.js. Команды выполняются из корня репозитория.

```bash
npx supabase@2.122.0 start      # первый раз скачивает образы, несколько минут
npx supabase@2.122.0 db reset   # пересоздать базу: миграции + seed.sql
npx supabase@2.122.0 test db    # тесты pgTAP из supabase/tests/database
node supabase/tests/edge/smoke.mjs   # Edge Functions, Storage, Realtime на запущенном стеке
npx supabase@2.122.0 stop       # остановить
```
`start` печатает адреса и ключи: API `http://127.0.0.1:54321`, Studio `http://127.0.0.1:54323`. Локальные publishable
и secret ключи постоянные (`sb_publishable_ACJW…`, `sb_secret_N7UND…`), в `status -o json` — `PUBLISHABLE_KEY` и `SECRET_KEY`.
Новую Edge Function или изменение `config.toml` стек подхватывает только после `stop` и `start`.
