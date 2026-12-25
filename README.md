# ClassMaster (tuition-class-manager)

An all-in-one tuition class management system built with Vue 3, Quasar, and Supabase. It includes a public landing page, login and registration, and a dashboard for managing users, students, subjects, and classes.

## Demo

A static GitHub Pages build is published at:

**https://kdjayakody.github.io/tuition-class-manager/**

That demo is a client-side SPA. Public pages load without a backend. Login, registration, and dashboard data require a configured Supabase project. If `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` are not provided at build time, the app still loads and shows a setup prompt instead of a blank screen.

The GitHub Pages workflow reads those values from repository secrets when they exist:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Until those secrets are added, the hosted demo is a UI preview only.

## Features

- **Landing page** with links to log in, register, and open the dashboard.
- **Authentication** with Supabase Auth: register, log in with email and password, and log out.
- **Protected dashboard** (`/dashboard`) that requires a signed-in user.
- **Dashboard overview** with summary cards. Attendance, payments, and exam modules are listed in the sidebar but are not implemented yet.
- **User management** (`/dashboard/users`): list profiles, create users, edit role and name, and delete users.
- **Student management** (`/dashboard/students`): register students and store school, grade, registration number, and parent contact.
- **Classes and subjects** (`/dashboard/classes`): add, edit, and delete subjects; create and edit classes with subject, grade, tutor, schedule, monthly fee, and active status.
- **Profile** (`/dashboard/profile`): view the signed-in account. The profile form is currently display-only.

## Tech stack

- Vue 3.5
- Quasar 2 (Quasar CLI with Vite, `@quasar/app-vite`)
- Supabase (`@supabase/supabase-js`) for authentication and data
- Pinia, Vue Router 4, Vue I18n 11, Axios
- ESLint and Prettier

## Prerequisites

- Node.js 20, 22, 24, 26, or 28 (`engines` in `package.json`)
- npm 6.13.4 or later (Yarn also works)
- A [Supabase](https://supabase.com) project if you want login and dashboard data

## Local setup

1. Clone the repository and install dependencies:

   ```bash
   git clone https://github.com/kdjayakody/tuition-class-manager.git
   cd tuition-class-manager
   npm install
   ```

2. Create a Supabase project, then open **Project Settings → API** and copy the project URL and the `anon` `public` key. Do **not** use the `service_role` key in this frontend app.

3. Copy the example env file and fill in your values:

   ```bash
   cp .env.example .env
   ```

   ```bash
   VITE_SUPABASE_URL=https://your-project-ref.supabase.co
   VITE_SUPABASE_ANON_KEY=your-anon-key-here
   ```

4. In the Supabase SQL editor, run [`supabase/schema.sql`](supabase/schema.sql). That script creates:

   - `profiles`, `student_details`, `subjects`, and `classes`
   - a trigger that creates a profile when a user signs up
   - `delete_user_completely()` for admin/staff deletes
   - row-level security policies for authenticated users

5. Start the development server:

   ```bash
   npm run dev
   ```

   Quasar prints the local URL, usually `http://localhost:9000`.

6. Register an account in the app, then promote that user to admin in the SQL editor:

   ```sql
   update public.profiles
   set role = 'admin'
   where email = 'you@example.com';
   ```

   Sign out and back in if the dashboard still treats the account as a regular user.

## Scripts

```bash
npm run lint     # lint the source files
npm run format   # format files with Prettier
npm run build    # production SPA build (output in dist/spa)
npm run dev      # local development server
```

Preview a production build locally:

```bash
npm run build
npx quasar serve dist/spa --history
```

GitHub Pages builds use hash routing and the `/tuition-class-manager/` public path:

```bash
GITHUB_PAGES=true npm run build
```

## GitHub Pages

Pushes to `main` run [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml). The workflow:

1. Installs dependencies with `npm ci`
2. Builds the SPA with `GITHUB_PAGES=true`
3. Publishes `dist/spa` with `actions/configure-pages`, `actions/upload-pages-artifact`, and `actions/deploy-pages`

In the repository settings, set **Pages → Build and deployment → Source** to **GitHub Actions** if it is not already enabled. The workflow also requests Pages enablement on deploy.

Optional: add the two `VITE_SUPABASE_*` repository secrets if the hosted demo should talk to your Supabase project. The anon key is a public client key, but anyone who can open the site can read it, so keep row-level security enabled.

## Vercel

`vercel.json` builds the same SPA for Vercel with history-mode routing and a fallback rewrite to `index.html`. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in the Vercel project environment variables before deploying.

## Customize the configuration

See [Configuring quasar.config.js](https://v2.quasar.dev/quasar-cli-vite/quasar-config-js).

## License

This project is licensed under the [MIT License](LICENSE).
