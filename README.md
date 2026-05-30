# 🏫 SP Play School — Activity Tracker

A production-ready school activity tracker powered by **Groq AI** (LLaMA 3.3 70B) and **PostgreSQL**.  
Teachers log student moments, AI enhances notes, and principals generate reports — all in a playful, child-friendly interface.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| **📝 Log Moment** | Teachers log activities with text + image. AI enhances notes into portfolio-worthy observations. |
| **🔍 Search & Analytics** | Filter by kid, class, or month. View live stats and bar charts. |
| **👤 Profile** | Teacher: see your class, kids, moment counts. Click a kid → full history + AI portfolio. |
| **📊 Analytics** | Principal-only dashboard with leaderboards, reports, and activity feed. |
| **🤖 AI Features** | Enhance notes · Weekly reports · Activity suggestions · Student portfolios |

---

## 📋 Prerequisites

- **Node.js** 18+  
- **PostgreSQL** 14+  
- **Groq API Key** — [Get one free at console.groq.com](https://console.groq.com)

---

## 🚀 Setup

### 1. Clone & Install

```bash
cd sp-playschool
npm install
```

### 2. Create the Database

```bash
# Create the database
createdb sp_playschool

# Or via psql:
psql -U postgres -c "CREATE DATABASE sp_playschool;"
```

### 3. Run the Schema

```bash
psql -U postgres -d sp_playschool -f schema.sql

# Or use the npm script:
npm run setup-db
```

This creates all tables and seeds:
- 10 staff (9 teachers + 1 principal)
- 135 students across 9 classes (Standards 1–3, Divisions A–C)
- 25 sample activity moments

### 4. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` with your credentials:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=yourpassword
DB_NAME=sp_playschool
GROQ_API_KEY=gsk_your_actual_key_here
PORT=3001
```

### 5. Start the Server

```bash
# Development (with auto-reload):
npm run dev

# Production:
npm start
```

The API server starts at **http://localhost:3001**.

### 6. Open the App

Open `index.html` in your browser, or serve it:

```bash
# Simple static server (Python):
python -m http.server 8000

# Then visit http://localhost:8000
```

---

## 🗄️ Database Schema

| Table | Purpose |
|-------|---------|
| `sp_school_config` | School metadata |
| `sp_staff` | Teachers and principal |
| `sp_students` | All 135 students |
| `sp_moments` | Activity logs with AI enhancements |
| `sp_reports` | Saved AI-generated reports |

---

## 🔌 API Endpoints

### Students
| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/students?standard=&division=` | List students (filterable) |
| GET | `/api/students/:id/moments` | Student's moment history |

### Moments
| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/moments?standard=&division=&month=&name=` | Search moments |
| POST | `/api/moments` | Log a new moment |

### Staff & Analytics
| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/staff` | All staff members |
| GET | `/api/analytics/summary` | Dashboard statistics |

### AI (Groq LLaMA 3.3 70B)
| Method | Route | Description |
|--------|-------|-------------|
| POST | `/api/ai/enhance` | Enhance a raw activity note |
| POST | `/api/ai/weekly-report` | Generate weekly newsletter |
| POST | `/api/ai/suggest-activities` | Get 3 activity suggestions |
| POST | `/api/ai/student-portfolio` | Generate student portfolio summary |

### Reports
| Method | Route | Description |
|--------|-------|-------------|
| GET | `/api/reports` | List saved reports |
| POST | `/api/reports` | Save a report |

---

## 🎨 Tech Stack

- **Frontend**: React 18 (CDN) + Vanilla CSS — single-file `index.html`
- **Backend**: Express.js + node-postgres
- **Database**: PostgreSQL
- **AI**: Groq API (LLaMA 3.3 70B Versatile)
- **Font**: [Nunito](https://fonts.google.com/specimen/Nunito) from Google Fonts

---

## 📁 Project Structure

```
sp-playschool/
├── index.html       # Complete React frontend (single file)
├── server.js        # Express API server
├── schema.sql       # PostgreSQL schema + seed data
├── package.json     # Dependencies & scripts
├── .env.example     # Environment variable template
└── README.md        # This file
```

---

## 🤝 Notes

- All AI features require a valid Groq API key. The app works without it — AI buttons will show friendly error messages.
- Image uploads are stored as base64 in PostgreSQL. For production, consider an object storage service.
- The frontend is a single HTML file with no build step. Just open it in a browser.

---

Made with 💛 for SP Play School
