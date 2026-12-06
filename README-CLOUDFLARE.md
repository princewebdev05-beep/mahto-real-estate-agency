# Mahto Real Estate Agency on Cloudflare Pages + Neon

## Runtime
- Static site hosted on Cloudflare Pages.
- Pages Functions under `functions/api/` expose `/api/enquiries`, `/api/properties`, `/api/property`, `/api/listing-image`, `/api/auth/[action]`, `/api/admin/listings`, `/api/admin/enquiries`, `/api/admin/images`, `/api/admin/users`, and `/api/admin/properties`.
- PostgreSQL is hosted by Neon. Configure `DATABASE_URL` in Cloudflare Pages production and preview environment variables using the Neon pooled connection string. Never commit it.
- Optional secrets for email: `RESEND_API_KEY` and `ENQUIRY_FROM_EMAIL`; recipient `ENQUIRY_NOTIFICATION_TO` may be set to the agency inbox.
- Secret `ADMIN_API_TOKEN` protects admin listing operations.

## Deploy
Git-connected Pages build settings: build command `npm install`, output directory `.`, root directory `/`. Set `DATABASE_URL` in Cloudflare Pages environment variables to the Neon pooled connection string. For a manual deploy, run `npm install` then `npm run deploy`.

## Admin API
- **Dashboard API (`/api/admin/listings`)**: used by the visual admin dashboard at `/admin` (`admin.html` + `admin.js`) with session cookies (or `Authorization: Bearer <ADMIN_API_TOKEN>`). Supports `GET`, `POST`, `PATCH` (`approve`, `pause`, `featured`, and field updates), and `DELETE` (archive).
- **Token automation API (`/api/admin/properties`)**: uses `Authorization: Bearer <ADMIN_API_TOKEN>`. Create with POST fields `slug`, `title`, `property_type`, and `listing_source`. New listings remain inactive and unapproved. PATCH supports `approve`, `pause`, `archive`, and `sold`. Edits automatically unpublish until approved again. DELETE archives.

## Safety
No sample listings are inserted. Public APIs return only active, approved, non-archived properties. Enquiries validate fields and consent and are stored in Neon. Notification delivery requires a Resend key and verified sender.


## Admin sign-in (brokers, owners, admin)

Open `/admin`. Roles: **admin** (all listings, approve/publish, enquiries, team), **broker** and **owner** (own listings only; each save waits for admin approval).

Cloudflare Pages secrets (Settings > Variables and Secrets, Production):

| Name | Purpose |
| --- | --- |
| `ADMIN_EMAIL` | Primary admin email |
| `ADMIN_PASSWORD` | Primary admin password (never committed) |
| `SESSION_SECRET` | Long random string that signs the session cookie |
| `DATABASE_URL` | Neon connection string (already used) |

The `users` table and `properties.owner_user_id` column are created automatically on first use.


## Environment template
Copy `.env.example` into the Cloudflare Pages environment settings manually. It documents variable names only; do not commit secrets. The legacy Vercel `api/` handlers have been removed so Cloudflare Pages Functions under `functions/` are the single source of truth.
