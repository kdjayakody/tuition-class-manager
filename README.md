# ClassMaster (tuition-manager)

An all-in-one tuition class management system built with Vue 3, Quasar and Supabase. It includes a public landing page, login and registration, and a dashboard for managing users, students, subjects and classes.

## Features

- **Landing page** with links to log in, register and open the dashboard.
- **Authentication** with Supabase Auth: register, log in with email and password, and log out.
- **Protected dashboard** (`/dashboard`) that requires a signed-in user, with a dashboard layout.
- **Dashboard overview** with stat cards for Total Students, Active Classes, Monthly Revenue and New Tutors, plus a Recent Enrollments panel.
- **User management** (`/dashboard/users`): list users with email, full name, role and created date; add, edit and delete users.
- **Student management** (`/dashboard/students`): register students and list them with name, registration number, school and parent contact; edit and delete students.
- **Classes and subjects** (`/dashboard/classes`): add, edit and delete subjects (name and code); create and edit classes with subject, grade, assigned tutor, schedule, monthly fee and active status.
- **Profile** (`/dashboard/profile`): update general information and change the password.
- Deployment configuration for Vercel (`vercel.json`).
- `TASKS.md` tracks completed modules and planned ones, such as attendance, fees and payments, exams and results.

## Tech stack

- Vue 3.5
- Quasar 2 (Quasar CLI with Vite, `@quasar/app-vite`)
- Supabase (`@supabase/supabase-js`) for authentication and data
- Pinia, Vue Router 4, Vue I18n 11, Axios
- ESLint and Prettier

## Getting started

**Prerequisites:** Node.js (see the `engines` field in `package.json`), npm or Yarn, and a Supabase project.

1. Install the dependencies:

   ```bash
   yarn
   # or
   npm install
   ```

2. Copy `.env.example` to `.env` and fill in your Supabase project values:

   ```bash
   VITE_SUPABASE_URL=your_supabase_project_url
   VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

3. Start the app in development mode:

   ```bash
   npm run dev
   # or
   quasar dev
   ```

### Other scripts

```bash
npm run lint     # lint the source files
npm run format   # format files with Prettier
npm run build    # production build (output in dist/spa)
```

### Customize the configuration

See [Configuring quasar.config.js](https://v2.quasar.dev/quasar-cli-vite/quasar-config-js).

## License

This project is licensed under the [MIT License](LICENSE).
