# Elly — User Business Console (Unified Local Suite)

**Powered by ElectraWireless** — A unified Flutter application and local multi-service backend suite that integrates all core business intelligence and document generation features directly inside the Elly Console without external Render/Vercel redirects.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Local Service Port Map](#local-service-port-map)
3. [Prerequisites](#prerequisites)
4. [Quick Start (All Features Locally)](#quick-start-all-features-locally)
5. [Environment Variables (`.env`)](#environment-variables-env)
6. [Feature Modules](#feature-modules)
   - [1. Productivity & Work Intelligence (Feature 6)](#1-productivity--work-intelligence-feature-6)
   - [2. Market Research Assistant](#2-market-research-assistant)
   - [3. Universal Generator](#3-universal-generator)
   - [4. Business Console F1–F4 (Financial Center, Personal Finance, Investments, Revenue Tracking)](#4-business-console-f1f4-financial-center-personal-finance-investments-revenue-tracking)
7. [Running Services Individually](#running-services-individually)
8. [Running the Flutter App](#running-the-flutter-app)
9. [Project Structure](#project-structure)
10. [Troubleshooting](#troubleshooting)

---

## Architecture Overview

Previously, clicking workspace modules inside `Workspace` (`lib/screens/console/tabs/workspace_tab.dart`) redirected to external hosted URLs. Seven Flutter modules (**Financial Center**, **Personal Finance**, **Investments**, **Revenue Tracking**, **Market Research**, **Productivity**, and **Universal Generator**) and all local backend services are now merged into this single repository and wired to run locally:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     Elly Flutter App (lib/main.dart)                    │
│   Splash → Pathway → Sign In → Chat / Hub / Ecosystem / Business Console │
│                                                                         │
│   Workspace Tab (lib/screens/console/tabs/workspace_tab.dart)           │
│     ├── Financial Center    ──► lib/features/business_console/ (F1)     │
│     ├── Personal Finance    ──► lib/features/business_console/ (F2)     │
│     ├── Investments         ──► lib/features/business_console/ (F3)     │
│     ├── Revenue Tracking    ──► lib/features/business_console/ (F4)     │
│     ├── Productivity        ──► lib/features/productivity/              │
│     ├── Market Research     ──► lib/features/market_research/           │
│     └── Universal Generator ──► lib/features/universal_generator/       │
└──────────────┬───────────────┬──────────────┬───────────────────┬───────┘
               │               │              │                   │
      http://localhost:8004  :8001          :8002               :8003
               │               │              │              + :5000 (Excel)
               ▼               ▼              ▼              + :3001 (PPTX)
┌────────────────────┐ ┌──────────────┐ ┌──────────────┐ ┌────────────────┐
│ Business Console   │ │ Productivity │ │ Market       │ │ Universal Gen  │
│ F1-F4 FastAPI      │ │ FastAPI      │ │ Research     │ │ FastAPI+Flask  │
│ (pf_data.db)       │ │ (pf_data.db) │ │ RAG + Groq   │ │ + Node Express │
└────────────────────┘ └──────────────┘ └──────────────┘ └────────────────┘
```

> **Codespaces & Android Support:** All Flutter API clients use `resolveBackendUrl(...)` (`lib/core/config/backend_url.dart`), automatically targeting `https://<codespace>-<port>.app.github.dev` in Codespaces Web, `10.0.2.2` on Android, and `localhost` elsewhere.

---

## Local Service Port Map

| Service | Tech Stack | Port | Entrypoint |
| :--- | :--- | :--- | :--- |
| **Business Console F1–F4** | FastAPI + SQLite (`pf_data.db`) + Prophet + Groq | `8004` | `Features/Business-Console-F1-F4_UBC/backend/main.py` |
| **Productivity & Work Intelligence** | FastAPI + SQLite (`pf_data.db`) | `8001` | `Features/Productivity-and-Work-Intelligence_UBC/backend/main.py` |
| **Market Research Assistant** | FastAPI + Groq + FAISS + Tavily | `8002` | `Features/Market-Research-Assistant_UBC/server.py` |
| **Universal Generator (Core)** | FastAPI + SQLite (`Universal_Gen.db`) | `8003` | `Features/Universal-Generator_UBC/f3/backend/UG_main.py` |
| **Universal Generator (Excel)** | Flask + PyMuPDF + pdfplumber + OpenPyXL | `5000` | `Features/Universal-Generator_UBC/f3/backend/excel_Gen/app.py` |
| **Universal Generator (PPTX)** | Node.js + Express + PptxGenJS | `3001` | `Features/Universal-Generator_UBC/f3/backend/powerpoint_Gen/server.js` |

---

## Prerequisites

- **Flutter SDK** (`>= 3.13` Dart SDK): [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Python 3.10+** (recommended 3.10–3.12 for ML/forecasting wheels): [Download Python](https://www.python.org/downloads/)
- **Node.js 18+** (required for Universal Generator PowerPoint `.pptx` generation): [Download Node.js](https://nodejs.org/)
- **Optional (for Universal Generator PPTX/PDF export & local summarization):**
  - **LibreOffice** (`soffice`) for converting `.docx` / `.pptx` files to `.pdf`: [Download LibreOffice](https://www.libreoffice.org/download/)
  - **Ollama** with `llama3.2` (`ollama serve` and `ollama pull llama3.2`) for local pitch-deck summarization fallback.

---

## Quick Start (All Features Locally)

### 1. Clone / Open the Repository Root

```powershell
cd c:\Ew\UBC-Test
```

### 2. Set Up Python Virtual Environment & Install Unified Dependencies

**Windows (PowerShell):**
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install --upgrade pip
pip install -r requirements.txt
```

**macOS / Linux:**
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

### 3. Install Node.js Dependencies (Universal Generator PowerPoint Service)

```powershell
cd Features\Universal-Generator_UBC\f3\backend\powerpoint_Gen
npm install
cd ..\..\..\..\..
```

### 4. Configure API Keys (`.env`)

Copy `.env.example` to `.env` in the repository root and add your keys:

```powershell
Copy-Item .env.example .env
```

All Python backends use `python-dotenv`, which walks upward to load the root `.env` automatically.

### 5. Install Flutter Dependencies

```powershell
flutter pub get
```

### 6. Start All Backends with One Command

From the repository root (with `.venv` activated):

```powershell
python start_backends.py
```

This launches Business Console F1–F4 (`8004`), Productivity (`8001`), Market Research (`8002`), Universal Generator Core (`8003`), Universal Generator Excel (`5000`), and Universal Generator PPTX (`3001`).

> You can also run a subset of backends with `--only`, for example:
> `python start_backends.py --only finance productivity market`

### 7. Launch the Flutter App

In a second terminal from the repository root:

```powershell
# Desktop (Windows)
flutter run -d windows
# Web (Chrome locally):
flutter run -d chrome
# GitHub Codespaces (Web Server preview on port 8080):
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
# or on connected device / emulator:
flutter run
```

> **GitHub Codespaces:** `start_backends.py` automatically uses `.venv` if present. When using the Codespaces browser URL (`https://<codespace>-8080.app.github.dev`), pass `--public-ports` (`python start_backends.py --public-ports`) so cross-origin API requests from the Web UI to ports `8004`, `8001`, `8002`, `8003`, `5000`, and `3001` are not blocked by GitHub's private-port auth proxy.

Open **ELLY Hub → User Business Console → Workspace** and tap **Financial Center**, **Personal Finance**, **Investments**, **Revenue Tracking**, **Productivity**, **Market Research**, or **Universal Generator** to use each integrated local module.

---

## Environment Variables (`.env`)

See [`.env.example`](.env.example) for the full template:

| Variable | Used By | Where to Get It |
| :--- | :--- | :--- |
| `GROQ_API_KEY` | Productivity Insights/Chat + Market Research Agent | https://console.groq.com/ |
| `TAVILY_API_KEY` | Market Research live web search (`web_search=true`) | https://www.tavily.com/ |
| `GENAI_KEY` | Universal Generator Business Model & Plan (`chatbox_v1.py`) | https://aistudio.google.com/apikey |
| `AXI_KEY` | Universal Generator optional xAI Grok model | https://x.ai/api |
| `OPENROUTER_API_KEY` | Universal Generator Excel AI extraction (Primary) | https://openrouter.ai/ |
| `GEMINI_API_KEY` | Universal Generator Excel AI extraction (Fallback) | https://aistudio.google.com/apikey |
| `OLLAMA_URL` | Optional local Ollama server (default `http://localhost:11434`) | https://ollama.com/ |
| `OLLAMA_MODEL` | Optional Ollama model for PPTX summarizer (default `llama3.2`) | — |
| `DATABASE_URL` | Optional DB override for Productivity (default `sqlite:///./pf_data.db`) | — |

---

## Feature Modules

### 1. Productivity & Work Intelligence (Feature 6)

- **Flutter UI:** `lib/features/productivity/` (`ProductivityEntry`, `ProductivityPageScreen`)
- **Backend:** `Features/Productivity-and-Work-Intelligence_UBC/backend/` (`main.py`, `productivity.py`, `database.py`, `models.py`)
- **Capabilities:**
  - Today timeline view, Projects & Tasks CRUD with daily/weekly recurrence and reminders
  - Weekly productivity stats, trend charts, and category breakdowns
  - AI Work Insights, wellbeing notifications, productivity goals, and **Ask Elly** coaching chat
  - Demo workload seeder (`POST /productivity/load-demo`)
- **API Endpoint Base:** `http://localhost:8001` (`/productivity/...`, `/health`)

### 2. Market Research Assistant

- **Flutter UI:** `lib/features/market_research/` (`MarketResearchEntry`, `MarketResearchScreen`)
- **Backend:** `Features/Market-Research-Assistant_UBC/` (`server.py`, `agent.py`, `tools.py`, `Embedding_jackson.py`)
- **Capabilities:**
  - Conversational AI market research assistant with markdown rendering and suggested prompts
  - Internal RAG knowledge base search (`faiss-cpu`, `sentence-transformers`, `rank_bm25`)
  - Optional live web search toggle via Tavily
  - Interactive Google Trends chart parsing (`fl_chart`)
  - Supplier discovery and financial estimation tools
- **API Endpoint Base:** `http://localhost:8002` (`/api/health`, `/api/market-research`)

### 3. Universal Generator

- **Flutter UI:** `lib/features/universal_generator/` (`UniversalGeneratorEntry`, `MyHomePage`, `IdeaPage`, `InvoiceHomePage`, `InvoiceCreationPage`, `TemplateCreationPage`, `PresentationPage`, `ExcelHomePage`)
- **Backends:** `Features/Universal-Generator_UBC/f3/backend/`
  - **Core API (`UG_main.py`, port `8003`):** Idea workspaces, AI Business Model Canvas & Business Plan `.docx`/`.pdf` generation, Invoice & Invoice Template management with validation and PDF export, PowerPoint pitch deck orchestration, and `/files` & `/documents` serving.
  - **Excel Generator (`excel_Gen/app.py`, port `5000`):** Multi-PDF upload, text/table extraction (`PyMuPDF` + `pdfplumber`), AI data mapping into `.xlsx`/`.xlsm` templates, and `.xlsx` download.
  - **PowerPoint Generator (`powerpoint_Gen/server.js`, port `3001`):** Converts Business Model Canvas `.docx` into styled `.pptx` pitch decks (`ocean` and `creative` themes).
- **Note on PDF Export:** `UG_main.py` and `Activate_Gen.py` invoke LibreOffice (`soffice --headless --convert-to pdf`) to convert generated `.docx` and `.pptx` files to `.pdf` for the in-app PDF viewer. Ensure LibreOffice is installed if generating new Business Models, Business Plans, or PowerPoint PDFs.

### 4. Business Console F1–F4 (Financial Center, Personal Finance, Investments, Revenue Tracking)

- **Flutter UI:** `lib/features/business_console/` (`FinancialCenterEntry`, `PersonalFinanceEntry`, `InvestmentsEntry`, `RevenueTrackingEntry`)
- **Backend:** `Features/Business-Console-F1-F4_UBC/backend/` (`main.py`, `models.py`, `database.py`, `investments.py`, `Feature1..4`)
- **API Endpoint Base:** `http://localhost:8004` (`/health`, `/sample-data`, `/forecast/...`, `/pf/...`, `/investments/...`, `/revenue/...`)

---

## Running Services Individually

If you prefer running each backend in its own terminal (with `.venv` activated):

```powershell
# Terminal 1 — Business Console F1-F4 (Port 8004)
cd Features\Business-Console-F1-F4_UBC\backend
python main.py

# Terminal 2 — Productivity & Work Intelligence (Port 8001)
cd Features\Productivity-and-Work-Intelligence_UBC\backend
uvicorn main:app --host 0.0.0.0 --port 8001 --reload

# Terminal 3 — Market Research Assistant (Port 8002)
cd Features\Market-Research-Assistant_UBC
python server.py

# Terminal 4 — Universal Generator Core (Port 8003)
cd Features\Universal-Generator_UBC\f3\backend
python UG_main.py

# Terminal 5 — Universal Generator Excel (Port 5000)
cd Features\Universal-Generator_UBC\f3\backend
python excel_Gen\app.py

# Terminal 6 — Universal Generator PowerPoint (Port 3001)
cd Features\Universal-Generator_UBC\f3\backend\powerpoint_Gen
node server.js
```

---

## Running the Flutter App

```powershell
# Desktop (Windows)
flutter run -d windows

# Web (Chrome)
flutter run -d chrome

# Android Emulator (uses 10.0.2.2 automatically)
flutter run

# Static analysis & tests
flutter analyze
flutter test
```

---

## Project Structure

```text
UBC-Test/
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/elly_data.dart            # Workspace module definitions (local feature routes)
│   │   └── theme/
│   ├── screens/
│   │   ├── console/tabs/workspace_tab.dart     # Launches integrated local feature modules
│   │   └── ...
│   ├── widgets/
│   └── features/
│       ├── business_console/                   # Integrated F1-F4 UI (Financial Center, Personal Finance, Investments, Revenue)
│       ├── market_research/                    # Integrated Market Research Assistant UI
│       ├── productivity/                       # Integrated Productivity & Work Intelligence UI
│       └── universal_generator/                # Integrated Universal Generator UI
├── Features/
│   ├── Business-Console-F1-F4_UBC/             # Python FastAPI + SQLite + Prophet + Groq backend (8004)
│   ├── Market-Research-Assistant_UBC/          # Python FastAPI + RAG + Agent backend (8002)
│   ├── Productivity-and-Work-Intelligence_UBC/ # Python FastAPI + SQLite + Groq backend (8001)
│   └── Universal-Generator_UBC/                # FastAPI (8003) + Flask Excel (5000) + Node PPTX (3001)
├── start_backends.py                           # Unified local backend launcher
├── requirements.txt                            # Unified Python dependencies for all backends
├── .env.example                                # Combined environment variable template
├── pubspec.yaml                                # Unified Flutter dependencies
└── README.md
```

---

## Troubleshooting

- **Port already in use (`8004`, `8001`, `8002`, `8003`, `5000`, `3001`):**
  Stop any leftover standalone feature servers from earlier runs, or override ports via `BUSINESS_CONSOLE_PORT`, `PRODUCTIVITY_PORT`, `MARKET_RESEARCH_PORT`, `UNIVERSAL_GEN_PORT`, `EXCEL_GEN_PORT`, and `PORT` (for `server.js`).
- **Python package build errors on Python 3.13 (e.g., `torch`, `prophet`, `darts`, `chromadb`):**
  If a heavy ML package lacks a wheel for your Python version on Windows, use a **Python 3.11 or 3.12** virtual environment (`py -3.11 -m venv .venv` or `py -3.12 -m venv .venv`) before running `pip install -r requirements.txt`.
- **Universal Generator PowerPoint generation fails:**
  Verify `npm install` was run inside `Features/Universal-Generator_UBC/f3/backend/powerpoint_Gen`, `node server.js` is running on port `3001`, and LibreOffice (`soffice`) is installed on your PATH or at `C:\Program Files\LibreOffice\program\soffice.exe`.
- **Productivity or Market Research AI replies fail:**
  Ensure `GROQ_API_KEY` (and `TAVILY_API_KEY` for Market Research web search) is set in `.env`.
