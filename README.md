# Нашата зимнина

Семеен сайт за зимнината: партиди с количество, срок на годност, място и бележка.
Оранжево = остава под 1 месец, червено = срокът е минал. Всички от семейството виждат един и същ
списък на телефоните си, на живо. Данните са в [Supabase](https://supabase.com), а вход има само
за имейлите, които ти добавиш (Row Level Security).

Сайтът е само `index.html` + `config.js` + `vendor/supabase.js` – без сървър и без build.

## Какво е тайно и какво не

| Ключ | Може ли в хранилището? |
|---|---|
| Project URL и **anon / publishable** ключ | Да – предвидени са да са публични. Без вход и без твоя имейл в списъка не отварят нищо (RLS). |
| **service_role / secret** ключ | **НИКОГА.** Не ти трябва в този проект. |
| Списъкът с имейли на семейството | Не е в кода – въвежда се само в базата (стъпка 3). |

## Настройка стъпка по стъпка

### 0. Пусни сайта с GitHub Pages (еднократно)
1. В хранилището: **Settings → Pages**.
2. **Source: Deploy from a branch**, **Branch**: `claude/gifted-darwin-bid0q4` (или `main`, след като
   слееш клона), папка **/ (root)** → **Save**.
3. След ~1 минута сайтът е на **https://dilyanniliev.github.io/zimnina/**.

### 1. Проект в Supabase
1. Отиди на <https://supabase.com> → **Start your project** → влез (може с GitHub).
2. **New project** → име `zimnina`, измисли парола за базата (запиши я, не ти трябва за сайта),
   регион най-близо до теб (напр. Frankfurt) → **Create new project**. Изчакай 1–2 минути.

### 2. Таблици и защита
1. Вляво: **SQL Editor** → **New query**.
2. Копирай целия файл [`supabase/schema.sql`](supabase/schema.sql), постави го и натисни **Run**.
   Трябва да види „Success. No rows returned“.

### 3. Кой е от семейството
В същия SQL Editor пусни (замени със своите имейли, малки букви):

```sql
insert into public.allowed_emails (email) values
  ('ti@primer.bg'),
  ('zhena@primer.bg'),
  ('mama@primer.bg');
```
По-късно добавяш човек със същия `insert`, махаш с `delete from public.allowed_emails where email = '...';`.

### 4. Свържи сайта с Supabase
1. **Project Settings** (зъбчатото колело) → **API** (или **Data API / API Keys**).
2. Копирай **Project URL** и ключа **anon** (на новите проекти се казва **publishable**, започва с `sb_publishable_…`).
3. Отвори `config.js` и ги попълни:
   ```js
   window.ZIMNINA_CONFIG = {
     SUPABASE_URL: "https://xxxxxxxx.supabase.co",
     SUPABASE_ANON_KEY: "eyJ…  или  sb_publishable_…"
   };
   ```
   Най-лесно: в GitHub отвори `config.js` → молива (Edit) → Commit.
   Не копирай `service_role` / `secret`!

### 5. Вход с имейл (важно за телефоните)
1. **Authentication → URL Configuration**:
   - **Site URL**: `https://dilyanniliev.github.io/zimnina/`
   - **Redirect URLs** → Add: `https://dilyanniliev.github.io/zimnina/**`
2. **Authentication → Emails → Templates → Magic link** – добави в писмото кода, за да може да се
   влиза и ако връзката се отвори в друго приложение:
   ```html
   <h2>Вход в Нашата зимнина</h2>
   <p><a href="{{ .ConfirmationURL }}">Натисни тук за вход</a></p>
   <p>Или въведи кода: <b>{{ .Token }}</b></p>
   ```
3. Дръж **Authentication → Sign In / Providers → Email** включен и **Confirm email** включен (по подразбиране е така).

### 6. Първо влизане и заключване
1. Отвори сайта, напиши имейла си → „Изпрати връзка за вход“ → отвори писмото **на същия телефон** и натисни връзката (или въведи кода).
2. Същото направи всеки от семейството веднъж. Сесията се пази – после влизането е автоматично.
3. Когато всички са влезли поне веднъж: **Authentication → Sign In / Providers → „Allow new users to sign up“ → изключи.**
   Така никой външен не може дори да направи акаунт. (И без това не вижда данни – RLS.)

Бележка: вграденият имейл на Supabase праща малко писма на час. За семейство стига, защото сесията
се пази. Ако стане тясно – настрой собствен SMTP в **Authentication → Emails → SMTP Settings**.

### 7. На телефона
Отвори сайта в браузъра → меню → **Добави към началния екран**.

## Как е защитено
- Таблиците `batches` и `places` имат включен RLS; единствената политика пуска само влезли потребители,
  чийто **потвърден** имейл е в `allowed_emails` (функция `is_family()`).
- `allowed_emails` не се чете и не се променя през API – само от SQL Editor.
- Анонимни (невлезли) заявки не получават нищо.

## Локално пускане
```
python3 -m http.server 8000   # после http://localhost:8000
```
За вход локално добави `http://localhost:8000/**` в Redirect URLs.
