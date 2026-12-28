# Нашата зимнина

Семеен сайт за зимнината: партиди с количество, срок на годност, място и бележка.
Оранжево = остава под 1 месец, червено = срокът е минал. Всички от семейството виждат един и същ
списък на телефоните си, на живо. Данните са в [Supabase](https://supabase.com), а вход има само
с един семеен потребител и парола (Row Level Security).

Сайтът е само `index.html` + `config.js` + `vendor/supabase.js` – без сървър и без build.

## Какво е тайно и какво не

| Ключ | Може ли в хранилището? |
|---|---|
| Project URL и **anon / publishable** ключ | Да – предвидени са да са публични. Без вход не отварят нищо (RLS). |
| **service_role / secret** ключ | **НИКОГА.** Не ти трябва в този проект. |
| Паролата на семейството | Не е в кода – въвежда се само в Supabase и на устройствата. |

## Как работи входът
Има **един** семеен потребител и парола. Писма и имейли не се използват. (Supabase изисква акаунтът
да има „имейл“ форма, затова потребител `familia` вътрешно е `familia@zimnina.app` – на този адрес
нищо не се праща.) Устройствата остават влезли, докато не натиснеш „Изход“.

## Настройка стъпка по стъпка

### 0. Пусни сайта с GitHub Pages (еднократно)
1. В хранилището: **Settings → Pages**.
2. **Source: Deploy from a branch**, **Branch**: `claude/gifted-darwin-bid0q4` (или `main`, след като
   слееш клона), папка **/ (root)** → **Save**.
3. След ~1 минута сайтът е на **https://dilyanniliev.github.io/zimnina/**.

### 1. Проект в Supabase
1. <https://supabase.com> → **Start your project** → влез.
2. **New project** → име `zimnina`, парола за базата (запиши я, на сайта не ти трябва), регион Frankfurt → **Create**.

### 2. Таблици и защита
**SQL Editor → New query** → постави целия [`supabase/schema.sql`](supabase/schema.sql) → **Run**.

### 3. Семейният потребител
1. **Authentication → Users → Add user → Create new user**.
2. Email: `familia@zimnina.app` (можеш `ime@zimnina.app`, само латиница). Password: измисли парола.
3. Сложи отметка **Auto Confirm User** → **Create user**.
4. В SQL Editor пусни (със същото име като в стъпка 3.2):
   ```sql
   insert into public.allowed_emails (email) values ('familia@zimnina.app');
   ```

### 4. Забрани нови акаунти
**Authentication → Sign In / Providers** → **Allow new users to sign up** → изключи.
Така никой друг не може да направи акаунт. Тази стъпка е важна.

### 5. Свържи сайта
**Project Settings → API** → копирай **Project URL** и ключа **anon/publishable** в `config.js`
(най-лесно през GitHub: отвори `config.js` → молива → Commit). Не слагай `service_role`/`secret`.

### 6. Влизане
Отвори сайта → потребител `familia` и паролата → **Вход**. Направи го веднъж на всеки телефон.
На телефона: меню на браузъра → **Добави към началния екран**.

Смяна на паролата: Authentication → Users → потребителя → Send/Reset или **Update password**.

## Как е защитено
- RLS е включен на `batches` и `places`; достъп има само влязъл потребител от `allowed_emails`.
- `allowed_emails` не се чете и не се променя през API.
- Невлезли заявки не получават нищо; нови акаунти са забранени.

## Локално пускане
```
python3 -m http.server 8000   # после http://localhost:8000
```
