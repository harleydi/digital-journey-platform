-- mock users
    -- 3 Participants
    -- 1 Admin
    -- 1 Staff

INSERT INTO users (email, full_name, role, phone, avatar_url, is_active) VALUES
('kianamiller@email.com', 'Kiana Miller', 'participant', '917-555-5555', 'https://t3.ftcdn.net/jpg/16/03/27/02/360_F_1603270216_Sz0vrgfXAu6GiJHKzEOGhnw2Ozb4I4yq.jpg', 'false')
('kennyjohnson@gmail.com', 'Kenny Johnson', 'participant', '646-555-5555', 'https://t3.ftcdn.net/jpg/06/28/08/90/360_F_628089066_d4GWiMJtPQopLuSqNSsGWrWfKXSF5UQH.jpg', 'false')
('ritawilliams@email.com', 'Rita Williams', 'participant', '917-555-5555', 'https://t4.ftcdn.net/jpg/08/15/98/63/360_F_815986319_p2O0RRA6igychWUR6prXwVKO9Vl4EpLw.jpg', 'false')
('joshhampton@email.com', 'Joshua Hampton', 'admin', '646-555-5555', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT23x5DNo0nrOAeAgr9x8MYsO3UnsiOWfwqvA&s', 'false')
('tishawright@email.com', 'Tisha Wright', 'staff', '917-555-5555', 'https://t4.ftcdn.net/jpg/07/37/29/03/360_F_737290394_pZ8UpCt5yeU3FGZ1WUceNeT5kzXArOkj.jpg', 'false')


-- mock classess (5-10)
INSERT INTO classess (title, description, category, skill_type, points_value, max_capacity) VALUES
-- Beginner Classes
('Intro to Email', 'Learn the fundamentals of email: creating an account, composing messages, replying, forwarding, and managing your inbox. Perfect for beginners who have never used email before.', 'beginner', 'email', 10, 15),
('Keyboarding Basics', 'Improve your typing speed and accuracy. Learn proper finger placement, home row technique, and practice with fun typing exercises. Build confidence in using a keyboard.', 'beginner', 'keyboarding', 10, 12),
('Internet Navigation 101', 'Master the basics of browsing the web safely. Learn how to use search engines, navigate websites, understand URLs, bookmark favorites, and recognize secure sites.', 'beginner', 'internet', 10, 15),
('Computer Basics', 'Get comfortable with computers! Learn how to turn on/off properly, use a mouse and keyboard, understand files and folders, and navigate your desktop. No experience required.', 'beginner', 'fundamentals', 10, 12),

-- Intermediate Classes
('Microsoft Word Essentials', 'Create professional documents using Microsoft Word. Learn formatting, spell check, inserting images, creating tables, and saving/printing documents. Build your resume and cover letters.', 'intermediate', 'productivity', 15, 15),
('Excel for Beginners', 'Introduction to spreadsheets. Learn how to create tables, use basic formulas (SUM, AVERAGE), format cells, and create simple charts. Perfect for budget tracking and data organization.', 'intermediate', 'productivity', 15, 12),
('Job Search Strategies', 'Learn how to search for jobs online using Indeed, LinkedIn, and other job boards. Create job alerts, understand job descriptions, and organize your job search effectively.', 'intermediate', 'career', 15, 20),
('Professional Email Communication', 'Take your email skills to the next level. Learn professional email etiquette, how to write effective subject lines, proper greetings/closings, and email management strategies for job searching.', 'intermediate', 'email', 15, 15),
('Cybersecurity & Online Safety', 'Protect yourself online! Learn about strong passwords, identifying scams and phishing emails, safe browsing practices, two-factor authentication, and protecting your personal information.', 'intermediate', 'security', 15, 20),

-- Advanced Classes
('LinkedIn Profile Building', 'Create a professional LinkedIn profile to network and find job opportunities. Learn how to showcase your skills, connect with professionals, join groups, and use LinkedIn for your career.', 'advanced', 'career', 20, 15),
('Resume & Cover Letter Workshop', 'Build a compelling resume and cover letter that gets you noticed. Learn formatting, action verbs, tailoring to job descriptions, and highlighting transferable skills. Receive personalized feedback.', 'advanced', 'career', 20, 10),
('Digital Job Applications', 'Master the online job application process. Learn how to fill out applications, upload documents, create Indeed/LinkedIn profiles, track applications, and follow up professionally.', 'advanced', 'career', 20, 15),

-- Bonus Classes
('Smartphone Basics', 'Get the most out of your smartphone! Learn how to make calls, send text messages, use apps, manage settings, take photos, and stay connected with family and employers.', 'beginner', 'mobile', 10, 15),
('Google Workspace Essentials', 'Learn to use Google tools for productivity. Create documents in Google Docs, store files in Google Drive, manage your schedule with Google Calendar, and collaborate with others.', 'intermediate', 'productivity', 15, 15),
('Video Conferencing for Interviews', 'Prepare for virtual job interviews! Learn how to use Zoom and Microsoft Teams, test your audio/video, share your screen, use chat features, and present yourself professionally online.', 'intermediate', 'career', 15, 12);


