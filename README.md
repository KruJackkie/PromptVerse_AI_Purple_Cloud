# PromptVerse AI Cloud Edition
1. Create a new Supabase project at https://supabase.com/dashboard. In SQL Editor run schema.sql once.
2. In config.js enter the Project URL and publishable (or legacy anon) key. Never use a service role or secret key.
3. Create a new GitHub repository (e.g. promptverse-ai). Upload index.html, config.js, schema.sql, README.md and .nojekyll to repository root. Commit.
4. GitHub Settings > Pages > Deploy from a branch > main / root > Save. Open the HTTPS URL shown when deployment finishes. Alternatively deploy the static repository using Vercel.
5. Supabase Authentication > URL Configuration: set Site URL to the deployed URL and add that same full URL (including trailing slash or index.html if used) to Redirect URLs. Enable email signup and confirmation. Configure custom SMTP for production.
6. Open website, register, verify email, sign in. Create a prompt, sign out, sign in on another device, check that the prompt persists. Use a second account to verify isolation. Test password reset. 
7. Existing Local Edition: export JSON, then import after sign-in. Import replaces the current account library.

Data: account-specific JSON workspace in PostgreSQL, secured by RLS. No public sharing/admin roles. Cover images are embedded in JSON (max 700 KB each), so intended for small libraries; larger deployments should use Storage and normalized tables. Conflicting writes from another device are rejected: export JSON before reloading and reconcile manually. No background sync. GitHub holds source, not passwords or private prompt data. Browser stores Supabase session. Network required. SQL should be run once in a new project. Live integration not tested without project credentials.
