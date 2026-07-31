# USDA Corn & Soy Export Dashboard

Web dashboard for U.S. weekly export sales (corn & soybeans) with WASDE overlay, destination tracking, and historical comparisons.

**Live URL (after deploy):** `https://<your-app-name>.streamlit.app`

## Features

- Weekly export sales and net sales (USDA ESR data)
- Season pace vs prior 4 years + 5-year average
- WASDE export forecast overlay and revision history
- Top export destinations and country drill-down
- Auto-updates every Thursday ~8:30 AM ET via GitHub Actions

## USDA API key (required)

USDA now requires a free API key for all FAS Open Data requests.

1. Go to [USDA FAS Open Data Portal](https://apps.fas.usda.gov/opendatawebV2/#/)
2. Open **API Keys** and generate a key
3. Set it as:
   - **Local:** `USDA_API_KEY` in a `.env` file (see `.env.example`)
   - **GitHub Actions:** `USDA_API_KEY` repository secret
   - **Streamlit Cloud:** add `USDA_API_KEY` in app secrets (only needed if app fetches live; backfill uses GitHub Actions)

## Quick start (local)

```powershell
cd usda-export-dashboard
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
# Edit .env and add your USDA_API_KEY
py scripts/backfill.py
streamlit run app/dashboard.py
```

Open http://localhost:8501

Without `DATABASE_URL`, data is stored in `data/usda_exports.db` (SQLite).

## Deploy to the web (Streamlit Cloud + Supabase)

### 1. Supabase (free database)

1. Create a project at [supabase.com](https://supabase.com)
2. Open **SQL Editor** and run [`sql/schema.sql`](sql/schema.sql)
3. Copy the **Database URI** from Project Settings → Database

### 2. GitHub

1. Push this repo to a **public** GitHub repository
2. Go to **Settings → Secrets → Actions** and add:
   - `DATABASE_URL` — Supabase PostgreSQL connection string
   - `USDA_API_KEY` — USDA FAS Open Data API key

### 3. Initial data load

1. GitHub → **Actions** → **Historical Backfill** → **Run workflow**
2. Wait ~5–10 minutes for ESR + WASDE history to load

### 4. Streamlit Community Cloud

1. Sign in at [share.streamlit.io](https://share.streamlit.io) with GitHub
2. **New app** → select repo, branch `main`, main file `app/dashboard.py`
3. **Advanced settings → Secrets:**

```toml
DATABASE_URL = "postgresql://postgres:YOUR_PASSWORD@db.YOUR_PROJECT.supabase.co:5432/postgres"
USDA_API_KEY = "your-usda-api-key"
```

4. Deploy — your public URL will be `https://<app-name>.streamlit.app`

### 5. Automated updates

These GitHub Actions workflows run automatically once secrets are configured:

| Workflow | Schedule |
|---|---|
| `weekly-esr.yml` | Thu 8:25–8:50 AM ET |
| `monthly-wasde.yml` | 13th of each month |
| `backfill.yml` | Manual (one-time) |

## Project structure

```
app/dashboard.py          Streamlit UI
src/esr_client.py         USDA Export Sales API
src/psd_client.py         USDA PSD / WASDE API
src/ingest.py             Data ingestion
src/poller.py             Release-day polling
src/transforms.py         Chart data prep
scripts/backfill.py       Historical load
.github/workflows/        Automated updates
```

## Data sources

- [USDA Export Sales (ESR)](https://apps.fas.usda.gov/esrqs/) — weekly, Thu 8:30 AM ET
- [USDA PSD / WASDE](https://apps.fas.usda.gov/psdonline/) — monthly export forecasts
- Corn ESR code: `401` · Soy ESR code: `801`
- Corn PSD code: `0440000` · Soy PSD code: `2222000`

## Notes for investors

- **Net sales** is often the most market-moving release-day number
- **ESR covers ~40%** of U.S. exports; compare pace direction vs WASDE, not absolute levels
- **Unknown destination** spikes often precede attribution to major buyers
