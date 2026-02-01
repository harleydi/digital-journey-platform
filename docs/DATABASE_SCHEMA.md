# Database Schema Documentation

## Overview

This document describes the PostgreSQL database schema for the Digital Journey Platform. All tables are designed to support the gamification system, laptop eligibility tracking, and portfolio building features.

---

## Core Tables

### 1. `users` - User Accounts

Stores all user accounts (participants and staff).

```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(20) DEFAULT 'participant', -- 'participant', 'staff', 'admin'
  created_at TIMESTAMP DEFAULT NOW(),
  phone VARCHAR(20),
  avatar_url TEXT,
  bio TEXT,
  total_points INTEGER DEFAULT 0,
  current_streak INTEGER DEFAULT 0,
  longest_streak INTEGER DEFAULT 0,
  last_attendance_date DATE,
  is_active BOOLEAN DEFAULT true
);

-- Index for faster lookups
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_points ON users(total_points DESC);
```

**Key Fields:**
- `role`: Determines access level (participant vs staff vs admin)
- `total_points`: Running total for leaderboard
- `current_streak`: Consecutive weeks attending
- `last_attendance_date`: Used to calculate streaks

**Usage:**
- Participant dashboard queries this for stats
- Leaderboard orders by `total_points`
- Streak calculations check `last_attendance_date`

---

### 2. `classes` - Class Types

Stores the different types of classes offered.

```sql
CREATE TABLE classes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  category VARCHAR(100), -- 'beginner', 'intermediate', 'advanced'
  skill_type VARCHAR(100), -- 'email', 'keyboarding', 'networking', etc.
  points_value INTEGER DEFAULT 10,
  max_capacity INTEGER,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT NOW(),
  is_active BOOLEAN DEFAULT true
);

CREATE INDEX idx_classes_category ON classes(category);
CREATE INDEX idx_classes_skill_type ON classes(skill_type);
```

**Examples:**
- "Intro to Email" - beginner, email, 10 points
- "Keyboard Shortcuts" - intermediate, keyboarding, 15 points
- "LinkedIn Networking" - advanced, networking, 20 points

**Usage:**
- Class catalog page lists these
- Participants browse by category/skill_type
- Points are awarded on attendance

---

### 3. `class_sessions` - Scheduled Classes

Represents specific instances of a class (date/time/location).

```sql
CREATE TABLE class_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
  session_date DATE NOT NULL,
  session_time TIME,
  instructor_id UUID REFERENCES users(id),
  location VARCHAR(255),
  notes TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_sessions_date ON class_sessions(session_date);
CREATE INDEX idx_sessions_class ON class_sessions(class_id);
```

**Example:**
- Class: "Intro to Email"
- Session Date: 2026-02-01
- Session Time: 10:00 AM
- Instructor: John Smith
- Location: Room 101

**Usage:**
- Admin schedules sessions for each class
- Participants see upcoming sessions
- Attendance is tied to specific sessions

---

### 4. `attendance` - Attendance Records

Tracks when participants attend class sessions.

```sql
CREATE TABLE attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  class_session_id UUID REFERENCES class_sessions(id) ON DELETE CASCADE,
  check_in_time TIMESTAMP DEFAULT NOW(),
  points_earned INTEGER,
  streak_bonus INTEGER DEFAULT 0,
  UNIQUE(user_id, class_session_id) -- Prevent duplicate check-ins
);

CREATE INDEX idx_attendance_user ON attendance(user_id);
CREATE INDEX idx_attendance_session ON attendance(class_session_id);
CREATE INDEX idx_attendance_date ON attendance(check_in_time);
```

**Flow:**
1. Participant checks in (QR or manual)
2. System calculates points + streak bonus
3. Record created with timestamp
4. User's `total_points` and `current_streak` updated

**Queries:**
- Count total classes attended by user
- Get attendance rate (attended / total sessions)
- Calculate unique class types attended

---

### 5. `achievements` - Badge Definitions

Defines all possible achievements/badges.

```sql
CREATE TABLE achievements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  icon_url TEXT,
  category VARCHAR(100), -- 'attendance', 'skill', 'portfolio', 'special'
  points_reward INTEGER DEFAULT 0,
  criteria JSONB, -- Flexible criteria storage
  is_active BOOLEAN DEFAULT true
);
```

**Example Achievement:**
```json
{
  "name": "Week Warrior",
  "description": "Maintain a 7-day attendance streak",
  "category": "attendance",
  "points_reward": 75,
  "criteria": {
    "type": "streak",
    "value": 7
  }
}
```

**Usage:**
- System checks criteria after each action
- Awards badge if criteria met
- Displays on profile and dashboard

---

### 6. `user_achievements` - Earned Badges

Junction table tracking which achievements users have earned.

```sql
CREATE TABLE user_achievements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  achievement_id UUID REFERENCES achievements(id) ON DELETE CASCADE,
  earned_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, achievement_id) -- Can't earn same badge twice
);

CREATE INDEX idx_user_achievements_user ON user_achievements(user_id);
```

**Flow:**
1. User performs action (attends class, passes assessment, etc.)
2. System checks all achievement criteria
3. If met and not already earned, create record
4. Award points_reward to user
5. Show notification

---

### 7. `assessments` - Skill Quizzes

Stores quiz/assessment definitions for each class.

```sql
CREATE TABLE assessments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  class_id UUID REFERENCES classes(id),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  questions JSONB, -- Array of question objects
  passing_score INTEGER DEFAULT 70,
  points_value INTEGER DEFAULT 20,
  created_at TIMESTAMP DEFAULT NOW()
);
```

**Example Questions JSONB:**
```json
{
  "questions": [
    {
      "id": 1,
      "question": "What does CC mean in email?",
      "type": "multiple_choice",
      "options": [
        "Carbon Copy",
        "Computer Copy",
        "Central Copy",
        "Correct Copy"
      ],
      "correct_answer": 0
    },
    {
      "id": 2,
      "question": "The subject line should be clear and descriptive",
      "type": "true_false",
      "correct_answer": true
    }
  ]
}
```

**Usage:**
- Admin creates assessments for classes
- Participants take after attending class
- Auto-graded based on correct_answer
- Points awarded if passed

---

### 8. `assessment_attempts` - Quiz Results

Records each time a participant takes an assessment.

```sql
CREATE TABLE assessment_attempts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  assessment_id UUID REFERENCES assessments(id) ON DELETE CASCADE,
  score INTEGER,
  answers JSONB,
  passed BOOLEAN,
  completed_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_attempts_user ON assessment_attempts(user_id);
CREATE INDEX idx_attempts_assessment ON assessment_attempts(assessment_id);
```

**Flow:**
1. Participant starts assessment
2. Submits answers
3. System calculates score
4. Determines if passed (score >= passing_score)
5. Awards points if passed
6. Allows retakes (best score counts)

---

### 9. `portfolio_items` - Career Portfolio

Stores participant portfolio items (resumes, projects, etc.).

```sql
CREATE TABLE portfolio_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  item_type VARCHAR(100), -- 'resume', 'email_signature', 'linkedin', 'project'
  title VARCHAR(255),
  content JSONB, -- Flexible storage for different item types
  file_url TEXT, -- For uploaded files (Supabase Storage)
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMP,
  points_earned INTEGER DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_portfolio_user ON portfolio_items(user_id);
CREATE INDEX idx_portfolio_type ON portfolio_items(item_type);
```

**Example Portfolio Item (Resume):**
```json
{
  "item_type": "resume",
  "title": "Professional Resume",
  "content": {
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "555-1234",
    "summary": "...",
    "experience": [...],
    "education": [...],
    "skills": [...]
  },
  "is_completed": true,
  "points_earned": 15
}
```

**Usage:**
- Participants build portfolio items
- Mark as completed to earn points
- Required for laptop eligibility
- Can export/download

---

### 10. `laptop_applications` - Laptop Requests

Tracks laptop applications and eligibility.

```sql
CREATE TABLE laptop_applications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'denied', 'distributed'
  applied_at TIMESTAMP DEFAULT NOW(),
  reviewed_at TIMESTAMP,
  reviewed_by UUID REFERENCES users(id),
  notes TEXT,
  
  -- Eligibility criteria snapshot (at time of application)
  classes_attended INTEGER,
  unique_class_types INTEGER,
  assessments_passed INTEGER,
  portfolio_completed BOOLEAN,
  attendance_rate DECIMAL(5,2),
  weeks_active INTEGER,
  
  -- Post-laptop tracking
  laptop_distributed_at TIMESTAMP,
  post_laptop_classes_attended INTEGER DEFAULT 0
);

CREATE INDEX idx_laptop_apps_user ON laptop_applications(user_id);
CREATE INDEX idx_laptop_apps_status ON laptop_applications(status);
```

**Application Flow:**
1. Participant meets all criteria
2. Clicks "Apply for Laptop"
3. System creates application with snapshot of stats
4. Admin reviews application
5. Approves/denies with notes
6. If approved, laptop distributed
7. Track post-distribution engagement

**Eligibility Criteria:**
- classes_attended >= 5
- unique_class_types >= 3
- assessments_passed >= 2
- portfolio_completed = true (resume, email signature, professional email)
- attendance_rate >= 60%
- weeks_active >= 4

---

### 11. `class_requests` - Participant Suggestions

Allows participants to suggest new classes.

```sql
CREATE TABLE class_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  requested_by UUID REFERENCES users(id),
  class_title VARCHAR(255) NOT NULL,
  description TEXT,
  reason TEXT,
  votes INTEGER DEFAULT 1,
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'implemented'
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_class_requests_status ON class_requests(status);
CREATE INDEX idx_class_requests_votes ON class_requests(votes DESC);
```

---

### 12. `class_request_votes` - Voting System

Tracks who voted for which class requests.

```sql
CREATE TABLE class_request_votes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID REFERENCES class_requests(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  voted_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(request_id, user_id) -- One vote per person per request
);
```

---

### 13. `activity_log` - Analytics

Logs all user actions for analytics.

```sql
CREATE TABLE activity_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  action_type VARCHAR(100), -- 'login', 'class_attended', 'achievement_earned', etc.
  metadata JSONB,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_activity_user ON activity_log(user_id);
CREATE INDEX idx_activity_type ON activity_log(action_type);
CREATE INDEX idx_activity_date ON activity_log(created_at);
```

**Usage:**
- Track user engagement
- Generate analytics reports
- Identify at-risk participants
- Measure program impact

---

## Relationships Diagram

```
users ─┬─> attendance ──> class_sessions ──> classes
       │
       ├─> user_achievements ──> achievements
       │
       ├─> assessment_attempts ──> assessments ──> classes
       │
       ├─> portfolio_items
       │
       ├─> laptop_applications
       │
       ├─> class_requests <── class_request_votes
       │
       └─> activity_log
```

---

## Row Level Security (RLS)

Supabase uses RLS to enforce permissions at the database level.

### Participants Can:
- Read their own data
- Create attendance (check-in)
- Create portfolio items
- Create laptop applications
- Vote on class requests

### Participants Cannot:
- See other users' sensitive data
- Modify attendance records
- Approve laptop applications
- Create/delete classes

### Staff/Admin Can:
- Read all data
- Create/update/delete classes
- Take attendance for participants
- Review laptop applications
- Manage users

**Example RLS Policy:**
```sql
-- Participants can only see their own data
CREATE POLICY "Users can view own data"
  ON users FOR SELECT
  USING (auth.uid() = id);

-- Staff can view all users
CREATE POLICY "Staff can view all users"
  ON users FOR SELECT
  USING (
    (SELECT role FROM users WHERE id = auth.uid()) IN ('staff', 'admin')
  );
```

---

## Seed Data

For development, you'll want mock data. Here's a seed script structure:

```sql
-- Insert mock staff
INSERT INTO users (email, full_name, role) VALUES
('admin@fortunesociety.org', 'Admin User', 'admin'),
('john.facilitator@fortunesociety.org', 'John Smith', 'staff');

-- Insert mock participants
INSERT INTO users (email, full_name, role, total_points, current_streak) VALUES
('marcus.j@email.com', 'Marcus Johnson', 'participant', 1250, 12),
('sarah.k@email.com', 'Sarah Kim', 'participant', 1180, 8),
-- ... more participants

-- Insert classes
INSERT INTO classes (title, description, category, skill_type, points_value) VALUES
('Intro to Email', 'Learn email basics: composing, replying, attachments', 'beginner', 'email', 10),
('Keyboarding 101', 'Improve typing speed and accuracy', 'beginner', 'keyboarding', 10),
-- ... more classes

-- Insert achievements
INSERT INTO achievements (name, description, category, points_reward, criteria) VALUES
('First Step', 'Attend your first class', 'attendance', 25, '{"classes_attended": 1}'),
('Week Warrior', 'Maintain 7-day streak', 'attendance', 75, '{"streak_days": 7}'),
-- ... more achievements
```

---

## Common Queries

### Get leaderboard (top 10):
```sql
SELECT 
  id, full_name, total_points, current_streak,
  (SELECT COUNT(*) FROM attendance WHERE user_id = users.id) as classes_attended
FROM users
WHERE role = 'participant' AND is_active = true
ORDER BY total_points DESC
LIMIT 10;
```

### Check laptop eligibility for a user:
```sql
SELECT 
  u.id,
  u.full_name,
  COUNT(DISTINCT a.id) as classes_attended,
  COUNT(DISTINCT c.skill_type) as unique_class_types,
  COUNT(DISTINCT aa.id) FILTER (WHERE aa.passed = true) as assessments_passed,
  COUNT(DISTINCT pi.id) FILTER (WHERE pi.is_completed = true) as portfolio_items_completed,
  ROUND(COUNT(a.id)::DECIMAL / NULLIF(COUNT(DISTINCT cs.id), 0) * 100, 2) as attendance_rate
FROM users u
LEFT JOIN attendance a ON a.user_id = u.id
LEFT JOIN class_sessions cs ON cs.session_date >= u.created_at::date
LEFT JOIN classes c ON c.id = (SELECT class_id FROM class_sessions WHERE id = a.class_session_id)
LEFT JOIN assessment_attempts aa ON aa.user_id = u.id
LEFT JOIN portfolio_items pi ON pi.user_id = u.id
WHERE u.id = 'user-uuid-here'
GROUP BY u.id, u.full_name;
```

### Get user's achievement progress:
```sql
SELECT 
  a.*,
  CASE WHEN ua.id IS NOT NULL THEN true ELSE false END as earned
FROM achievements a
LEFT JOIN user_achievements ua ON ua.achievement_id = a.id AND ua.user_id = 'user-uuid-here'
WHERE a.is_active = true
ORDER BY earned DESC, a.points_reward DESC;
```

---

## Next Steps

1. Copy the full schema to Supabase SQL Editor
2. Run the migration
3. Create seed data script
4. Set up RLS policies
5. Test queries in Supabase dashboard

Ready to build! 🚀
