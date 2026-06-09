# Harrow CS Learning Hub

Static frontend prototype for a Kognity-inspired Computer Science learning platform with Harrow Bangkok styling.

## Files

- `index.html` - app shell and views
- `styles.css` - responsive Harrow-inspired UI
- `app.js` - mock data, role switching, view routing, assignment preview
- `SUPABASE_SETUP.md` - guided setup for auth, redirects, and wiring
- `supabase-schema.sql` - starter database schema and row-level security policies

## GitHub Pages

1. Create a new GitHub repository.
2. Add these files to the repository root.
3. In GitHub, go to **Settings > Pages**.
4. Choose **Deploy from a branch**.
5. Select `main` and `/root`.
6. Save, then open the published `github.io` URL.

## Supabase Wiring Points

The current app is intentionally static. When Supabase is ready:

- Replace the Google button alert in `app.js` with Supabase OAuth.
- Replace `appState` mock data with Supabase queries.
- Add row-level security so students only see their own enrollments, submissions, scores, and feedback.
- Keep service-role keys out of GitHub Pages. Only the public anon key belongs in frontend code.

## Suggested Tables

- `profiles`
- `courses`
- `class_members`
- `assignments`
- `assignment_recipients`
- `submissions`
- `progress_events`
- `question_attempts`
- `teacher_feedback`
