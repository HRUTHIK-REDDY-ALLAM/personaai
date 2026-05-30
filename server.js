require('dotenv').config();

const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
const axios = require('axios');

// ─── Database Pool ───────────────────────────────────────────────────────────
const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});

// ─── Express App ─────────────────────────────────────────────────────────────
const app = express();
app.use(cors());
app.use(express.json({ limit: '50mb' }));

// ─── Groq AI Helper ─────────────────────────────────────────────────────────
async function callGroq(systemPrompt, userMessage) {
  try {
    const response = await axios.post(
      'https://api.groq.com/openai/v1/chat/completions',
      {
        model: 'llama-3.3-70b-versatile',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userMessage },
        ],
        temperature: 0.7,
        max_tokens: 500,
      },
      {
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${process.env.GROQ_API_KEY}`,
        },
      }
    );
    return response.data.choices[0].message.content.trim();
  } catch (error) {
    console.error('Groq API error:', error.response?.data || error.message);
    return null;
  }
}

// ─── Health Check ────────────────────────────────────────────────────────────
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date() });
});

// ─── 1. GET /api/students ────────────────────────────────────────────────────
app.get('/api/students', async (req, res) => {
  try {
    const { standard, division } = req.query;
    let query = 'SELECT * FROM sp_students';
    const conditions = [];
    const values = [];

    if (standard) {
      values.push(standard);
      conditions.push(`standard = $${values.length}`);
    }
    if (division) {
      values.push(division);
      conditions.push(`division = $${values.length}`);
    }

    if (conditions.length > 0) {
      query += ' WHERE ' + conditions.join(' AND ');
    }

    query += ' ORDER BY standard, division, name';

    const result = await pool.query(query, values);
    res.json({ students: result.rows });
  } catch (error) {
    console.error('Error fetching students:', error.message);
    res.status(500).json({ error: 'Failed to fetch students' });
  }
});

// ─── 2. GET /api/students/:id/moments ────────────────────────────────────────
app.get('/api/students/:id/moments', async (req, res) => {
  try {
    const { id } = req.params;

    const studentResult = await pool.query(
      'SELECT name, standard, division FROM sp_students WHERE id = $1',
      [id]
    );

    if (studentResult.rows.length === 0) {
      return res.status(404).json({ error: 'Student not found' });
    }

    const momentsResult = await pool.query(
      `SELECT m.*, s.name AS student_name, s.standard, s.division, st.name AS logged_by_name
       FROM sp_moments m
       JOIN sp_students s ON m.student_id = s.id
       LEFT JOIN sp_staff st ON m.logged_by = st.id
       WHERE m.student_id = $1
       ORDER BY m.logged_at DESC`,
      [id]
    );

    res.json({
      student: studentResult.rows[0],
      moments: momentsResult.rows,
    });
  } catch (error) {
    console.error('Error fetching student moments:', error.message);
    res.status(500).json({ error: 'Failed to fetch student moments' });
  }
});

// ─── 3. GET /api/moments ─────────────────────────────────────────────────────
app.get('/api/moments', async (req, res) => {
  try {
    const { standard, division, month, name } = req.query;

    let query = `
      SELECT m.*, s.name AS student_name, s.standard, s.division,
             st.name AS logged_by_name
      FROM sp_moments m
      JOIN sp_students s ON m.student_id = s.id
      LEFT JOIN sp_staff st ON m.logged_by = st.id
    `;
    const conditions = [];
    const values = [];

    if (standard) {
      values.push(standard);
      conditions.push(`s.standard = $${values.length}`);
    }
    if (division) {
      values.push(division);
      conditions.push(`s.division = $${values.length}`);
    }
    if (month) {
      values.push(month);
      conditions.push(`TO_CHAR(m.logged_at, 'YYYY-MM') = $${values.length}`);
    }
    if (name) {
      values.push(`%${name}%`);
      conditions.push(`s.name ILIKE $${values.length}`);
    }

    if (conditions.length > 0) {
      query += ' WHERE ' + conditions.join(' AND ');
    }

    query += ' ORDER BY m.logged_at DESC';

    const result = await pool.query(query, values);
    res.json({ moments: result.rows });
  } catch (error) {
    console.error('Error fetching moments:', error.message);
    res.status(500).json({ error: 'Failed to fetch moments' });
  }
});

// ─── 4. POST /api/moments ────────────────────────────────────────────────────
app.post('/api/moments', async (req, res) => {
  try {
    const { student_id, logged_by, raw_text, enhanced_text, image_base64, category } = req.body;

    const result = await pool.query(
      `INSERT INTO sp_moments (student_id, logged_by, raw_text, enhanced_text, image_base64, category)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING *`,
      [student_id, logged_by, raw_text, enhanced_text, image_base64, category]
    );

    res.status(201).json({ moment: result.rows[0] });
  } catch (error) {
    console.error('Error creating moment:', error.message);
    res.status(500).json({ error: 'Failed to create moment' });
  }
});

// ─── 5. GET /api/staff ───────────────────────────────────────────────────────
app.get('/api/staff', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM sp_staff ORDER BY role DESC, standard, division'
    );
    res.json({ staff: result.rows });
  } catch (error) {
    console.error('Error fetching staff:', error.message);
    res.status(500).json({ error: 'Failed to fetch staff' });
  }
});

// ─── 6. GET /api/analytics/summary ──────────────────────────────────────────
app.get('/api/analytics/summary', async (req, res) => {
  try {
    const totalMomentsResult = await pool.query(
      'SELECT COUNT(*) AS count FROM sp_moments'
    );
    const totalMoments = parseInt(totalMomentsResult.rows[0].count, 10);

    const todayCountResult = await pool.query(
      "SELECT COUNT(*) AS count FROM sp_moments WHERE logged_at::date = CURRENT_DATE"
    );
    const todayCount = parseInt(todayCountResult.rows[0].count, 10);

    const activeStudentsResult = await pool.query(
      'SELECT COUNT(DISTINCT student_id) AS count FROM sp_moments'
    );
    const activeStudents = parseInt(activeStudentsResult.rows[0].count, 10);

    const byStandardResult = await pool.query(
      `SELECT s.standard, COUNT(*) AS count
       FROM sp_moments m
       JOIN sp_students s ON m.student_id = s.id
       GROUP BY s.standard
       ORDER BY s.standard`
    );

    const topKidsResult = await pool.query(
      `SELECT s.name, COUNT(*) AS count, s.standard, s.division
       FROM sp_moments m
       JOIN sp_students s ON m.student_id = s.id
       GROUP BY s.name, s.standard, s.division
       ORDER BY count DESC
       LIMIT 5`
    );

    res.json({
      total_moments: totalMoments,
      today_count: todayCount,
      active_students: activeStudents,
      by_standard: byStandardResult.rows.map((r) => ({
        standard: r.standard,
        count: parseInt(r.count, 10),
      })),
      top_kids: topKidsResult.rows.map((r) => ({
        name: r.name,
        count: parseInt(r.count, 10),
        standard: r.standard,
        division: r.division,
      })),
    });
  } catch (error) {
    console.error('Error fetching analytics summary:', error.message);
    res.status(500).json({ error: 'Failed to fetch analytics summary' });
  }
});

// ─── 7. POST /api/ai/enhance ────────────────────────────────────────────────
app.post('/api/ai/enhance', async (req, res) => {
  try {
    const { text, student_name, class_info } = req.body;

    const systemPrompt =
      "You are a warm, encouraging play school teacher. Rewrite the teacher's raw activity note into a vivid, heartwarming 2-sentence observation for a child's portfolio. Be specific, celebratory, and age-appropriate. Return only the enhanced text, no extra commentary.";
    const userMessage = `Student: ${student_name}, Class: ${class_info}. Raw note: ${text}`;

    const enhanced = await callGroq(systemPrompt, userMessage);

    res.json({
      enhanced: enhanced || 'This little star had a wonderful day full of learning and laughter!',
    });
  } catch (error) {
    console.error('Error enhancing text:', error.message);
    res.status(500).json({ error: 'Failed to enhance text' });
  }
});

// ─── 8. POST /api/ai/weekly-report ──────────────────────────────────────────
app.post('/api/ai/weekly-report', async (req, res) => {
  try {
    const { moments } = req.body;

    const systemPrompt =
      "You are the principal of SP Play School. Based on the activity log provided, write a warm 150-word weekly newsletter paragraph for parents. Highlight creative moments, class engagement, and give an encouraging closing. Return plain text only.";
    const userMessage = JSON.stringify(moments);

    const report = await callGroq(systemPrompt, userMessage);

    res.json({
      report:
        report ||
        'This week at SP Play School was filled with creativity, joy, and wonderful learning moments for all our little stars!',
    });
  } catch (error) {
    console.error('Error generating weekly report:', error.message);
    res.status(500).json({ error: 'Failed to generate weekly report' });
  }
});

// ─── 9. POST /api/ai/suggest-activities ─────────────────────────────────────
app.post('/api/ai/suggest-activities', async (req, res) => {
  try {
    const { recent_moments, standard, division } = req.body;

    const systemPrompt =
      "You are a creative early-childhood educator. Based on the recent classroom activities provided, suggest exactly 3 fresh, fun activity ideas suitable for play school kids. Return a JSON array of 3 short strings (each under 10 words), no other text.";
    const userMessage = `Class: Standard ${standard}-${division}. Recent activities: ${JSON.stringify(recent_moments)}`;

    const result = await callGroq(systemPrompt, userMessage);

    let suggestions;
    try {
      suggestions = JSON.parse(result);
      if (!Array.isArray(suggestions) || suggestions.length !== 3) {
        throw new Error('Invalid format');
      }
    } catch {
      suggestions = [
        'Finger painting with natural colors',
        'Build a story together',
        'Musical movement game',
      ];
    }

    res.json({ suggestions });
  } catch (error) {
    console.error('Error suggesting activities:', error.message);
    res.status(500).json({ error: 'Failed to suggest activities' });
  }
});

// ─── 10. POST /api/ai/student-portfolio ─────────────────────────────────────
app.post('/api/ai/student-portfolio', async (req, res) => {
  try {
    const { student_name, moments } = req.body;

    const systemPrompt =
      "You are writing a warm end-of-term portfolio summary for a play school child. Based on their logged activities, write 3 sentences: what they explored, what they showed talent in, and an encouraging note for parents. Return plain text only.";
    const userMessage = `Student: ${student_name}. Activities: ${JSON.stringify(moments)}`;

    const portfolioSummary = await callGroq(systemPrompt, userMessage);

    res.json({
      portfolio_summary:
        portfolioSummary ||
        `${student_name} has had a wonderful term exploring many creative and social activities. They showed great enthusiasm and a natural curiosity for learning. We look forward to seeing them grow even more next term!`,
    });
  } catch (error) {
    console.error('Error generating student portfolio:', error.message);
    res.status(500).json({ error: 'Failed to generate student portfolio' });
  }
});

// ─── 11. GET /api/reports ────────────────────────────────────────────────────
app.get('/api/reports', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM sp_reports ORDER BY generated_at DESC'
    );
    res.json({ reports: result.rows });
  } catch (error) {
    console.error('Error fetching reports:', error.message);
    res.status(500).json({ error: 'Failed to fetch reports' });
  }
});

// ─── 12. POST /api/reports ───────────────────────────────────────────────────
app.post('/api/reports', async (req, res) => {
  try {
    const { report_type, generated_for, content } = req.body;

    const result = await pool.query(
      `INSERT INTO sp_reports (report_type, generated_for, content)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [report_type, generated_for, content]
    );

    res.status(201).json({ report: result.rows[0] });
  } catch (error) {
    console.error('Error creating report:', error.message);
    res.status(500).json({ error: 'Failed to create report' });
  }
});

// ─── Start Server ────────────────────────────────────────────────────────────
const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`🚀 SP Play School API server running on port ${PORT}`);
});
