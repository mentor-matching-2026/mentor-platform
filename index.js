const { calculateMatchScore, findBestMatches } = require('./match-engine');
const { getDb } = require('../database/db');

function scoreStudentMentor(studentId, mentorId) {
    const db = getDb();

    const student = db.prepare(`
        SELECT u.id, u.full_name, sp.*
        FROM users u
        JOIN student_profiles sp ON sp.user_id = u.id
        WHERE u.id = ?
    `).get(studentId);

    const mentor = db.prepare(`
        SELECT u.id, u.full_name, mp.*
        FROM users u
        JOIN mentor_profiles mp ON mp.user_id = u.id
        WHERE u.id = ?
    `).get(mentorId);

    if (!student || !mentor) {
        throw new Error('Student or mentor not found');
    }

    const slots = db.prepare(`
        SELECT day_of_week, start_time, end_time
        FROM mentor_availability
        WHERE mentor_id = ? AND is_active = 1
    `).all(mentorId);

    const result = calculateMatchScore(student, mentor, slots);

    db.prepare(`
        INSERT INTO match_scores (student_id, mentor_id, score, features)
        VALUES (?, ?, ?, ?)
        ON CONFLICT(student_id, mentor_id)
        DO UPDATE SET score = excluded.score, features = excluded.features, calculated_at = datetime('now')
    `).run(studentId, mentorId, result.score, JSON.stringify(result.features));

    return result;
}

function getTopMatchesForStudent(studentId, limit = 10) {
    const db = getDb();

    const student = db.prepare(`
        SELECT u.id, u.full_name, sp.*
        FROM users u
        JOIN student_profiles sp ON sp.user_id = u.id
        WHERE u.id = ?
    `).get(studentId);

    if (!student) {
        throw new Error('Student not found');
    }

    const mentors = db.prepare(`
        SELECT u.id, u.full_name, mp.*
        FROM users u
        JOIN mentor_profiles mp ON mp.user_id = u.id
        WHERE u.role = 'mentor' AND mp.is_available = 1
    `).all();

    const results = [];
    for (const mentor of mentors) {
        const slots = db.prepare(`
            SELECT day_of_week, start_time, end_time
            FROM mentor_availability
            WHERE mentor_id = ? AND is_active = 1
        `).all(mentor.id);

        const result = calculateMatchScore(student, mentor, slots);
        results.push({
            mentor_id: mentor.id,
            mentor_name: mentor.full_name,
            score: result.score,
            specializations: mentor.specializations,
            rating: mentor.rating,
        });

        db.prepare(`
            INSERT INTO match_scores (student_id, mentor_id, score, features)
            VALUES (?, ?, ?, ?)
            ON CONFLICT(student_id, mentor_id)
            DO UPDATE SET score = excluded.score, features = excluded.features, calculated_at = datetime('now')
        `).run(studentId, mentor.id, result.score, JSON.stringify(result.features));
    }

    results.sort((a, b) => b.score - a.score);
    return results.slice(0, limit);
}

function getCachedMatches(studentId) {
    const db = getDb();
    return db.prepare(`
        SELECT ms.*, u.full_name as mentor_name
        FROM match_scores ms
        JOIN users u ON u.id = ms.mentor_id
        WHERE ms.student_id = ?
        ORDER BY ms.score DESC
    `).all(studentId);
}

module.exports = {
    scoreStudentMentor,
    getTopMatchesForStudent,
    getCachedMatches,
};
