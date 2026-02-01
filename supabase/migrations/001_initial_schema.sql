-- ============================================================================
-- DIGITAL JOURNEY PLATFORM - DATABASE SCHEMA
-- Fortune Society Digital Equity Program
-- ============================================================================
-- Run this entire script in Supabase SQL Editor to create all tables
-- ============================================================================

-- Enable UUID extension (if not already enabled)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- USERS TABLE
-- ============================================================================
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(20) DEFAULT 'participant' CHECK (role IN ('participant', 'staff', 'admin')),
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

-- Indexes for performance
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_points ON users(total_points DESC);
CREATE INDEX idx_users_active ON users(is_active);

-- ============================================================================
-- CLASSES TABLE
-- ============================================================================
CREATE TABLE classes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  category VARCHAR(100) CHECK (category IN ('beginner', 'intermediate', 'advanced')),
  skill_type VARCHAR(100),
  points_value INTEGER DEFAULT 10,
  max_capacity INTEGER,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT NOW(),
  is_active BOOLEAN DEFAULT true
);

CREATE INDEX idx_classes_category ON classes(category);
CREATE INDEX idx_classes_skill_type ON classes(skill_type);
CREATE INDEX idx_classes_active ON classes(is_active);

-- ============================================================================
-- CLASS SESSIONS TABLE
-- ============================================================================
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
CREATE INDEX idx_sessions_instructor ON class_sessions(instructor_id);

-- ============================================================================
-- ATTENDANCE TABLE
-- ============================================================================
CREATE TABLE attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  class_session_id UUID REFERENCES class_sessions(id) ON DELETE CASCADE,
  check_in_time TIMESTAMP DEFAULT NOW(),
  points_earned INTEGER,
  streak_bonus INTEGER DEFAULT 0,
  UNIQUE(user_id, class_session_id)
);

CREATE INDEX idx_attendance_user ON attendance(user_id);
CREATE INDEX idx_attendance_session ON attendance(class_session_id);
CREATE INDEX idx_attendance_date ON attendance(check_in_time);

-- ============================================================================
-- ACHIEVEMENTS TABLE
-- ============================================================================
CREATE TABLE achievements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  icon_url TEXT,
  category VARCHAR(100) CHECK (category IN ('attendance', 'skill', 'portfolio', 'special')),
  points_reward INTEGER DEFAULT 0,
  criteria JSONB,
  is_active BOOLEAN DEFAULT true
);

CREATE INDEX idx_achievements_category ON achievements(category);
CREATE INDEX idx_achievements_active ON achievements(is_active);

-- ============================================================================
-- USER ACHIEVEMENTS TABLE (Junction)
-- ============================================================================
CREATE TABLE user_achievements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  achievement_id UUID REFERENCES achievements(id) ON DELETE CASCADE,
  earned_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, achievement_id)
);

CREATE INDEX idx_user_achievements_user ON user_achievements(user_id);
CREATE INDEX idx_user_achievements_achievement ON user_achievements(achievement_id);

-- ============================================================================
-- ASSESSMENTS TABLE
-- ============================================================================
CREATE TABLE assessments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  class_id UUID REFERENCES classes(id),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  questions JSONB,
  passing_score INTEGER DEFAULT 70,
  points_value INTEGER DEFAULT 20,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_assessments_class ON assessments(class_id);

-- ============================================================================
-- ASSESSMENT ATTEMPTS TABLE
-- ============================================================================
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
CREATE INDEX idx_attempts_passed ON assessment_attempts(passed);

-- ============================================================================
-- PORTFOLIO ITEMS TABLE
-- ============================================================================
CREATE TABLE portfolio_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  item_type VARCHAR(100) CHECK (item_type IN ('resume', 'email_signature', 'linkedin', 'cover_letter', 'professional_email', 'project')),
  title VARCHAR(255),
  content JSONB,
  file_url TEXT,
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMP,
  points_earned INTEGER DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_portfolio_user ON portfolio_items(user_id);
CREATE INDEX idx_portfolio_type ON portfolio_items(item_type);
CREATE INDEX idx_portfolio_completed ON portfolio_items(is_completed);

-- ============================================================================
-- LAPTOP APPLICATIONS TABLE
-- ============================================================================
CREATE TABLE laptop_applications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'denied', 'distributed')),
  applied_at TIMESTAMP DEFAULT NOW(),
  reviewed_at TIMESTAMP,
  reviewed_by UUID REFERENCES users(id),
  notes TEXT,
  
  -- Eligibility criteria snapshot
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
CREATE INDEX idx_laptop_apps_applied_date ON laptop_applications(applied_at);

-- ============================================================================
-- CLASS REQUESTS TABLE
-- ============================================================================
CREATE TABLE class_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  requested_by UUID REFERENCES users(id),
  class_title VARCHAR(255) NOT NULL,
  description TEXT,
  reason TEXT,
  votes INTEGER DEFAULT 1,
  status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'implemented')),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_class_requests_status ON class_requests(status);
CREATE INDEX idx_class_requests_votes ON class_requests(votes DESC);

-- ============================================================================
-- CLASS REQUEST VOTES TABLE (Junction)
-- ============================================================================
CREATE TABLE class_request_votes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID REFERENCES class_requests(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  voted_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(request_id, user_id)
);

CREATE INDEX idx_request_votes_request ON class_request_votes(request_id);
CREATE INDEX idx_request_votes_user ON class_request_votes(user_id);

-- ============================================================================
-- ACTIVITY LOG TABLE
-- ============================================================================
CREATE TABLE activity_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  action_type VARCHAR(100),
  metadata JSONB,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_activity_user ON activity_log(user_id);
CREATE INDEX idx_activity_type ON activity_log(action_type);
CREATE INDEX idx_activity_date ON activity_log(created_at);

-- ============================================================================
-- NOTIFICATIONS TABLE (Optional - for in-app notifications)
-- ============================================================================
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  type VARCHAR(100),
  title VARCHAR(255),
  message TEXT,
  link VARCHAR(255),
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);
CREATE INDEX idx_notifications_date ON notifications(created_at DESC);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE assessment_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE laptop_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_request_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE activity_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- USERS TABLE POLICIES
-- ============================================================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON users FOR SELECT
  USING (auth.uid() = id);

-- Staff and admin can view all users
CREATE POLICY "Staff can view all users"
  ON users FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON users FOR UPDATE
  USING (auth.uid() = id);

-- ============================================================================
-- CLASSES TABLE POLICIES
-- ============================================================================

-- Everyone can view active classes
CREATE POLICY "Everyone can view active classes"
  ON classes FOR SELECT
  USING (is_active = true);

-- Staff and admin can manage classes
CREATE POLICY "Staff can manage classes"
  ON classes FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- ============================================================================
-- ATTENDANCE POLICIES
-- ============================================================================

-- Users can view their own attendance
CREATE POLICY "Users can view own attendance"
  ON attendance FOR SELECT
  USING (user_id = auth.uid());

-- Staff can view all attendance
CREATE POLICY "Staff can view all attendance"
  ON attendance FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- Staff can create attendance records
CREATE POLICY "Staff can create attendance"
  ON attendance FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- ============================================================================
-- PORTFOLIO ITEMS POLICIES
-- ============================================================================

-- Users can manage their own portfolio
CREATE POLICY "Users can manage own portfolio"
  ON portfolio_items FOR ALL
  USING (user_id = auth.uid());

-- Staff can view all portfolios
CREATE POLICY "Staff can view all portfolios"
  ON portfolio_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- ============================================================================
-- LAPTOP APPLICATIONS POLICIES
-- ============================================================================

-- Users can view and create their own applications
CREATE POLICY "Users can manage own laptop applications"
  ON laptop_applications FOR SELECT
  USING (user_id = auth.uid());

CREATE POLICY "Users can create laptop applications"
  ON laptop_applications FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Staff can view and manage all applications
CREATE POLICY "Staff can manage all laptop applications"
  ON laptop_applications FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('staff', 'admin')
    )
  );

-- ============================================================================
-- NOTIFICATIONS POLICIES
-- ============================================================================

-- Users can view and update their own notifications
CREATE POLICY "Users can view own notifications"
  ON notifications FOR SELECT
  USING (user_id = auth.uid());

CREATE POLICY "Users can update own notifications"
  ON notifications FOR UPDATE
  USING (user_id = auth.uid());

-- System can create notifications for any user
-- (This would typically be done via service role key in backend)

-- ============================================================================
-- FUNCTIONS FOR COMMON OPERATIONS
-- ============================================================================

-- Function to calculate user's current rank
CREATE OR REPLACE FUNCTION get_user_rank(user_uuid UUID)
RETURNS INTEGER AS $$
  SELECT COUNT(*) + 1
  FROM users
  WHERE total_points > (
    SELECT total_points FROM users WHERE id = user_uuid
  )
  AND is_active = true
  AND role = 'participant';
$$ LANGUAGE SQL STABLE;

-- Function to get leaderboard
CREATE OR REPLACE FUNCTION get_leaderboard(limit_count INTEGER DEFAULT 100)
RETURNS TABLE (
  rank BIGINT,
  user_id UUID,
  full_name VARCHAR,
  total_points INTEGER,
  current_streak INTEGER,
  classes_attended BIGINT,
  achievements_count BIGINT
) AS $$
  SELECT 
    ROW_NUMBER() OVER (ORDER BY u.total_points DESC) as rank,
    u.id as user_id,
    u.full_name,
    u.total_points,
    u.current_streak,
    COUNT(DISTINCT a.id) as classes_attended,
    COUNT(DISTINCT ua.id) as achievements_count
  FROM users u
  LEFT JOIN attendance a ON a.user_id = u.id
  LEFT JOIN user_achievements ua ON ua.user_id = u.id
  WHERE u.role = 'participant' AND u.is_active = true
  GROUP BY u.id, u.full_name, u.total_points, u.current_streak
  ORDER BY u.total_points DESC
  LIMIT limit_count;
$$ LANGUAGE SQL STABLE;

-- ============================================================================
-- INITIAL SEED DATA
-- ============================================================================

-- Insert default achievements
INSERT INTO achievements (name, description, category, points_reward, criteria, icon_url) VALUES
('First Step', 'Attend your first class', 'attendance', 25, '{"classes_attended": 1}', '🎯'),
('Dedicated Learner', 'Attend 10 classes', 'attendance', 50, '{"classes_attended": 10}', '📚'),
('Week Warrior', 'Maintain a 7-day attendance streak', 'attendance', 75, '{"streak_days": 7}', '🔥'),
('Month Master', 'Maintain a 30-day attendance streak', 'attendance', 150, '{"streak_days": 30}', '🏆'),
('Knowledge Seeker', 'Try 5 different types of classes', 'skill', 100, '{"unique_class_types": 5}', '🎓'),
('Assessment Ace', 'Pass 5 skill assessments', 'skill', 100, '{"assessments_passed": 5}', '⭐'),
('Portfolio Professional', 'Complete your digital portfolio', 'portfolio', 150, '{"portfolio_items_completed": 5}', '💼'),
('Laptop Ready', 'Meet all laptop eligibility requirements', 'special', 200, '{"laptop_eligible": true}', '💻'),
('Community Builder', 'Refer 3 friends to the program', 'special', 100, '{"referrals": 3}', '🤝'),
('Perfect Attendance', 'Attend all classes in a month', 'attendance', 200, '{"perfect_month": true}', '🌟');

-- ============================================================================
-- TRIGGERS FOR AUTOMATIC UPDATES
-- ============================================================================

-- Trigger to update user's total_points when attendance is recorded
CREATE OR REPLACE FUNCTION update_user_points()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE users
  SET total_points = total_points + NEW.points_earned + NEW.streak_bonus,
      last_attendance_date = CURRENT_DATE
  WHERE id = NEW.user_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER attendance_updates_points
  AFTER INSERT ON attendance
  FOR EACH ROW
  EXECUTE FUNCTION update_user_points();

-- Trigger to increment class request votes
CREATE OR REPLACE FUNCTION increment_class_request_votes()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE class_requests
  SET votes = votes + 1
  WHERE id = NEW.request_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER vote_increments_request_votes
  AFTER INSERT ON class_request_votes
  FOR EACH ROW
  EXECUTE FUNCTION increment_class_request_votes();

-- ============================================================================
-- COMPLETION MESSAGE
-- ============================================================================

DO $$
BEGIN
  RAISE NOTICE '============================================================================';
  RAISE NOTICE 'Digital Journey Platform - Database Schema Created Successfully!';
  RAISE NOTICE '============================================================================';
  RAISE NOTICE 'Tables created: 14';
  RAISE NOTICE 'Indexes created: Multiple for performance';
  RAISE NOTICE 'RLS policies: Enabled and configured';
  RAISE NOTICE 'Functions: get_user_rank, get_leaderboard';
  RAISE NOTICE 'Triggers: Automatic points updates, vote counting';
  RAISE NOTICE 'Seed data: 10 default achievements';
  RAISE NOTICE '============================================================================';
  RAISE NOTICE 'Next steps:';
  RAISE NOTICE '1. Create test users in Supabase Auth';
  RAISE NOTICE '2. Add more seed data (classes, participants)';
  RAISE NOTICE '3. Test queries in SQL Editor';
  RAISE NOTICE '4. Configure storage buckets for avatars and portfolio files';
  RAISE NOTICE '============================================================================';
END $$;
