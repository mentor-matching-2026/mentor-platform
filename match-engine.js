const {
    WEIGHTS,
    calcSphereMatch,
    calcGoalMatch,
    calcFormatMatch,
    calcExperienceLevelMatch,
    calcTimeAvailability,
    calcRatingBonus,
} = require('./features');

function calculateMatchScore(student, mentor, mentorSlots) {
    const sphereScore = calcSphereMatch(
        parseJSON(student.interests),
        parseJSON(mentor.specializations)
    );

    const goalScore = calcGoalMatch(
        parseJSON(student.goals),
        parseJSON(mentor.specializations)
    );

    const formatScore = calcFormatMatch(
        null,
        parseJSON(mentor.formats)
    );

    const expScore = calcExperienceLevelMatch(
        student.experience_level,
        mentor.experience_years
    );

    const timeScore = calcTimeAvailability(
        mentorSlots || [],
        []
    );

    const ratingScore = calcRatingBonus(
        mentor.rating || 0,
        mentor.completed_contracts || 0
    );

    const featureScores = {
        sphere_match: Math.round(sphereScore * 10) / 10,
        goal_match: Math.round(goalScore * 10) / 10,
        format_match: Math.round(formatScore * 10) / 10,
        experience_match: Math.round(expScore * 10) / 10,
        time_match: Math.round(timeScore * 10) / 10,
        rating_bonus: Math.round(ratingScore * 10) / 10,
    };

    const rawScore =
        featureScores.sphere_match * WEIGHTS.sphere_match +
        featureScores.goal_match * WEIGHTS.goal_match +
        featureScores.format_match * WEIGHTS.format_match +
        featureScores.experience_match * WEIGHTS.experience_level +
        featureScores.time_match * WEIGHTS.time_availability +
        featureScores.rating_bonus * WEIGHTS.rating_bonus;

    const finalScore = Math.round(Math.min(100, Math.max(0, rawScore)));

    return {
        score: finalScore,
        features: featureScores,
    };
}

function findBestMatches(student, mentors, limit = 10) {
    const results = [];

    for (const mentor of mentors) {
        const slots = mentor.availability || [];
        const result = calculateMatchScore(student, mentor, slots);
        results.push({
            mentor_id: mentor.id,
            mentor_name: mentor.full_name || mentor.user_name,
            score: result.score,
            features: result.features,
        });
    }

    results.sort((a, b) => b.score - a.score);
    return results.slice(0, limit);
}

function parseJSON(value) {
    if (!value) return [];
    if (Array.isArray(value)) return value;
    try {
        return JSON.parse(value);
    } catch {
        return [];
    }
}

module.exports = { calculateMatchScore, findBestMatches, parseJSON };
