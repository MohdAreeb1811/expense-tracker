# SpendWise – Smart Expense & Budget Tracker

[![CI](https://github.com/MohdAreeb1811/expense-tracker/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/MohdAreeb1811/expense-tracker/actions/workflows/ci.yml)
[Live demo](https://spendwise-ddl8.onrender.com) · [Docker Hub](https://hub.docker.com/r/mohdareeb1811/spendwise) · [Health check](https://spendwise-ddl8.onrender.com/health)

SpendWise tracks expenses in rupees and shows how much of each monthly category budget remains. The dashboard combines a six-month spending trend, a category breakdown and the five most recent expenses.

## Try it

Open the live demo and register a test account. The first request may take a little longer if the free Render service has been idle. Use sample data for the demo.

1. Set a Food budget of ₹2,000 for the current month.
2. Add a ₹500 Food expense dated today. With no other Food expenses, ₹1,500 remains.
3. Edit the expense to ₹750. The remaining budget should drop to ₹1,250.
4. Delete the expense. The full ₹2,000 budget should be available again.

## Features

- Record the amount, category, date, description and payment method for each expense.
- Filter expenses by category or date range and browse results by page.
- Set monthly budgets by category and compare actual spending with each limit.
- Review monthly totals, remaining budget and transaction count on the dashboard.

## How the app works

Express routes pass requests to controllers, which use Mongoose models to read and write MongoDB data. MongoDB aggregation pipelines calculate spending totals. EJS renders the pages, Bootstrap and custom CSS style them, and Chart.js plots the results.

The app hashes passwords with bcryptjs and stores sessions in MongoDB using express-session and connect-mongo. Authentication middleware protects the dashboard, expenses and budgets. The app validates login, registration and expense inputs and rate-limits requests to `/auth`.

## Run locally

Clone the repository and choose **one** of the two options below. Both use port 3000 by default.

```sh
git clone https://github.com/MohdAreeb1811/expense-tracker.git
cd expense-tracker
```

Create a file named `.env` in the repository root. Replace the placeholder with a fresh random secret. Keep this file out of Git and use separate credentials for deployment.

```dotenv
NODE_ENV=development
PORT=3000
MONGODB_URI=mongodb://127.0.0.1:27017/spendwise
SESSION_SECRET=replace_with_a_random_secret
```

If Node.js is installed, generate a secret locally with this command and copy the output into `SESSION_SECRET`.

```sh
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

### Option A – Docker Compose

Start Docker Desktop or Docker Engine with Compose. The Compose file expects an external volume named `spendwise-data`. Create it before the first run.

```sh
docker volume create spendwise-data
docker compose up --build -d
docker compose logs --tail 30 app
```

Compose starts the app and MongoDB together. It overrides `MONGODB_URI` with `mongodb://mongo:27017/spendwise`, where `mongo` is the database service name. The volume keeps database records across container replacements. This database is separate from a MongoDB installation on your computer.

Use `docker compose stop` to stop both services and `docker compose start` to resume them. After editing the source, run `docker compose up --build -d` again to rebuild the app.

### Option B – Node.js and local MongoDB

Install Node.js 22 and start MongoDB locally on port 27017. From the repository root, run the following commands.

```sh
npm ci
npm start
```

For automatic restarts during development, use `npm run dev` in place of `npm start`.

### Verify the setup

Open [the local app](http://localhost:3000) and [the local health endpoint](http://localhost:3000/health). The server starts after Mongoose connects. The health endpoint reports the current connection state.

| Response | Meaning |
| --- | --- |
| HTTP 200 · `{"status":"healthy"}` | Mongoose reports an active connection. |
| HTTP 503 · `{"status":"unhealthy"}` | The running app has lost its database connection or is reconnecting. |

## CI and deployment

GitHub Actions runs on pull requests targeting `main`, pushes to `main` and manual triggers. It installs dependencies with `npm ci` and runs `node --check app.js` on Node.js 20 and 22. This checks syntax only. Registration, login, session persistence, expense changes and budget calculations were tested manually on the deployed app.

Render is configured to deploy from `main` after CI checks pass. It builds the repository's Dockerfile and runs the app as the non-root `node` user. The live service uses MongoDB Atlas and the `/health` endpoint. Docker Hub stores separately published images, including `mohdareeb1811/spendwise:4.0`.

For a separate deployment, set `NODE_ENV=production`, provide a new `SESSION_SECRET` and set `MONGODB_URI` to the Atlas connection string for the `spendwise` database. Use the hosting service's assigned port and add its outbound IP ranges to the Atlas IP access list.

## Repository guide

| Path | Purpose |
| --- | --- |
| [app.js](app.js) | Express setup, sessions, health check, error handling and startup |
| [routes/](routes/) | Authentication, budget, dashboard and expense routes |
| [middleware/auth.js](middleware/auth.js) | Access checks for signed-in users and guests |
| [controllers/](controllers/) | Request handling and spending calculations |
| [models/](models/) | Mongoose models for users, expenses and budgets |
| [views/](views/) | EJS pages, shared partials and error pages |
| [public/css/style.css](public/css/style.css) | Custom styles |
| [Dockerfile](Dockerfile) | Node.js 22 Alpine image with production dependencies |
| [docker-compose.yml](docker-compose.yml) | App and MongoDB services with persistent storage |
| [.github/workflows/ci.yml](.github/workflows/ci.yml) | GitHub Actions workflow |
