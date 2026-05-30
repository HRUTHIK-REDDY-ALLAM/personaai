-- ============================================================
-- SP Play School - Complete PostgreSQL Schema & Seed Data
-- Generated: 2026-05-30
-- Description: Full schema for SP Play School activity tracker
--              with 5 tables, 10 staff, 135 students, 25 moments
-- ============================================================

-- ============================================================
-- 1. DROP EXISTING TABLES (in dependency order)
-- ============================================================
DROP TABLE IF EXISTS sp_reports CASCADE;
DROP TABLE IF EXISTS sp_moments CASCADE;
DROP TABLE IF EXISTS sp_students CASCADE;
DROP TABLE IF EXISTS sp_staff CASCADE;
DROP TABLE IF EXISTS sp_school_config CASCADE;

-- ============================================================
-- 2. CREATE TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS sp_school_config (
  id SERIAL PRIMARY KEY,
  school_name TEXT DEFAULT 'SP Play School',
  principal_name TEXT DEFAULT 'Dr. Anand Kumar',
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sp_staff (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT CHECK(role IN ('teacher','principal')) DEFAULT 'teacher',
  standard INTEGER CHECK(standard IN (1,2,3)),
  division CHAR(1) CHECK(division IN ('A','B','C')),
  email TEXT UNIQUE,
  avatar_emoji TEXT DEFAULT '👩🏫',
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sp_students (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  standard INTEGER NOT NULL CHECK(standard IN (1,2,3)),
  division CHAR(1) NOT NULL CHECK(division IN ('A','B','C')),
  dob DATE,
  parent_name TEXT,
  parent_phone TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sp_moments (
  id SERIAL PRIMARY KEY,
  student_id INTEGER REFERENCES sp_students(id) ON DELETE CASCADE,
  logged_by INTEGER REFERENCES sp_staff(id),
  raw_text TEXT NOT NULL,
  enhanced_text TEXT,
  image_base64 TEXT,
  category TEXT DEFAULT 'general',
  ai_tags TEXT[],
  logged_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sp_reports (
  id SERIAL PRIMARY KEY,
  report_type TEXT CHECK(report_type IN ('weekly','monthly','student_portfolio')),
  generated_for TEXT,
  content TEXT NOT NULL,
  generated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- 3. SEED: sp_school_config
-- ============================================================

INSERT INTO sp_school_config (school_name, principal_name)
VALUES ('SP Play School', 'Dr. Anand Kumar');

-- ============================================================
-- 4. SEED: sp_staff (10 rows)
-- ============================================================

INSERT INTO sp_staff (name, role, standard, division, email, avatar_emoji) VALUES
('Sunita Sharma',    'teacher',   1, 'A', 'sunita.sharma@spplay.edu',    '👩🏫'),
('Rajesh Iyer',      'teacher',   1, 'B', 'rajesh.iyer@spplay.edu',      '👨🏫'),
('Meenakshi Pillai', 'teacher',   1, 'C', 'meenakshi.pillai@spplay.edu', '👩🏫'),
('Vikram Nair',      'teacher',   2, 'A', 'vikram.nair@spplay.edu',      '👨🏫'),
('Deepa Kulkarni',   'teacher',   2, 'B', 'deepa.kulkarni@spplay.edu',   '👩🏫'),
('Arun Menon',       'teacher',   2, 'C', 'arun.menon@spplay.edu',       '👨🏫'),
('Kavitha Rajan',    'teacher',   3, 'A', 'kavitha.rajan@spplay.edu',    '👩🏫'),
('Suresh Patil',     'teacher',   3, 'B', 'suresh.patil@spplay.edu',     '👨🏫'),
('Lakshmi Venkatesh','teacher',   3, 'C', 'lakshmi.venkatesh@spplay.edu','👩🏫'),
('Dr. Anand Kumar',  'principal', NULL, NULL, 'anand.kumar@spplay.edu',  '🎓');

-- ============================================================
-- 5. SEED: sp_students (135 students, 9 classes × 15 students)
--    IDs are sequential: 1A=1-15, 1B=16-30, 1C=31-45,
--    2A=46-60, 2B=61-75, 2C=76-90,
--    3A=91-105, 3B=106-120, 3C=121-135
-- ============================================================

-- ----- Standard 1, Division A (IDs 1-15) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Aarav Sharma',     1, 'A', '2020-07-14', 'Mr. Rajesh Sharma',      '+91-9876543201'),
('Priya Patel',      1, 'A', '2020-03-22', 'Mrs. Meena Patel',       '+91-9876543202'),
('Harsh Verma',      1, 'A', '2019-11-05', 'Mr. Sunil Verma',        '+91-9876543203'),
('Kirthi Reddy',     1, 'A', '2021-01-18', 'Mrs. Lakshmi Reddy',     '+91-9876543204'),
('Raksha Singh',     1, 'A', '2020-09-30', 'Mr. Vikram Singh',       '+91-9876543205'),
('Meera Nair',       1, 'A', '2019-06-12', 'Mrs. Deepa Nair',        '+91-9876543206'),
('Arjun Kumar',      1, 'A', '2021-04-25', 'Mr. Ramesh Kumar',       '+91-9876543207'),
('Sneha Rao',        1, 'A', '2020-12-08', 'Mrs. Sunitha Rao',       '+91-9876543208'),
('Rohan Gupta',      1, 'A', '2019-08-19', 'Mr. Anil Gupta',         '+91-9876543209'),
('Ananya Das',       1, 'A', '2021-02-14', 'Mrs. Priya Das',         '+91-9876543210'),
('Vivaan Shah',      1, 'A', '2020-05-07', 'Mr. Hitesh Shah',        '+91-9876543211'),
('Diya Iyer',        1, 'A', '2019-10-23', 'Mrs. Radha Iyer',        '+91-9876543212'),
('Ishaan Mehta',     1, 'A', '2021-06-01', 'Mr. Prakash Mehta',      '+91-9876543213'),
('Nisha Pillai',     1, 'A', '2020-01-16', 'Mrs. Kavitha Pillai',    '+91-9876543214'),
('Kabir Joshi',      1, 'A', '2019-04-28', 'Mr. Mohan Joshi',        '+91-9876543215');

-- ----- Standard 1, Division B (IDs 16-30) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Tara Bose',        1, 'B', '2020-08-11', 'Mrs. Anita Bose',        '+91-9876543216'),
('Dev Kapoor',       1, 'B', '2019-12-03', 'Mr. Rahul Kapoor',       '+91-9876543217'),
('Pooja Mishra',     1, 'B', '2021-03-19', 'Mrs. Savita Mishra',     '+91-9876543218'),
('Riya Chatterjee',  1, 'B', '2020-06-27', 'Mr. Sourav Chatterjee',  '+91-9876543219'),
('Sai Krishnan',     1, 'B', '2019-09-15', 'Mr. Venkat Krishnan',    '+91-9876543220'),
('Anika Sinha',      1, 'B', '2021-05-04', 'Mrs. Neeta Sinha',       '+91-9876543221'),
('Vihaan Patil',     1, 'B', '2020-02-20', 'Mr. Sachin Patil',       '+91-9876543222'),
('Zara Ahmed',       1, 'B', '2019-07-08', 'Mrs. Farhana Ahmed',     '+91-9876543223'),
('Neil Malhotra',    1, 'B', '2021-01-26', 'Mr. Ashok Malhotra',     '+91-9876543224'),
('Shreya Nair',      1, 'B', '2020-10-13', 'Mrs. Geeta Nair',        '+91-9876543225'),
('Aryan Pant',       1, 'B', '2019-05-31', 'Mr. Deepak Pant',        '+91-9876543226'),
('Kavya Venkat',     1, 'B', '2021-04-17', 'Mrs. Padma Venkat',      '+91-9876543227'),
('Ritik Choudhary',  1, 'B', '2020-11-09', 'Mr. Ganesh Choudhary',   '+91-9876543228'),
('Simran Kaur',      1, 'B', '2019-03-14', 'Mrs. Harpreet Kaur',     '+91-9876543229'),
('Mahi Agarwal',     1, 'B', '2020-07-22', 'Mr. Sanjay Agarwal',     '+91-9876543230');

-- ----- Standard 1, Division C (IDs 31-45) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Aditi Bhatt',      1, 'C', '2021-02-05', 'Mrs. Nirmala Bhatt',     '+91-9876543231'),
('Yash Saxena',      1, 'C', '2020-04-18', 'Mr. Vijay Saxena',       '+91-9876543232'),
('Pari Dubey',       1, 'C', '2019-08-29', 'Mrs. Rekha Dubey',       '+91-9876543233'),
('Krish Tiwari',     1, 'C', '2021-06-14', 'Mr. Manoj Tiwari',       '+91-9876543234'),
('Avni Jain',        1, 'C', '2020-01-07', 'Mrs. Shalini Jain',      '+91-9876543235'),
('Rehan Khan',       1, 'C', '2019-11-21', 'Mr. Imran Khan',         '+91-9876543236'),
('Tanvi Pillai',     1, 'C', '2020-09-03', 'Mrs. Anuradha Pillai',   '+91-9876543237'),
('Siddharth Rao',    1, 'C', '2021-03-28', 'Mr. Naresh Rao',         '+91-9876543238'),
('Aanya Sharma',     1, 'C', '2019-06-16', 'Mrs. Pooja Sharma',      '+91-9876543239'),
('Raunak Srivastava',1, 'C', '2020-12-24', 'Mr. Alok Srivastava',    '+91-9876543240'),
('Isha Desai',       1, 'C', '2019-10-10', 'Mrs. Bhavna Desai',      '+91-9876543241'),
('Arpit Garg',       1, 'C', '2021-05-19', 'Mr. Pankaj Garg',        '+91-9876543242'),
('Swara Naik',       1, 'C', '2020-03-06', 'Mrs. Vaishali Naik',     '+91-9876543243'),
('Dhruv Chauhan',    1, 'C', '2019-07-23', 'Mr. Bharat Chauhan',     '+91-9876543244'),
('Prisha Bajaj',     1, 'C', '2020-11-15', 'Mrs. Ritu Bajaj',        '+91-9876543245');

-- ----- Standard 2, Division A (IDs 46-60) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Shaurya Pandey',   2, 'A', '2019-04-09', 'Mr. Rakesh Pandey',      '+91-9876543246'),
('Reet Singh',       2, 'A', '2020-08-25', 'Mr. Jaspreet Singh',     '+91-9876543247'),
('Laksh Verma',      2, 'A', '2021-01-12', 'Mr. Pawan Verma',        '+91-9876543248'),
('Myra Kulkarni',    2, 'A', '2019-09-28', 'Mrs. Snehal Kulkarni',   '+91-9876543249'),
('Veer Rastogi',     2, 'A', '2020-06-04', 'Mr. Amit Rastogi',       '+91-9876543250'),
('Kiara Nair',       2, 'A', '2021-03-17', 'Mrs. Revathi Nair',      '+91-9876543251'),
('Ayan Hussain',     2, 'A', '2019-12-30', 'Mr. Nadeem Hussain',     '+91-9876543252'),
('Navya Reddy',      2, 'A', '2020-05-21', 'Mrs. Swapna Reddy',      '+91-9876543253'),
('Samar Tripathi',   2, 'A', '2019-07-14', 'Mr. Ashish Tripathi',    '+91-9876543254'),
('Trisha Sharma',    2, 'A', '2021-06-08', 'Mrs. Anuja Sharma',      '+91-9876543255'),
('Hriday Joshi',     2, 'A', '2020-02-19', 'Mr. Sudhir Joshi',       '+91-9876543256'),
('Palak Mehta',      2, 'A', '2019-10-06', 'Mrs. Shilpa Mehta',      '+91-9876543257'),
('Arnav Patel',      2, 'A', '2020-04-30', 'Mr. Ketan Patel',        '+91-9876543258'),
('Sanya Kapoor',     2, 'A', '2021-02-23', 'Mrs. Ritika Kapoor',     '+91-9876543259'),
('Abhi Das',         2, 'A', '2019-11-11', 'Mr. Tapan Das',          '+91-9876543260');

-- ----- Standard 2, Division B (IDs 61-75) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Mira Iyer',        2, 'B', '2020-03-15', 'Mrs. Lalitha Iyer',      '+91-9876543261'),
('Dhruvik Shah',     2, 'B', '2019-08-07', 'Mr. Nirav Shah',         '+91-9876543262'),
('Neha Mishra',      2, 'B', '2021-05-26', 'Mrs. Usha Mishra',       '+91-9876543263'),
('Raghav Sinha',     2, 'B', '2020-01-03', 'Mr. Prabhat Sinha',      '+91-9876543264'),
('Aishwarya Pillai', 2, 'B', '2019-06-19', 'Mrs. Sarala Pillai',     '+91-9876543265'),
('Kritan Pant',      2, 'B', '2020-10-28', 'Mr. Govind Pant',        '+91-9876543266'),
('Riyana Bose',      2, 'B', '2021-04-11', 'Mrs. Mitali Bose',       '+91-9876543267'),
('Parth Mathur',     2, 'B', '2019-09-22', 'Mr. Dinesh Mathur',      '+91-9876543268'),
('Adithi Menon',     2, 'B', '2020-07-05', 'Mrs. Sujatha Menon',     '+91-9876543269'),
('Arsh Tandon',      2, 'B', '2021-01-30', 'Mr. Rajeev Tandon',      '+91-9876543270'),
('Lavanya Naidu',    2, 'B', '2019-05-13', 'Mrs. Kamala Naidu',      '+91-9876543271'),
('Rudra Kumar',      2, 'B', '2020-12-17', 'Mr. Harish Kumar',       '+91-9876543272'),
('Preethi Mohan',    2, 'B', '2019-03-26', 'Mrs. Vijaya Mohan',      '+91-9876543273'),
('Shlok Doshi',      2, 'B', '2020-09-09', 'Mr. Jayesh Doshi',       '+91-9876543274'),
('Anu Varma',        2, 'B', '2021-06-20', 'Mrs. Indira Varma',      '+91-9876543275');

-- ----- Standard 2, Division C (IDs 76-90) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Vedant Khanna',    2, 'C', '2020-04-02', 'Mr. Saurabh Khanna',     '+91-9876543276'),
('Sanya Hegde',      2, 'C', '2019-11-18', 'Mrs. Vasudha Hegde',     '+91-9876543277'),
('Kunal Pawar',      2, 'C', '2021-02-09', 'Mr. Pramod Pawar',       '+91-9876543278'),
('Ridhi Jain',       2, 'C', '2020-06-24', 'Mrs. Mamta Jain',        '+91-9876543279'),
('Avi Sood',         2, 'C', '2019-08-15', 'Mr. Rajiv Sood',         '+91-9876543280'),
('Jasmine Chawla',   2, 'C', '2020-01-28', 'Mrs. Sunita Chawla',     '+91-9876543281'),
('Manas Ahluwalia',  2, 'C', '2021-05-11', 'Mr. Rohit Ahluwalia',    '+91-9876543282'),
('Divya Negi',       2, 'C', '2019-10-04', 'Mrs. Pushpa Negi',       '+91-9876543283'),
('Sahaj Walia',      2, 'C', '2020-03-20', 'Mr. Tarun Walia',        '+91-9876543284'),
('Prerna Thakur',    2, 'C', '2019-07-31', 'Mrs. Asha Thakur',       '+91-9876543285'),
('Armaan Ali',       2, 'C', '2021-04-06', 'Mr. Farhan Ali',         '+91-9876543286'),
('Tanishka Roy',     2, 'C', '2020-11-22', 'Mrs. Suchitra Roy',      '+91-9876543287'),
('Neel Ghosh',       2, 'C', '2019-06-08', 'Mr. Debashish Ghosh',    '+91-9876543288'),
('Esha Sharma',      2, 'C', '2020-09-14', 'Mrs. Neelam Sharma',     '+91-9876543289'),
('Vivek Batra',      2, 'C', '2021-03-03', 'Mr. Suresh Batra',       '+91-9876543290');

-- ----- Standard 3, Division A (IDs 91-105) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Sameer Agnihotri',  3, 'A', '2019-05-17', 'Mr. Devendra Agnihotri', '+91-9876543291'),
('Roshni Pillai',     3, 'A', '2020-02-08', 'Mrs. Jayashree Pillai',  '+91-9876543292'),
('Karan Bansal',      3, 'A', '2019-09-29', 'Mr. Narender Bansal',    '+91-9876543293'),
('Anushka Tiwari',    3, 'A', '2021-01-04', 'Mrs. Seema Tiwari',      '+91-9876543294'),
('Rahul Nair',        3, 'A', '2020-07-21', 'Mr. Shyam Nair',         '+91-9876543295'),
('Deepti Raghunathan',3, 'A', '2019-12-13', 'Mr. Mohan Raghunathan',  '+91-9876543296'),
('Abhishek Jha',      3, 'A', '2020-04-06', 'Mr. Sanjay Jha',         '+91-9876543297'),
('Nandini Prabhu',    3, 'A', '2021-06-25', 'Mrs. Hema Prabhu',       '+91-9876543298'),
('Gaurav Singhania',  3, 'A', '2019-08-11', 'Mr. Rajeev Singhania',   '+91-9876543299'),
('Rashmi Hegde',      3, 'A', '2020-10-30', 'Mrs. Vidya Hegde',       '+91-9876543300'),
('Satvik Anand',      3, 'A', '2019-03-19', 'Mr. Keshav Anand',       '+91-9876543301'),
('Charu Gupta',       3, 'A', '2020-06-14', 'Mrs. Sunita Gupta',      '+91-9876543302'),
('Pranav Lal',        3, 'A', '2021-02-27', 'Mr. Brij Lal',           '+91-9876543303'),
('Swathi Rajan',      3, 'A', '2019-11-08', 'Mrs. Malini Rajan',      '+91-9876543304'),
('Mihir Bakshi',      3, 'A', '2020-05-16', 'Mr. Arup Bakshi',        '+91-9876543305');

-- ----- Standard 3, Division B (IDs 106-120) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Vinay Thakkar',     3, 'B', '2019-04-23', 'Mr. Hemant Thakkar',     '+91-9876543306'),
('Ankita Ghosh',      3, 'B', '2020-08-09', 'Mrs. Aparajita Ghosh',   '+91-9876543307'),
('Sumit Malhotra',    3, 'B', '2021-01-15', 'Mr. Rajan Malhotra',     '+91-9876543308'),
('Shreya Chakladar',  3, 'B', '2019-10-27', 'Mrs. Debjani Chakladar', '+91-9876543309'),
('Tarun Vaidya',      3, 'B', '2020-03-12', 'Mr. Mahesh Vaidya',      '+91-9876543310'),
('Poornima Iyer',     3, 'B', '2019-07-04', 'Mrs. Kamakshi Iyer',     '+91-9876543311'),
('Nakul Sood',        3, 'B', '2021-05-20', 'Mr. Prem Sood',          '+91-9876543312'),
('Amrita Sengupta',   3, 'B', '2020-11-06', 'Mrs. Subhra Sengupta',   '+91-9876543313'),
('Devraj Hazarika',   3, 'B', '2019-06-28', 'Mr. Bipul Hazarika',     '+91-9876543314'),
('Subhashree Patra',  3, 'B', '2020-01-19', 'Mrs. Sarojini Patra',    '+91-9876543315'),
('Anuj Raut',         3, 'B', '2019-09-05', 'Mr. Suhas Raut',         '+91-9876543316'),
('Swapna Tambe',      3, 'B', '2021-04-14', 'Mrs. Vaishali Tambe',    '+91-9876543317'),
('Nilesh Deore',      3, 'B', '2020-07-26', 'Mr. Shivaji Deore',      '+91-9876543318'),
('Bhavana Shirke',    3, 'B', '2019-12-18', 'Mrs. Lalita Shirke',     '+91-9876543319'),
('Harshal Patil',     3, 'B', '2020-05-03', 'Mr. Ganpat Patil',       '+91-9876543320');

-- ----- Standard 3, Division C (IDs 121-135) -----
INSERT INTO sp_students (name, standard, division, dob, parent_name, parent_phone) VALUES
('Santosh Pillai',              3, 'C', '2019-03-08', 'Mr. Gopal Pillai',             '+91-9876543321'),
('Kavitha Nambiar',             3, 'C', '2020-09-24', 'Mrs. Sarada Nambiar',           '+91-9876543322'),
('Suresh Moorthi',              3, 'C', '2021-02-16', 'Mr. Shankar Moorthi',           '+91-9876543323'),
('Latha Subramanian',           3, 'C', '2019-08-03', 'Mr. Venkatesh Subramanian',     '+91-9876543324'),
('Dinesh Rajan',                3, 'C', '2020-04-19', 'Mr. Kumar Rajan',               '+91-9876543325'),
('Usha Krishnaswamy',           3, 'C', '2019-11-27', 'Mrs. Vani Krishnaswamy',        '+91-9876543326'),
('Muthukumar Swamy',            3, 'C', '2021-06-10', 'Mr. Palani Swamy',              '+91-9876543327'),
('Saraswathi Venkat',           3, 'C', '2020-01-22', 'Mrs. Parvathi Venkat',          '+91-9876543328'),
('Balasubramanian Iyengar',     3, 'C', '2019-07-15', 'Mr. Srinivasan Iyengar',        '+91-9876543329'),
('Vijayalakshmi Narayanan',     3, 'C', '2020-10-08', 'Mrs. Kamala Narayanan',          '+91-9876543330'),
('Ramesh Babu',                 3, 'C', '2019-05-25', 'Mr. Subramaniam Babu',          '+91-9876543331'),
('Indira Sundaram',             3, 'C', '2021-03-14', 'Mrs. Meenakshi Sundaram',       '+91-9876543332'),
('Selvam Palani',               3, 'C', '2020-06-29', 'Mr. Murugan Palani',            '+91-9876543333'),
('Meenakshi Arumugam',          3, 'C', '2019-12-05', 'Mrs. Lakshmi Arumugam',         '+91-9876543334'),
('Gokul Balaji',                3, 'C', '2020-08-17', 'Mr. Senthil Balaji',            '+91-9876543335');

-- ============================================================
-- 6. SEED: sp_moments (25 sample entries, Jan-May 2025)
-- ============================================================

INSERT INTO sp_moments (student_id, logged_by, raw_text, enhanced_text, category, ai_tags, logged_at) VALUES
-- January 2025
(1,  1, 'Aarav built an intricate block tower and explained the structure to his friends',
     'Aarav demonstrated exceptional spatial reasoning by constructing a multi-level block tower. He confidently explained his design choices to peers, showing strong communication skills.',
     'creative', ARRAY['building', 'spatial-reasoning', 'communication', 'leadership'], '2025-01-08 09:30:00'),

(2,  1, 'Priya sang the alphabet song perfectly during morning assembly',
     'Priya delivered a confident and pitch-perfect rendition of the alphabet song during morning assembly, earning applause from her classmates.',
     'academic', ARRAY['singing', 'language', 'confidence', 'performance'], '2025-01-12 08:45:00'),

(3,  1, 'Harsh drew a detailed dinosaur with vibrant crayon colors',
     'Harsh created an impressively detailed dinosaur illustration using multiple crayon colors, demonstrating fine motor skills and creative expression.',
     'art', ARRAY['drawing', 'fine-motor', 'creativity', 'dinosaurs'], '2025-01-18 10:15:00'),

(16, 2, 'Tara helped a new student find the classroom and shared her crayons',
     'Tara showed exceptional empathy and social awareness by guiding a new student around the school and generously sharing her art supplies.',
     'social', ARRAY['empathy', 'sharing', 'kindness', 'social-skills'], '2025-01-22 11:00:00'),

(46, 4, 'Shaurya completed the 20-piece jigsaw puzzle independently for the first time',
     'Shaurya achieved a significant milestone by independently completing a 20-piece jigsaw puzzle, demonstrating improved problem-solving and persistence.',
     'academic', ARRAY['puzzle', 'problem-solving', 'persistence', 'milestone'], '2025-01-28 14:20:00'),

-- February 2025
(37, 3, 'Tanvi painted a beautiful sunset landscape with watercolors',
     'Tanvi created a stunning watercolor landscape depicting a sunset with gradient color blending, showing advanced artistic sensibility for her age.',
     'art', ARRAY['painting', 'watercolors', 'landscape', 'color-blending'], '2025-02-03 10:00:00'),

(61, 5, 'Mira led a group of friends in an organized game of Simon Says during recess',
     'Mira demonstrated natural leadership by organizing and leading a game of Simon Says, managing rules fairly and keeping all participants engaged.',
     'social', ARRAY['leadership', 'games', 'social-skills', 'organization'], '2025-02-07 12:30:00'),

(91, 7, 'Sameer wrote his first complete sentence independently: "I love my school"',
     'Sameer achieved a literacy milestone by composing his first independent sentence with proper capitalization and spacing.',
     'academic', ARRAY['writing', 'literacy', 'milestone', 'language-development'], '2025-02-12 09:15:00'),

(22, 2, 'Vihaan climbed the jungle gym to the top for the first time and cheered loudly',
     'Vihaan conquered his earlier hesitation and climbed to the top of the jungle gym, celebrating with joy and boosting his physical confidence.',
     'physical', ARRAY['climbing', 'physical-development', 'confidence', 'gross-motor'], '2025-02-18 11:45:00'),

(76, 6, 'Vedant created a pattern with colored beads: red-blue-red-blue perfectly alternating',
     'Vedant demonstrated strong pattern recognition by creating a flawless alternating color pattern with beads, indicating readiness for early math concepts.',
     'academic', ARRAY['patterns', 'math-readiness', 'fine-motor', 'focus'], '2025-02-24 10:30:00'),

-- March 2025
(106, 8, 'Vinay narrated a story about a friendly dragon to the entire class',
     'Vinay captivated his classmates with an original story about a friendly dragon, demonstrating imagination, narrative structure, and public speaking skills.',
     'creative', ARRAY['storytelling', 'imagination', 'public-speaking', 'narrative'], '2025-03-04 09:45:00'),

(9,  1, 'Rohan shared his lunch with a classmate who forgot their tiffin box',
     'Rohan displayed remarkable generosity and empathy by voluntarily sharing his lunch with a classmate in need without being prompted.',
     'social', ARRAY['sharing', 'empathy', 'generosity', 'kindness'], '2025-03-10 13:00:00'),

(55, 4, 'Trisha identified and named 10 different flowers in the school garden',
     'Trisha showed impressive observational skills and botanical knowledge by correctly identifying ten different flower species during the garden walk.',
     'academic', ARRAY['nature', 'observation', 'vocabulary', 'science'], '2025-03-14 10:45:00'),

(121, 9, 'Santosh performed a traditional folk dance during cultural day',
     'Santosh delivered an energetic and well-coordinated traditional folk dance performance, showcasing rhythm, cultural awareness, and stage confidence.',
     'creative', ARRAY['dance', 'culture', 'performance', 'rhythm'], '2025-03-19 14:00:00'),

(33, 3, 'Pari counted from 1 to 50 without any mistakes during math circle',
     'Pari demonstrated strong numerical fluency by counting flawlessly from 1 to 50, showing excellent concentration and number sequence mastery.',
     'academic', ARRAY['counting', 'math', 'concentration', 'milestone'], '2025-03-25 09:30:00'),

-- April 2025
(68, 5, 'Parth organized his classmates to clean up the art supplies without being asked',
     'Parth showed initiative and responsibility by spontaneously organizing a cleanup effort, delegating tasks to peers and ensuring all supplies were properly stored.',
     'social', ARRAY['responsibility', 'initiative', 'leadership', 'cleanup'], '2025-04-02 15:00:00'),

(95, 7, 'Rahul ran the fastest during the mini sports day 50-meter dash',
     'Rahul won the 50-meter dash at the mini sports day, demonstrating excellent speed, coordination, and competitive spirit.',
     'physical', ARRAY['running', 'sports', 'speed', 'competition'], '2025-04-08 11:30:00'),

(11, 1, 'Vivaan made a paper airplane that flew across the entire classroom',
     'Vivaan designed and folded a paper airplane that achieved impressive flight distance, demonstrating understanding of basic aerodynamics and fine motor precision.',
     'creative', ARRAY['paper-craft', 'engineering', 'fine-motor', 'physics'], '2025-04-14 10:15:00'),

(82, 6, 'Manas planted a seed in a cup and watered it every day, documenting its growth with drawings',
     'Manas undertook a week-long plant growth observation project, carefully watering his seedling daily and creating detailed growth stage drawings.',
     'academic', ARRAY['science', 'observation', 'documentation', 'nature', 'responsibility'], '2025-04-18 09:00:00'),

(112, 8, 'Nakul built a bridge with popsicle sticks that held the weight of three toy cars',
     'Nakul engineered an impressively sturdy bridge using popsicle sticks and glue, successfully testing its load-bearing capacity with multiple toy cars.',
     'creative', ARRAY['engineering', 'building', 'problem-solving', 'STEM'], '2025-04-23 14:30:00'),

-- May 2025
(25, 2, 'Shreya taught her classmate how to tie shoelaces during free time',
     'Shreya demonstrated patience and peer teaching skills by successfully guiding a classmate through the shoelace-tying process.',
     'social', ARRAY['peer-teaching', 'patience', 'fine-motor', 'helpfulness'], '2025-05-02 12:00:00'),

(50, 4, 'Veer balanced on one foot for 30 seconds during the yoga session',
     'Veer achieved excellent balance and body control during yoga, holding the tree pose for 30 seconds, showing significant improvement in coordination.',
     'physical', ARRAY['yoga', 'balance', 'coordination', 'body-awareness'], '2025-05-08 08:30:00'),

(100, 7, 'Rashmi composed a short poem about rain and recited it to the class',
     'Rashmi wrote an original four-line poem about rain with simple rhyming couplets and delivered it with clear enunciation and expression.',
     'creative', ARRAY['poetry', 'writing', 'recitation', 'language-arts'], '2025-05-14 10:00:00'),

(130, 9, 'Vijayalakshmi helped organize the classroom library by sorting books by color',
     'Vijayalakshmi took initiative in organizing the classroom library, creating a visually appealing color-coded sorting system for all books.',
     'social', ARRAY['organization', 'initiative', 'sorting', 'responsibility'], '2025-05-20 11:15:00'),

(88, 6, 'Neel discovered and excitedly showed everyone a caterpillar in the garden',
     'Neel displayed keen observational skills and enthusiasm for nature by discovering a caterpillar, then eagerly sharing his find and asking questions about metamorphosis.',
     'general', ARRAY['nature', 'curiosity', 'observation', 'science', 'enthusiasm'], '2025-05-26 10:45:00');

-- ============================================================
-- END OF SCHEMA & SEED DATA
-- ============================================================
