# Week-by-Week Development Guide

This guide breaks down the 8-week development timeline into actionable daily tasks. Each week builds on the previous, and you should test thoroughly before moving forward.

---

## Week 1: Foundation & Authentication

**Goal:** Set up project infrastructure and implement user authentication.

### Day 1: Project Setup (4-6 hours)

**Morning:**
- [ x ] Create Supabase project
- [ x ] Save all credentials securely
- [ x ] Initialize React + Vite project
- [ x ] Install all dependencies (see SETUP_GUIDE.md)
- [ x ] Configure Tailwind with Fortune Society colors
- [ x ] Set up Git repository and push to GitHub

**Afternoon:**
- [ x ] Create folder structure (components, pages, services, etc.)
- [ x ] Set up `.env` and `.env.example`
- [ x ] Configure `vite.config.ts` for path aliases
- [ x ] Test dev server runs (`npm run dev`)
- [ x ] Create basic `App.tsx` with "Hello World"

**Resources:**
- Vite docs: https://vitejs.dev/guide/
- Tailwind setup: https://tailwindcss.com/docs/guides/vite

---

### Day 2: Database Setup (4-6 hours)

**Morning:**
- [ x ] Review DATABASE_SCHEMA.md thoroughly
- [ x ] Copy schema SQL to Supabase SQL Editor
- [ x ] Run migration (create all tables)
- [ x ] Verify tables in Table Editor
- [ x ] Enable RLS (Row Level Security) on all tables

**Afternoon:**
- [ x ] Create seed data script
- [ x ] Insert mock users (3 participants, 1 admin, 1 staff)
- [ x ] Insert 5-10 mock classes
- [ x ] Insert 3-5 achievements
- [ x ] Test queries in Supabase SQL Editor

**Challenges:**
- Understanding JSONB column types
- RLS policies (save for later if stuck)

---

### Day 3: Supabase Integration (4-6 hours)

**Morning:**
- [ x ] Create `src/services/supabase.ts`
- [ x ] Initialize Supabase client with env variables
- [ x ] Export typed client
- [ ] Create `src/types/user.types.ts`
- [ ] Define User, Profile interfaces

**Afternoon:**
- [ x ] Create `src/services/auth.service.ts`
- [ ] Implement signup function
- [ ] Implement login function
- [ ] Implement logout function
- [ ] Implement getCurrentUser function
- [ ] Test each function in browser console

**Code Structure:**
```typescript
// services/supabase.ts
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY

export const supabase = createClient(supabaseUrl, supabaseKey)

// services/auth.service.ts
export const authService = {
  signup: async (email, password, fullName) => { /* ... */ },
  login: async (email, password) => { /* ... */ },
  logout: async () => { /* ... */ },
  getCurrentUser: async () => { /* ... */ }
}
```

---

### Day 4: Authentication UI (6-8 hours)

**Morning:**
- [ ] Create `src/pages/auth/Login.tsx`
- [ ] Build login form (email, password)
- [ ] Style with Tailwind + Fortune colors
- [ ] Add form validation
- [ ] Connect to auth.service
- [ ] Show loading state
- [ ] Display errors

**Afternoon:**
- [ ] Create `src/pages/auth/Signup.tsx`
- [ ] Build signup form (email, password, full name)
- [ ] Add password confirmation
- [ ] Add validation (email format, password strength)
- [ ] Connect to auth.service
- [ ] Redirect to dashboard on success
- [ ] Create `src/pages/auth/ForgotPassword.tsx` (bonus)

**UI Checklist:**
- [ ] Fortune navy blue primary buttons
- [ ] Proper spacing and alignment
- [ ] Mobile responsive
- [ ] Accessible (labels, ARIA attributes)
- [ ] Error messages clear and helpful

---

### Day 5: Auth Context & Routing (6-8 hours)

**Morning:**
- [ ] Create `src/hooks/useAuth.ts`
- [ ] Implement auth context (React Context API or Zustand)
- [ ] Track current user state
- [ ] Handle session persistence
- [ ] Create ProtectedRoute component
- [ ] Test login persistence (refresh page)

**Afternoon:**
- [ ] Set up React Router
- [ ] Create route structure:
  - `/` - Landing page
  - `/login` - Login page
  - `/signup` - Signup page
  - `/dashboard` - Participant dashboard (protected)
  - `/admin` - Admin dashboard (protected)
- [ ] Implement role-based routing
- [ ] Test navigation between pages
- [ ] Create basic Header component

**Code Pattern:**
```typescript
// hooks/useAuth.ts
export const useAuth = () => {
  const [user, setUser] = useState(null)
  const [loading, setLoading] = useState(true)
  
  useEffect(() => {
    // Check for existing session
    authService.getCurrentUser().then(setUser)
  }, [])
  
  return { user, loading, login, logout, signup }
}

// components/ProtectedRoute.tsx
export const ProtectedRoute = ({ children, role }) => {
  const { user, loading } = useAuth()
  
  if (loading) return <LoadingSpinner />
  if (!user) return <Navigate to="/login" />
  if (role && user.role !== role) return <Navigate to="/dashboard" />
  
  return children
}
```

---

### Weekend Tasks (Optional):
- [ ] Create reusable Button component
- [ ] Create reusable Input component
- [ ] Create reusable Card component
- [ ] Set up ESLint and Prettier
- [ ] Write README for setup instructions

**Week 1 Deliverable:** Working authentication system with login, signup, and protected routes.

---

## Week 2: Core Participant Features

**Goal:** Build participant dashboard, leaderboard, and class catalog.

### Day 6: Dashboard Layout (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/Dashboard.tsx`
- [ ] Design layout (header, stats cards, upcoming classes)
- [ ] Create `src/components/participant/DashboardStats.tsx`
- [ ] Display user's: total points, current streak, rank, classes attended
- [ ] Style with Fortune colors

**Afternoon:**
- [ ] Create `src/services/users.service.ts`
- [ ] Implement getUserStats function
- [ ] Fetch user data from database
- [ ] Display real data in dashboard
- [ ] Add loading states
- [ ] Handle errors gracefully

**Key Metrics to Display:**
- Total Points (with progress to next level)
- Current Streak (with flame icon 🔥)
- Global Rank (e.g., "#12 of 127")
- Classes Attended
- Achievements Earned (count)

---

### Day 7: Laptop Eligibility Widget (6-8 hours)

**Morning:**
- [ ] Create `src/components/participant/LaptopEligibility.tsx`
- [ ] Create `src/utils/eligibility.ts`
- [ ] Implement eligibility calculation logic
- [ ] Display checklist:
  - ✅ Classes Attended: 6/5
  - ⏳ Unique Class Types: 2/3
  - ✅ Assessments Passed: 3/2
  - ✅ Portfolio Ready
  - ✅ Attendance Rate: 85%
  - ✅ Weeks Active: 5/4

**Afternoon:**
- [ ] Add progress bars for each criterion
- [ ] Enable/disable "Apply for Laptop" button based on eligibility
- [ ] Style with green (eligible) vs gray (not eligible)
- [ ] Add tooltips explaining each criterion
- [ ] Test with different mock user scenarios

**Eligibility Logic:**
```typescript
// utils/eligibility.ts
export interface EligibilityCriteria {
  classesAttended: { required: number; current: number; met: boolean }
  uniqueClassTypes: { required: number; current: number; met: boolean }
  assessmentsPassed: { required: number; current: number; met: boolean }
  portfolioReady: { required: string[]; current: string[]; met: boolean }
  attendanceRate: { required: number; current: number; met: boolean }
  weeksActive: { required: number; current: number; met: boolean }
}

export const checkEligibility = async (userId: string): Promise<{
  isEligible: boolean
  criteria: EligibilityCriteria
}> => {
  // Query database for user stats
  // Calculate each criterion
  // Return results
}
```

---

### Day 8: Leaderboard (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/Leaderboard.tsx`
- [ ] Create `src/services/leaderboard.service.ts`
- [ ] Fetch top 100 users ordered by points
- [ ] Display in table:
  - Rank (🥇🥈🥉 for top 3)
  - Name
  - Total Points
  - Current Streak
  - Classes Attended
  - Badges Count

**Afternoon:**
- [ ] Highlight current user's row (different background color)
- [ ] Add filter tabs: "All Time", "This Month", "This Week"
- [ ] Implement real-time updates (Supabase realtime)
- [ ] Add pagination or infinite scroll
- [ ] Style table responsively (card view on mobile)

**Design Tips:**
- Use fortune-navy for header
- fortune-green for highlighted row (current user)
- Alternating row colors for readability
- Sticky header on scroll

---

### Day 9: Class Catalog (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/Classes.tsx`
- [ ] Create `src/services/classes.service.ts`
- [ ] Fetch all active classes
- [ ] Display as grid of cards
- [ ] Each card shows:
  - Class title
  - Description (truncated)
  - Category badge
  - Skill type
  - Points value
  - "View Details" button

**Afternoon:**
- [ ] Add filter/search functionality:
  - Filter by category (beginner, intermediate, advanced)
  - Filter by skill type
  - Search by title
- [ ] Create `src/pages/participant/ClassDetails.tsx`
- [ ] Show full class info
- [ ] List upcoming sessions
- [ ] Show related assessments
- [ ] "Check In" button (if session is today)

---

### Day 10: Achievements Display (4-6 hours)

**Morning:**
- [ ] Create `src/components/participant/AchievementCard.tsx`
- [ ] Fetch user's earned achievements
- [ ] Display on dashboard (recent 3)
- [ ] Show locked achievements (grayed out)

**Afternoon:**
- [ ] Create `src/pages/participant/Achievements.tsx`
- [ ] Display all achievements in grid
- [ ] Group by category
- [ ] Show progress bars for in-progress achievements
- [ ] Add hover effects for details
- [ ] Celebrate when new achievement is earned (confetti animation?)

**Weekend Task:**
- [ ] Polish all Week 2 features
- [ ] Test entire participant flow
- [ ] Fix bugs
- [ ] Optimize performance
- [ ] Write component documentation

**Week 2 Deliverable:** Fully functional participant portal with dashboard, leaderboard, class catalog, and achievements.

---

## Week 3: Attendance & Class Management

**Goal:** Build attendance system (QR + manual) and admin class management.

### Day 11: QR Code Generation (6-8 hours)

**Morning:**
- [ ] Install qrcode library
- [ ] Create `src/utils/qrcode.ts`
- [ ] Generate QR code for each class session
- [ ] QR payload: `{ sessionId: uuid, timestamp: ISO8601 }`
- [ ] Display QR in admin view

**Afternoon:**
- [ ] Create `src/components/admin/QRDisplay.tsx`
- [ ] Generate unique QR for today's sessions
- [ ] Add "Print QR" button
- [ ] Add "Show on Screen" option (for display in classroom)
- [ ] Regenerate QR every class (security)

**QR Code Flow:**
1. Admin generates QR for class session
2. Displays QR code on screen or prints
3. Participants scan with phone
4. Redirects to check-in page
5. Confirms attendance

---

### Day 12: QR Code Scanning (6-8 hours)

**Morning:**
- [ ] Install html5-qrcode library
- [ ] Create `src/components/participant/QRScanner.tsx`
- [ ] Request camera permissions
- [ ] Scan QR code
- [ ] Parse session data

**Afternoon:**
- [ ] Validate QR code (check timestamp, session exists)
- [ ] Submit attendance
- [ ] Show success message
- [ ] Calculate and award points
- [ ] Update streak
- [ ] Check for new achievements
- [ ] Handle errors (invalid QR, already checked in, etc.)

**Edge Cases:**
- QR too old (>30 minutes)
- Session not today
- Already checked in
- Camera permission denied

---

### Day 13: Manual Check-In (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/TakeAttendance.tsx`
- [ ] List today's class sessions
- [ ] Click session to take attendance
- [ ] Search participants by name
- [ ] Display participant list with checkboxes

**Afternoon:**
- [ ] Select multiple participants
- [ ] Bulk check-in
- [ ] Show who's already checked in (grayed out)
- [ ] Add/remove individual participants
- [ ] Submit attendance
- [ ] Award points automatically
- [ ] Show confirmation

**UI Flow:**
1. Admin opens attendance page
2. Sees list of today's sessions
3. Clicks "Take Attendance" for session
4. Searches for participant name
5. Checks box next to participant
6. Clicks "Submit Attendance"
7. System creates attendance record + awards points

---

### Day 14: Admin Class Management (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/ManageClasses.tsx`
- [ ] List all classes (active + inactive)
- [ ] Add "Create New Class" button
- [ ] Create `src/components/admin/ClassForm.tsx`
- [ ] Form fields:
  - Title
  - Description
  - Category (dropdown)
  - Skill Type (text)
  - Points Value (number)
  - Max Capacity (number)

**Afternoon:**
- [ ] Implement create class function
- [ ] Implement edit class function
- [ ] Implement delete/deactivate class function
- [ ] Schedule class sessions:
  - Date picker
  - Time picker
  - Instructor dropdown
  - Location field
  - Recurring option (weekly?)
- [ ] View class sessions list
- [ ] Edit/cancel sessions

---

### Day 15: Attendance History & Reports (4-6 hours)

**Morning:**
- [ ] Create `src/pages/admin/AttendanceReports.tsx`
- [ ] View attendance by:
  - Date range
  - Class
  - Participant
- [ ] Display in table with filters

**Afternoon:**
- [ ] Add export to CSV functionality
- [ ] Show attendance statistics:
  - Average attendance per class
  - Attendance trends (chart)
  - Most popular classes
  - At-risk participants (low attendance)
- [ ] Create charts with Recharts

**Weekend Task:**
- [ ] Test QR code flow end-to-end
- [ ] Test manual check-in flow
- [ ] Verify point calculations are correct
- [ ] Test attendance reports
- [ ] Fix any bugs

**Week 3 Deliverable:** Complete attendance system with QR and manual check-in, plus admin class management.

---

## Week 4: Achievements & Laptop Applications

**Goal:** Implement achievement engine and laptop application system.

### Day 16: Achievement Engine (6-8 hours)

**Morning:**
- [ ] Create `src/services/achievements.service.ts`
- [ ] Implement `checkAchievements(userId)` function
- [ ] Query user stats
- [ ] Loop through all achievements
- [ ] Check criteria for each
- [ ] Award if not already earned

**Afternoon:**
- [ ] Trigger achievement checks:
  - After attendance
  - After assessment pass
  - After portfolio item completed
- [ ] Create notification system
- [ ] Show badge earned popup
- [ ] Add to user's achievement list
- [ ] Award points

**Achievement Types:**
- Attendance-based (1 class, 5 classes, 10 classes)
- Streak-based (7 days, 14 days, 30 days)
- Skill-based (pass 5 assessments, try 5 skill types)
- Portfolio-based (complete portfolio)
- Social-based (refer 3 friends)

---

### Day 17: Achievement Admin Panel (4-6 hours)

**Morning:**
- [ ] Create `src/pages/admin/ManageAchievements.tsx`
- [ ] List all achievements
- [ ] Create new achievement form
- [ ] Edit achievement
- [ ] Deactivate achievement

**Afternoon:**
- [ ] Define criteria UI:
  - Dropdown for type (attendance, streak, skill, etc.)
  - Input for value (number)
  - Preview criteria
- [ ] Upload badge icons to Supabase Storage
- [ ] Test achievement creation

---

### Day 18: Laptop Application Form (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/LaptopApplication.tsx`
- [ ] Check eligibility on page load
- [ ] Show eligibility summary
- [ ] Application form:
  - Why do you need a laptop?
  - What will you use it for?
  - Career goals
  - Agreement checkbox (laptop care, continued participation)

**Afternoon:**
- [ ] Submit application
- [ ] Create record with eligibility snapshot
- [ ] Set status to "pending"
- [ ] Send notification to admin (email - post-MVP)
- [ ] Show confirmation page
- [ ] Track application status (pending, approved, denied)

---

### Day 19: Admin Laptop Review (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/ReviewLaptops.tsx`
- [ ] List all pending applications
- [ ] Show applicant details:
  - Name, email, phone
  - Classes attended
  - Unique class types
  - Assessments passed
  - Portfolio status
  - Attendance rate
  - Weeks active
  - Application essay

**Afternoon:**
- [ ] Review interface:
  - Approve button
  - Deny button
  - Notes field (reason for decision)
- [ ] Update application status
- [ ] Record reviewer and timestamp
- [ ] Send notification to participant
- [ ] Track distributed laptops
- [ ] View past applications

---

### Day 20: Laptop Post-Distribution Tracking (4-6 hours)

**Morning:**
- [ ] After laptop distributed, track:
  - Classes attended post-distribution
  - Engagement rate
  - Time since last class
- [ ] Create warnings system:
  - No attendance in 2 weeks → warning
  - No attendance in 4 weeks → concern
  - No attendance in 8 weeks → at-risk

**Afternoon:**
- [ ] Create `src/pages/admin/LaptopEngagement.tsx`
- [ ] Dashboard showing:
  - Total laptops distributed
  - Active users (attended in last month)
  - At-risk users
  - Average post-laptop engagement
- [ ] Send automated reminders (post-MVP)

**Weekend Task:**
- [ ] Test achievement engine thoroughly
- [ ] Test laptop application flow
- [ ] Verify eligibility calculations
- [ ] Test admin review process
- [ ] Polish UI/UX

**Week 4 Deliverable:** Working achievement system and laptop application/review system.

---

## Week 5: Portfolio Builder

**Goal:** Build tools for participants to create career portfolios.

### Day 21: Portfolio Dashboard (4-6 hours)

**Morning:**
- [ ] Create `src/pages/participant/Portfolio.tsx`
- [ ] List portfolio items to complete:
  - ✅ Resume
  - ⏳ Email Signature
  - ⏳ Professional Email Example
  - ⏳ LinkedIn Profile
  - ⏳ Cover Letter
- [ ] Show progress (3/5 completed)

**Afternoon:**
- [ ] Display completed items
- [ ] Preview/download functionality
- [ ] Edit option
- [ ] Points earned per item
- [ ] Total portfolio points

---

### Day 22-23: Resume Builder (10-12 hours)

**Day 22 Morning:**
- [ ] Create `src/components/portfolio/ResumeBuilder.tsx`
- [ ] Multi-step form:
  - Step 1: Personal Info (name, email, phone, address)
  - Step 2: Summary
  - Step 3: Work Experience (add multiple)
  - Step 4: Education (add multiple)
  - Step 5: Skills (add multiple)

**Day 22 Afternoon:**
- [ ] Form validation
- [ ] Save progress (draft)
- [ ] Preview resume
- [ ] Style preview with professional template

**Day 23 Morning:**
- [ ] Multiple template options:
  - Classic
  - Modern
  - Minimal
- [ ] Switch between templates
- [ ] Export to PDF (use jsPDF or html2pdf)

**Day 23 Afternoon:**
- [ ] Save completed resume to database
- [ ] Mark as completed
- [ ] Award points
- [ ] Allow editing
- [ ] Test thoroughly

---

### Day 24: Email Signature Generator (4-6 hours)

**Morning:**
- [ ] Create `src/components/portfolio/EmailSignatureGenerator.tsx`
- [ ] Form inputs:
  - Full Name
  - Job Title
  - Phone
  - Email
  - LinkedIn URL (optional)
- [ ] Generate formatted signature

**Afternoon:**
- [ ] Preview signature
- [ ] Copy to clipboard button
- [ ] Multiple styles:
  - Professional
  - Creative
  - Minimal
- [ ] Save to portfolio
- [ ] Award points

**Example Output:**
```
Marcus Johnson
Digital Literacy Graduate | Fortune Society
📞 (555) 123-4567 | ✉️ marcus.j@email.com
🔗 linkedin.com/in/marcusjohnson
```

---

### Day 25: Professional Email Writer (4-6 hours)

**Morning:**
- [ ] Create `src/components/portfolio/EmailWriter.tsx`
- [ ] Template scenarios:
  - Job Application
  - Networking Request
  - Thank You (post-interview)
  - Follow-up
- [ ] Fill-in-the-blank form

**Afternoon:**
- [ ] Generate email preview
- [ ] Provide tips (subject line, greeting, closing)
- [ ] Save to portfolio
- [ ] Copy to clipboard
- [ ] Award points

**Example Template:**
```
Subject: Application for [Job Title] Position

Dear [Hiring Manager Name],

I am writing to express my interest in the [Job Title] position at [Company Name]. With my background in [relevant experience], I believe I would be a strong fit for your team.

[Body paragraph about qualifications]

[Body paragraph about enthusiasm for role]

Thank you for considering my application. I look forward to the opportunity to discuss how I can contribute to [Company Name].

Best regards,
[Your Name]
```

---

**Weekend Task:**
- [ ] Complete any remaining portfolio features
- [ ] Test all portfolio items
- [ ] Ensure PDF exports work
- [ ] Polish UI
- [ ] Test on mobile

**Week 5 Deliverable:** Portfolio builder with resume, email signature, and professional email tools.

---

## Week 6: Admin Portal Deep Dive

**Goal:** Build comprehensive admin tools and analytics.

### Day 26: User Management (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/ManageUsers.tsx`
- [ ] List all users (table view)
- [ ] Columns: Name, Email, Role, Points, Status, Actions
- [ ] Search by name/email
- [ ] Filter by role, status

**Afternoon:**
- [ ] View user profile modal
- [ ] Edit user details
- [ ] Change role (participant ↔ staff)
- [ ] Deactivate/reactivate user
- [ ] View user's:
  - Attendance history
  - Achievements
  - Portfolio items
  - Laptop application status
- [ ] Manual point adjustments (with reason)

---

### Day 27: Analytics Dashboard (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/Analytics.tsx`
- [ ] Key metrics cards:
  - Total Active Participants
  - Classes This Week
  - Average Attendance Rate
  - Laptops Distributed
  - Total Points Awarded

**Afternoon:**
- [ ] Charts with Recharts:
  - Attendance over time (line chart)
  - Most popular classes (bar chart)
  - User engagement (active vs inactive)
  - Achievement distribution (pie chart)
- [ ] Date range filter
- [ ] Export reports

---

### Day 28: Assessment Creator (6-8 hours)

**Morning:**
- [ ] Create `src/pages/admin/CreateAssessment.tsx`
- [ ] Link to class
- [ ] Add questions:
  - Multiple choice
  - True/False
  - Short answer (manual grading)
- [ ] Set passing score
- [ ] Set points value

**Afternoon:**
- [ ] Question builder interface
- [ ] Add/remove/reorder questions
- [ ] Preview assessment
- [ ] Publish assessment
- [ ] Edit existing assessments
- [ ] View attempt statistics

---

### Day 29: Assessment Taking Interface (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/TakeAssessment.tsx`
- [ ] Display questions one at a time (or all at once)
- [ ] Radio buttons for multiple choice
- [ ] Yes/No for true/false
- [ ] Text area for short answer

**Afternoon:**
- [ ] Submit assessment
- [ ] Auto-grade multiple choice and true/false
- [ ] Calculate score
- [ ] Show results
- [ ] Award points if passed
- [ ] Allow retakes (track attempts)
- [ ] Show correct answers (optional)

---

### Day 30: Bulk Operations & Export (4-6 hours)

**Morning:**
- [ ] Export attendance to CSV
- [ ] Export user list to CSV
- [ ] Export class reports to CSV
- [ ] Bulk email participants (post-MVP)

**Afternoon:**
- [ ] Bulk actions:
  - Select multiple users
  - Bulk award points
  - Bulk send notification
- [ ] Data backup functionality

**Weekend Task:**
- [ ] Test all admin features
- [ ] Verify analytics calculations
- [ ] Test assessment flow
- [ ] Polish admin UI
- [ ] Write admin user guide

**Week 6 Deliverable:** Complete admin portal with user management, analytics, and assessments.

---

## Week 7: Class Requests & Refinements

**Goal:** Add class request voting system and polish UX.

### Day 31: Class Request Feature (6-8 hours)

**Morning:**
- [ ] Create `src/pages/participant/SuggestClass.tsx`
- [ ] Form to suggest new class:
  - Class title
  - Description
  - Why you want this class
- [ ] Submit request

**Afternoon:**
- [ ] Create `src/pages/participant/ClassRequests.tsx`
- [ ] List all pending requests
- [ ] Show vote count
- [ ] Upvote button
- [ ] Sort by votes (descending)
- [ ] Track who voted (prevent duplicate votes)

---

### Day 32: Admin Class Request Management (4-6 hours)

**Morning:**
- [ ] Create `src/pages/admin/ReviewClassRequests.tsx`
- [ ] List all requests
- [ ] Filter by status (pending, approved, rejected, implemented)
- [ ] Sort by votes

**Afternoon:**
- [ ] Approve request → create class
- [ ] Reject request with reason
- [ ] Mark as implemented
- [ ] Notify requester

---

### Day 33: Notifications System (6-8 hours)

**Morning:**
- [ ] Create in-app notification system
- [ ] Bell icon in header
- [ ] Notification dropdown
- [ ] Mark as read
- [ ] Notification types:
  - Achievement earned
  - Class reminder
  - Laptop application status
  - New class available

**Afternoon:**
- [ ] Create notifications service
- [ ] Trigger notifications on events
- [ ] Store in database
- [ ] Real-time updates (Supabase realtime)
- [ ] Email notifications (post-MVP, SendGrid)

---

### Day 34: Profile Management (4-6 hours)

**Morning:**
- [ ] Create `src/pages/participant/Profile.tsx`
- [ ] Edit profile:
  - Name
  - Email
  - Phone
  - Bio
  - Avatar (upload to Supabase Storage)

**Afternoon:**
- [ ] Change password
- [ ] View stats summary
- [ ] Privacy settings (show on leaderboard?)
- [ ] Notification preferences

---

### Day 35: UX Polish & Mobile Optimization (6-8 hours)

**All Day:**
- [ ] Test entire app on mobile devices
- [ ] Fix responsive design issues
- [ ] Add loading states everywhere
- [ ] Improve error messages
- [ ] Add empty states (no data)
- [ ] Add success animations
- [ ] Optimize images
- [ ] Test accessibility (keyboard navigation, screen readers)
- [ ] Fix any UI bugs
- [ ] Polish transitions and animations

**Weekend Task:**
- [ ] User acceptance testing (with real participants if possible)
- [ ] Gather feedback
- [ ] Fix critical bugs
- [ ] Write user documentation

**Week 7 Deliverable:** Fully polished participant and admin experiences with class requests and notifications.

---

## Week 8: AI Feature + Testing + Deployment

**Goal:** Add one AI feature, thoroughly test, and deploy to production.

### Day 36-37: AI Chatbot (10-12 hours)

**Choose this option if you want AI on resume:**

**Day 36 Morning:**
- [ ] Sign up for OpenAI API (free tier)
- [ ] Create API key
- [ ] Add to .env: `VITE_OPENAI_API_KEY`

**Day 36 Afternoon:**
- [ ] Create `src/components/ChatBot.tsx`
- [ ] Floating button in corner
- [ ] Chat window opens on click
- [ ] Message input
- [ ] Display conversation

**Day 37 Morning:**
- [ ] Integrate OpenAI API
- [ ] Send user message
- [ ] Receive AI response
- [ ] Display in chat
- [ ] Add system prompt:
  ```
  You are a helpful assistant for digital literacy students at The Fortune Society. 
  Be encouraging, clear, and patient. Help with:
  - Class information
  - Resume writing tips
  - Email etiquette
  - Technology questions
  ```

**Day 37 Afternoon:**
- [ ] Add context to AI (user's progress, current classes)
- [ ] Handle errors gracefully
- [ ] Add typing indicator
- [ ] Store conversation history (session-based)
- [ ] Test thoroughly

**Alternative: Personalized Recommendations**
- [ ] Build recommendation engine
- [ ] Suggest next classes based on history
- [ ] Recommend portfolio items
- [ ] Suggest achievement paths

---

### Day 38: Testing (8 hours)

**Morning:**
- [ ] Create test plan spreadsheet
- [ ] Test all user flows:
  - Signup → Login → Dashboard
  - Attend class → Check leaderboard
  - Take assessment → View results
  - Build portfolio → Apply for laptop
  - Admin takes attendance → Reviews application
- [ ] Test on different browsers (Chrome, Firefox, Safari)

**Afternoon:**
- [ ] Test on mobile devices
- [ ] Test edge cases:
  - No data
  - Network errors
  - Invalid inputs
- [ ] Fix all critical bugs
- [ ] Fix high-priority bugs
- [ ] Document known issues (low priority)

---

### Day 39: Documentation (6 hours)

**Morning:**
- [ ] Write USER_GUIDE.md for participants
- [ ] Screenshots for each feature
- [ ] Step-by-step instructions

**Afternoon:**
- [ ] Write ADMIN_GUIDE.md for staff
- [ ] Common tasks (take attendance, create class, review laptops)
- [ ] Troubleshooting section
- [ ] Update DEVELOPER.md with:
  - Setup instructions
  - Architecture overview
  - Common development tasks
  - Deployment process

---

### Day 40: Deployment (8 hours)

**Morning - Frontend:**
- [ ] Push to GitHub
- [ ] Connect GitHub to Vercel
- [ ] Configure build settings
- [ ] Add environment variables
- [ ] Deploy
- [ ] Test production site
- [ ] Set up custom domain (if available)

**Afternoon - Database:**
- [ ] Verify Supabase project settings
- [ ] Enable RLS on all tables
- [ ] Set up automated backups
- [ ] Configure email templates (post-MVP)
- [ ] Test production API calls

**Evening:**
- [ ] Create demo accounts:
  - admin@demo.com
  - participant@demo.com
- [ ] Populate with realistic demo data
- [ ] Test end-to-end in production
- [ ] Fix any production issues

---

### Day 41: Demo & Handoff (4-6 hours)

**Morning:**
- [ ] Create demo video (5-10 minutes)
  - Screen recording of key features
  - Voiceover explaining value
  - Show participant and admin views
- [ ] Prepare presentation for team

**Afternoon:**
- [ ] Present to team
- [ ] Walk through features
- [ ] Train staff on admin portal
- [ ] Gather feedback
- [ ] Make minor adjustments
- [ ] Celebrate! 🎉

---

## Post-Internship Maintenance Plan

**Ongoing Support (Twice Monthly):**

### Week 1 of Month:
- [ ] Check for bugs reported
- [ ] Monitor Supabase usage
- [ ] Review user feedback
- [ ] Small feature requests
- [ ] Data exports if needed

### Week 3 of Month:
- [ ] Security updates
- [ ] Dependency updates
- [ ] Performance optimization
- [ ] Bug fixes
- [ ] Answer technical questions

**Emergency On-Call:**
- Available via email/phone for critical issues
- Response within 24 hours
- Remote access for debugging

---

## Final Checklist

**Before Deployment:**
- [ ] All features working
- [ ] No critical bugs
- [ ] Mobile responsive
- [ ] Accessible
- [ ] Documented
- [ ] Demo data populated
- [ ] Staff trained

**After Deployment:**
- [ ] Monitor for errors (Sentry)
- [ ] Track usage (analytics)
- [ ] Gather user feedback
- [ ] Iterate based on feedback
- [ ] Document future feature ideas

---

## Success Metrics

Track these to measure impact:

**Engagement:**
- Weekly active users
- Average classes per participant
- Leaderboard activity

**Laptop Program:**
- Applications submitted
- Approval rate
- Post-laptop engagement rate
- Laptop retention (not sold/lost)

**Skills:**
- Assessments passed
- Portfolio completion rate
- Job placements (future)

**Technical:**
- Page load times
- Error rates
- Uptime %

---

## Future Feature Ideas (Post-MVP)

- **Job Board Integration**
- **Peer Mentorship Matching**
- **Certificate Generation**
- **SMS Notifications**
- **Advanced Analytics (cohort analysis)**
- **Mobile App (React Native)**
- **Alumni Network**
- **Employer Partnerships**
- **Video Tutorials**
- **Live Virtual Classes**

---

You've got this! Remember to:
- Commit code daily
- Test thoroughly
- Ask for help when stuck
- Celebrate small wins
- Focus on user value
- Keep Fortune Society's mission in mind: "Building People, Not Prisons"

Good luck! 🚀
