# Digital Journey Platform - Setup Guide

## Fortune Society Branding

### Color Palette (Extracted from Website)

```css
/* Primary Colors */
--fortune-navy: #1e4a7a;        /* Main brand color - headers, primary buttons */
--fortune-blue: #2b6ba8;        /* Secondary blue - links, accents */
--fortune-blue-light: #4a90c8;  /* Light blue - hover states */

/* Action Colors */
--fortune-green: #7bc143;       /* Success, donate button, achievements */

/* Neutrals */
--fortune-gray: #9b9b9b;        /* Text, borders */
--fortune-gray-light: #e8e8e8;  /* Backgrounds, cards */
--fortune-dark: #333333;        /* Body text */
--white: #ffffff;
```

### Typography
- **Headings:** Use a bold, clean sans-serif (similar to site)
- **Body:** Clean, readable sans-serif
- **Tagline style:** "Building People, Not Prisons" - incorporate this philosophy

---

## Project Structure

```
digital-journey-platform/
├── frontend/
│   ├── public/
│   │   ├── fortune-logo.svg          # Logo from website
│   │   └── favicon.ico
│   ├── src/
│   │   ├── components/
│   │   │   ├── common/               # Reusable UI components
│   │   │   │   ├── Button.tsx
│   │   │   │   ├── Card.tsx
│   │   │   │   ├── Modal.tsx
│   │   │   │   ├── Badge.tsx
│   │   │   │   ├── Input.tsx
│   │   │   │   ├── ProgressBar.tsx
│   │   │   │   └── LoadingSpinner.tsx
│   │   │   ├── layout/               # Layout components
│   │   │   │   ├── Header.tsx
│   │   │   │   ├── Sidebar.tsx
│   │   │   │   ├── Footer.tsx
│   │   │   │   └── Layout.tsx
│   │   │   ├── participant/          # Participant-specific components
│   │   │   │   ├── DashboardStats.tsx
│   │   │   │   ├── LaptopEligibility.tsx
│   │   │   │   ├── AchievementCard.tsx
│   │   │   │   ├── LeaderboardTable.tsx
│   │   │   │   ├── ClassCard.tsx
│   │   │   │   ├── PortfolioItem.tsx
│   │   │   │   └── QRScanner.tsx
│   │   │   └── admin/                # Admin-specific components
│   │   │       ├── AttendanceTable.tsx
│   │   │       ├── UserManagement.tsx
│   │   │       ├── ClassForm.tsx
│   │   │       ├── AnalyticsChart.tsx
│   │   │       └── LaptopApplicationReview.tsx
│   │   ├── pages/
│   │   │   ├── auth/
│   │   │   │   ├── Login.tsx
│   │   │   │   ├── Signup.tsx
│   │   │   │   └── ForgotPassword.tsx
│   │   │   ├── participant/
│   │   │   │   ├── Dashboard.tsx
│   │   │   │   ├── Leaderboard.tsx
│   │   │   │   ├── Classes.tsx
│   │   │   │   ├── ClassDetails.tsx
│   │   │   │   ├── Portfolio.tsx
│   │   │   │   ├── LaptopApplication.tsx
│   │   │   │   ├── Profile.tsx
│   │   │   │   └── Achievements.tsx
│   │   │   ├── admin/
│   │   │   │   ├── Dashboard.tsx
│   │   │   │   ├── TakeAttendance.tsx
│   │   │   │   ├── ManageClasses.tsx
│   │   │   │   ├── ManageUsers.tsx
│   │   │   │   ├── ReviewLaptops.tsx
│   │   │   │   ├── Analytics.tsx
│   │   │   │   └── ClassRequests.tsx
│   │   │   └── Landing.tsx
│   │   ├── hooks/                    # Custom React hooks
│   │   │   ├── useAuth.ts
│   │   │   ├── useUser.ts
│   │   │   ├── useClasses.ts
│   │   │   ├── useAttendance.ts
│   │   │   ├── useLeaderboard.ts
│   │   │   ├── useAchievements.ts
│   │   │   └── useLaptopEligibility.ts
│   │   ├── services/                 # API calls
│   │   │   ├── supabase.ts          # Supabase client setup
│   │   │   ├── auth.service.ts
│   │   │   ├── users.service.ts
│   │   │   ├── classes.service.ts
│   │   │   ├── attendance.service.ts
│   │   │   ├── achievements.service.ts
│   │   │   ├── portfolio.service.ts
│   │   │   └── laptops.service.ts
│   │   ├── utils/                    # Helper functions
│   │   │   ├── date.ts              # Date formatting utilities
│   │   │   ├── points.ts            # Points calculation logic
│   │   │   ├── eligibility.ts       # Laptop eligibility checker
│   │   │   ├── qrcode.ts            # QR code generation/parsing
│   │   │   └── validation.ts        # Form validation
│   │   ├── types/                    # TypeScript types
│   │   │   ├── user.types.ts
│   │   │   ├── class.types.ts
│   │   │   ├── attendance.types.ts
│   │   │   ├── achievement.types.ts
│   │   │   ├── portfolio.types.ts
│   │   │   └── laptop.types.ts
│   │   ├── store/                    # State management (Zustand)
│   │   │   ├── authStore.ts
│   │   │   └── uiStore.ts
│   │   ├── assets/
│   │   │   └── images/
│   │   ├── styles/
│   │   │   └── globals.css
│   │   ├── App.tsx
│   │   ├── main.tsx
│   │   └── vite-env.d.ts
│   ├── index.html
│   ├── package.json
│   ├── tsconfig.json
│   ├── tailwind.config.js
│   ├── postcss.config.js
│   ├── vite.config.ts
│   ├── .env.example
│   └── .gitignore
├── supabase/
│   ├── migrations/
│   │   └── 001_initial_schema.sql    # The database schema
│   └── seed.sql                       # Mock data for development
├── docs/
│   ├── SETUP_GUIDE.md                 # This file
│   ├── DATABASE_SCHEMA.md             # Database documentation
│   ├── API_REFERENCE.md               # API endpoints
│   ├── WEEK_BY_WEEK_GUIDE.md          # Development roadmap
│   └── DEPLOYMENT.md                  # Deployment instructions
└── README.md
```

---

## Initial Setup Steps

### 1. Install Prerequisites

```bash
# Check Node.js version (need 18+)
node --version

# Install pnpm (faster than npm)
npm install -g pnpm
```

### 2. Create Supabase Project

1. Go to https://supabase.com
2. Sign up / Log in
3. Click "New Project"
4. Choose organization (create one if needed)
5. Project settings:
   - **Name:** `fortune-digital-journey`
   - **Database Password:** [Save this securely!]
   - **Region:** Choose closest to NYC
   - **Pricing Plan:** Free tier (upgrade later if needed)

6. Wait for project to provision (~2 minutes)

7. Save these credentials:
   - **Project URL:** `https://xxxxx.supabase.co`
   - **Anon Public Key:** `eyJhbGc...` (from Settings > API)
   - **Service Role Key:** `eyJhbGc...` (keep secret, for admin operations)

### 3. Initialize Frontend Project

```bash
# Create React + Vite + TypeScript project
npm create vite@latest frontend -- --template react-ts

cd frontend

# Install dependencies
pnpm install

# Install additional packages
pnpm add @supabase/supabase-js react-router-dom @tanstack/react-query
pnpm add recharts qrcode html5-qrcode date-fns zustand lucide-react

# Install Tailwind
pnpm add -D tailwindcss postcss autoprefixer
npx tailwindcss init -p
```

### 4. Configure Environment Variables

Create `frontend/.env`:

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
```

Create `frontend/.env.example` (for Git):

```env
VITE_SUPABASE_URL=your-supabase-project-url
VITE_SUPABASE_ANON_KEY=your-supabase-anon-key
```

### 5. Configure Tailwind with Fortune Colors

Edit `tailwind.config.js`:

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        fortune: {
          navy: '#1e4a7a',
          blue: '#2b6ba8',
          'blue-light': '#4a90c8',
          green: '#7bc143',
          gray: '#9b9b9b',
          'gray-light': '#e8e8e8',
          dark: '#333333',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
}
```

### 6. Set Up Database

In Supabase Dashboard:
1. Go to SQL Editor
2. Create new query
3. Copy/paste the schema from `DATABASE_SCHEMA.md`
4. Run the query
5. Verify tables were created in Table Editor

---

## Development Workflow

### Daily Workflow

```bash
# Start development server
cd frontend
pnpm dev

# Open in browser
# http://localhost:5173
```

### Git Workflow

```bash
# Create feature branch
git checkout -b feature/participant-dashboard

# Make changes, commit often
git add .
git commit -m "Add participant dashboard layout"

# Push to GitHub
git push origin feature/participant-dashboard

# Create PR, get review, merge
```

### Testing Checklist

- [ ] Test in Chrome
- [ ] Test in Firefox  
- [ ] Test on mobile (Chrome DevTools)
- [ ] Test all user flows
- [ ] Check console for errors
- [ ] Verify responsive design

---

## Week 1 Checklist

### Day 1-2: Project Setup
- [ ] Create Supabase project
- [ ] Initialize React project
- [ ] Configure Tailwind with Fortune colors
- [ ] Set up folder structure
- [ ] Create TypeScript types for User
- [ ] Set up Supabase client

### Day 3-4: Authentication
- [ ] Create Login page UI
- [ ] Create Signup page UI
- [ ] Implement Supabase Auth integration
- [ ] Add protected routes
- [ ] Create auth context/hook
- [ ] Test login/logout flow

### Day 5: Database & Basic Layout
- [ ] Run database schema in Supabase
- [ ] Create seed data
- [ ] Build Header component
- [ ] Build basic Layout component
- [ ] Set up routing structure
- [ ] Create placeholder pages

---

## Key Concepts to Learn/Review

### React + TypeScript
- Functional components
- useState, useEffect
- Custom hooks
- TypeScript interfaces
- Props typing

### Supabase
- Authentication (signup, login, logout)
- Realtime subscriptions
- Row Level Security (RLS)
- Storage for file uploads
- Database queries with TypeScript

### TailwindCSS
- Utility-first CSS
- Responsive design (md:, lg: breakpoints)
- Custom theme colors
- Component composition

### State Management (Zustand)
- Global state for auth
- Persist user session
- Share data across components

---

## Resources

### Documentation
- **React:** https://react.dev
- **TypeScript:** https://www.typescriptlang.org/docs
- **Supabase:** https://supabase.com/docs
- **TailwindCSS:** https://tailwindcss.com/docs
- **React Query:** https://tanstack.com/query/latest/docs/react

### Tutorials
- **Supabase Auth:** https://supabase.com/docs/guides/auth/auth-helpers/auth-ui
- **React Router:** https://reactrouter.com/en/main/start/tutorial
- **Tailwind Components:** https://tailwindui.com (paid) or https://headlessui.com (free)

### Tools
- **VS Code Extensions:**
  - ES7+ React/Redux/React-Native snippets
  - Tailwind CSS IntelliSense
  - Prettier - Code formatter
  - ESLint
  
---

## Common Issues & Solutions

### Issue: "Module not found"
**Solution:** Run `pnpm install` again, make sure package.json is correct

### Issue: Supabase client errors
**Solution:** Check .env file has correct URL and keys

### Issue: CORS errors
**Solution:** Supabase handles CORS, check if URL is correct

### Issue: TypeScript errors
**Solution:** Make sure types are properly defined, use `any` temporarily if stuck

### Issue: Tailwind styles not applying
**Solution:** Check tailwind.config.js content paths include your files

---

## Next Steps

After completing setup:
1. Review Week 1 tasks in `WEEK_BY_WEEK_GUIDE.md`
2. Start with authentication implementation
3. Commit and push progress daily
4. Test thoroughly before moving to next feature

Remember: Ask for help when stuck, but try debugging first!
