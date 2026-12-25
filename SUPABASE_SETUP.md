# Supabase setup — Darjeeling Trip Splitter

This site uses Supabase Auth and a single private JSONB row per signed-in user. The browser uses only the Supabase publishable key. The database secret/service-role key is never used by the website.

## 1. Create the database table and security policies

1. Open your Supabase project: https://supabase.com/dashboard/project/jmbyuukcfnusljqujdwi
2. Open **SQL Editor**.
3. Click **New query**.
4. Open `supabase/schema.sql` in this repository.
5. Copy the entire file into the SQL Editor and click **Run**.
6. Confirm the query completes successfully.

The script creates `public.trip_data`, enables Row Level Security, grants table access only to authenticated users, and applies a policy requiring `auth.uid() = user_id`. It also adds the table to the Realtime publication when available.

## 2. Configure the GitHub Pages redirect URL

In Supabase, open **Authentication → URL Configuration**.

Set **Site URL** to:

`https://emperor-b.github.io/Dargeling-Trip/`

Add this exact URL to **Redirect URLs**:

`https://emperor-b.github.io/Dargeling-Trip/`

Save the changes. This allows Supabase email-confirmation and password-reset links to return to the GitHub Pages website.

## 3. Create your cloud account on the PC first

Use the PC browser that already contains your friends, expenses and repayments.

1. Open https://emperor-b.github.io/Dargeling-Trip/
2. Choose **Create account**.
3. Use the Gmail address shown on your Supabase organisation (the app pre-fills it).
4. Choose a new, unique cloud password and confirm it.
5. Open the confirmation email and click the confirmation link.
6. Return to the site and log in with the same email and cloud password.

If you already created an account on mobile, use **Log in** on the PC instead.

## 4. Migrate the existing PC trip data

Stay on the PC browser that already contains your friends, expenses and repayments:

1. Sign in to the cloud account.
2. The app should detect the locally saved trip records and show **Move your existing PC data to the cloud**.
3. Click **Download this device's data backup first** if you want an extra copy.
4. Click **Upload this device's saved trip data**.
5. Confirm the upload. The app will store that trip snapshot in the signed-in user's private cloud row.

Do not choose a blank mobile copy as the source. The PC is the source because it contains the existing records.

## 5. Connect your mobile

1. Open the same GitHub Pages URL on your phone.
2. Log in with the same Gmail address and cloud password.
3. The app will load the cloud trip data.
4. Friends, expenses and repayments should now match the PC.
5. Changes saved on either device are sent to the cloud; Realtime updates are subscribed for the signed-in user's own row.

## Important notes

- The project URL and `sb_publishable_...` key in `index.html` are public browser configuration. This is expected for Supabase client apps; database access is protected by Auth and RLS.
- Never put a `sb_secret_...` or `service_role` key in GitHub or browser code.
- The app keeps a local browser copy for offline resilience and JSON backup/restore. Cloud sync starts only after sign-in and the first migration choice is completed.
- If PC and cloud contain different non-empty copies, the app asks which copy to keep instead of silently overwriting either.
- Supabase Free projects may pause after a week of very low activity. If this happens, resume the project in the Supabase dashboard.
