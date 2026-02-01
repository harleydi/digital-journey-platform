# Digital Journey Platform
## Fortune Society Digital Equity Program

### Mission
A gamified learning management system designed to increase engagement and retention in digital literacy programs for justice-impacted individuals.

### Problem Statement
- Low class retention after laptop distribution
- Manual paper-based attendance tracking
- Difficulty measuring program impact
- Need for career-ready skill development

### Solution
A web platform that:
- Tracks participant progress with gamification
- Implements multi-criteria laptop eligibility
- Builds professional portfolios
- Provides real-time analytics for staff

---

## Tech Stack

**Frontend:**
- React 18 + Vite
- TypeScript
- TailwindCSS
- React Router
- React Query

**Backend:**
- Supabase (PostgreSQL + Auth + Storage + Real-time)
- Node.js + Express (optional lightweight API)

**Deployment:**
- Frontend: Vercel
- Database: Supabase Cloud
- Backend: Railway/Render

**Future AI:**
- OpenAI API (chatbot assistant)

---

## Features

### Participant Portal
- Personal dashboard with progress tracking
- Leaderboard with real-time rankings
- Class catalog and registration
- Digital portfolio builder
- Laptop application system
- Achievement badges
- QR code & manual check-in

### Admin Portal
- Digital attendance taking
- Class management
- User management
- Laptop application review
- Analytics dashboard
- Assessment creation

---

## Project Timeline (8 Weeks)

- **Week 1:** Foundation & Auth
- **Week 2:** Core Participant Features
- **Week 3:** Attendance & Class Management
- **Week 4:** Achievements & Laptop Applications
- **Week 5:** Portfolio Builder
- **Week 6:** Admin Portal Deep Dive
- **Week 7:** Class Requests & Refinements
- **Week 8:** AI Feature + Testing + Deployment

---

## Getting Started

### Prerequisites
- Node.js 18+
- npm or yarn
- Supabase account
- Git

### Installation

```bash
# Clone repository
git clone <repo-url>
cd digital-journey-platform

# Install frontend dependencies
cd frontend
npm install

# Copy environment variables
cp .env.example .env
# Edit .env with your Supabase credentials

# Run development server
npm run dev
```

### Environment Variables

```env
VITE_SUPABASE_URL=your-supabase-project-url
VITE_SUPABASE_ANON_KEY=your-supabase-anon-key
```

---

## Project Structure

```
digital-journey-platform/
├── frontend/               # React application
│   ├── src/
│   │   ├── components/    # Reusable components
│   │   ├── pages/         # Page components
│   │   ├── hooks/         # Custom React hooks
│   │   ├── services/      # API calls
│   │   ├── utils/         # Helper functions
│   │   └── types/         # TypeScript types
│   └── public/            # Static assets
├── backend/               # Optional Node.js API
├── supabase/             # Database migrations
└── docs/                 # Documentation
```

---

## Development Guidelines

### Code Style
- Use TypeScript for type safety
- Follow React best practices
- Use functional components with hooks
- Keep components small and focused

### Git Workflow
- Create feature branches from `main`
- Use descriptive commit messages
- Submit PRs for review

### Testing
- Write unit tests for utilities
- Test user flows manually
- Cross-browser testing before deployment

---

## Deployment

### Frontend (Vercel)
```bash
# Connect GitHub repo to Vercel
# Auto-deploys on push to main
```

### Database (Supabase)
- Automatic backups
- Point-in-time recovery
- Edge functions for complex logic

---

## Support & Maintenance

**Primary Developer:** [Your Name]
**Support:** Twice monthly after internship
**Emergency Contact:** [Your Email]

---

## License

Proprietary - The Fortune Society

---

## Acknowledgments

Built to support The Fortune Society's mission: "Building People, Not Prisons"
