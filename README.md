# SCS Asset — Employee Management System

A production-ready Rails 8 EMS with Tailwind CSS, Hotwire, Devise, Pundit, Sidekiq, PaperTrail, and a JSON API.

## Features

- **Attendance** — daily check-in/out, late/early tracking, manager overrides, report.
- **Leave management** — request workflow, balances, holidays.
- **Timesheets** — daily/weekly logs, project & task linking, approval workflow.
- **Employees & departments** — CRUD, roles (Admin / Manager / Employee).
- **Projects** — membership, status, attachments (Active Storage).
- **Kanban tasks** — drag-and-drop board (Sortable.js + Stimulus), comments, mentions, attachments.
- **Effort tracking** — work sessions, estimated vs actual hours, burndown.
- **Analytics dashboard** — personal & team summary, 30-day attendance trend.
- **Notifications** — in-app + email via ActionMailer + Sidekiq.
- **Audit logs** — PaperTrail for change history.
- **Global search & filters** — across employees, projects, tasks (Ransack).
- **JSON API** — token authentication, namespaced under `/api/v1`.
- **Authorization** — Pundit policies per resource.

## Stack

| Concern             | Choice                                              |
|---------------------|------------------------------------------------------|
| Framework           | Rails 8.0                                            |
| Database            | PostgreSQL 16                                        |
| Front-end           | Tailwind CSS 3, Hotwire (Turbo + Stimulus), Sortable |
| Auth                | Devise + Pundit                                      |
| Background          | Sidekiq + Redis 7                                    |
| Files               | Active Storage (local + S3 via ENV)                  |
| Auditing            | PaperTrail                                           |
| Search/Pagination   | Ransack, Pagy                                        |
| Deployment          | Docker + Procfile + Kamal                            |

## Local setup (without Docker)

```bash
bundle install
cp .env.example .env
bin/rails db:create db:migrate db:seed
bin/dev   # runs Rails + Tailwind watch + Sidekiq (via Procfile.dev)
```

Open <http://localhost:3000> and sign in:

| Role     | Email                  | Password      |
|----------|------------------------|---------------|
| Admin    | admin@example.com      | password123   |
| Manager  | manager@example.com    | password123   |
| Employee | employee1@example.com  | password123   |

## Local setup (Docker)

```bash
docker compose build
docker compose run --rm app bin/rails db:prepare db:seed
docker compose up
```

Access:
- Web: http://localhost:3000
- Sidekiq UI: http://localhost:3000/sidekiq (admin only)

## Environment variables

See `.env.example`. Key variables:

- `DATABASE_*`, `REDIS_URL`, `RAILS_MASTER_KEY`
- `MAILER_FROM` and SMTP settings (set up via `rails credentials:edit` in production)
- S3: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `AWS_BUCKET`
- `SIDEKIQ_USER`, `SIDEKIQ_PASSWORD` (production Sidekiq UI)

## Production deployment

1. Build image: `docker build -t scs_asset .`
2. Set `RAILS_MASTER_KEY` from `config/master.key`
3. Provide ENV from `.env.example` (Postgres, Redis, mailer, S3)
4. Run migrations: `bin/rails db:migrate`
5. Boot via Procfile (Heroku, Render, Fly, ECS, Kubernetes, etc.) — `web`, `worker`, `release`.

### Scheduling background jobs

Use Sidekiq Cron or your platform scheduler:
- `DailyAttendanceReminderJob` — runs every weekday at 09:30
- `TaskDeadlineReminderJob` — runs daily at 09:00

## API

```bash
# Login
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@example.com","password":"password123"}'

# Use the token
curl http://localhost:3000/api/v1/projects \
  -H 'Authorization: Bearer YOUR_TOKEN'
```

## Project structure

```
app/
  controllers/   # Web + api/v1
  models/        # Domain models with associations & validations
  policies/      # Pundit
  views/         # Tailwind + ERB
  javascript/    # Stimulus controllers (kanban, flash, timer, dropdown)
  jobs/          # Sidekiq jobs
  mailers/       # ActionMailer
config/          # Rails config, routes, initializers
db/migrate/      # Schema
```

## Conventions

- Thin controllers, fat-but-clean models, service objects where they help.
- Authorization via Pundit policies in `app/policies`.
- Audit history via `has_paper_trail` on key models.
- Pagination through Pagy (`pagy_nav`).
- Avoid N+1 with explicit `includes`.

## License

Proprietary — © your company.
