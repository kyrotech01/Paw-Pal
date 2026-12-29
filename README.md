# Paw & Pal

The repository contains three independent applications.

| Folder | Application |
| --- | --- |
| `.` | Public Next.js website |
| `admin-workspace` | Standalone Next.js admin workspace |
| `app` | Flutter mobile app |

## Local website and admin

From the repository root, run `npm ci` and `npm run dev` for the website on port 3000.

In a second terminal, run `cd admin-workspace`, then `npm ci` and `npm run dev -- -p 3001` for the admin workspace on port 3001.

Both projects use `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` in their own `.env.local` files. Environment files are excluded from Git.

## Vercel

Import the repository as two Vercel projects. Use the repository root for the public website and `admin-workspace` as the root directory for the admin project. Set the two environment variables in each project.

The Flutter project remains in `app` and is built separately.
