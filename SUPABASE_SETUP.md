# Supabase Setup Guide

This guide is for the static GitHub Pages frontend in this folder.

## 1. Create the project

1. Go to [supabase.com](https://supabase.com/).
2. Create a new project.
3. Choose a region close to Bangkok/Singapore if available.
4. Save the project URL and anon public key from **Project Settings > API**.

Use only the anon public key in frontend code. Never put the service role key in GitHub Pages.

## 2. Add the database schema

1. Open **SQL Editor**.
2. Paste the contents of `supabase-schema.sql`.
3. Run it.

This creates courses, memberships, assignments, recipients, submissions, progress events, teacher feedback, and row-level security policies.

## 3. Turn on Google login

In Supabase:

1. Go to **Authentication > Providers**.
2. Enable **Google**.
3. Supabase will show a callback URL. Copy it.

In Google Cloud:

1. Create or open a Google Cloud project.
2. Configure the OAuth consent screen.
3. Create OAuth credentials for a web application.
4. Add the Supabase callback URL as an authorised redirect URI.
5. Copy the Google client ID and client secret back into Supabase.

## 4. Add allowed URLs

In Supabase **Authentication > URL Configuration**, set:

- Site URL: your GitHub Pages URL, for example `https://your-name.github.io/harrow-cs-platform/`
- Redirect URLs:
  - `https://your-name.github.io/harrow-cs-platform/`
  - `http://localhost:4173/`
  - `http://127.0.0.1:4173/`

## 5. Wire the frontend

Add Supabase JS to `index.html` before `app.js`:

```html
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
```

Then replace the Google button handler in `app.js` with:

```js
const supabase = window.supabase.createClient(
  "YOUR_SUPABASE_URL",
  "YOUR_SUPABASE_ANON_KEY",
);

document.querySelector("#googleButton").addEventListener("click", async () => {
  await supabase.auth.signInWithOAuth({
    provider: "google",
    options: {
      redirectTo: window.location.origin + window.location.pathname,
    },
  });
});
```

After login, create or update the signed-in user profile:

```js
const { data } = await supabase.auth.getUser();
const user = data.user;

if (user) {
  await supabase.from("profiles").upsert({
    id: user.id,
    email: user.email,
    full_name: user.user_metadata.full_name || user.email,
    avatar_url: user.user_metadata.avatar_url,
  });
}
```

## 6. Suggested first admin workflow

The first teacher account needs to be added manually.

1. Sign in once with Google.
2. In Supabase, open **Table Editor > profiles** and copy your `id`.
3. Create a course row in `courses` with your profile id as `created_by`.
4. Add yourself to `class_members` with role `teacher`.
5. Add students to `class_members` after they sign in.

Later, we can build a teacher-only setup screen so you do not have to use Table Editor.

## 7. Google Classroom later

Do not start with Classroom sync. Get the standalone platform working first.

The sensible Classroom integration order is:

1. Import Google Classroom courses and rosters.
2. Link a local course to a Classroom course.
3. Optionally push assignments to Classroom.
4. Optionally sync grades back.

Classroom sync requires extra Google OAuth scopes and may need school/admin approval.
