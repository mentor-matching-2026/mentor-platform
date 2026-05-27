const WEIGHTS = {
    sphere_match: 0.35,
    goal_match: 0.20,
    format_match: 0.15,
    experience_level: 0.10,
    time_availability: 0.10,
    rating_bonus: 0.10,
};

function jaccardSimilarity(setA, setB) {
    if (!setA || !setB || setA.length === 0 || setB.length === 0) return 0;
    const a = new Set(setA);
    const b = new Set(setB);
    const intersection = new Set([...a].filter(x => b.has(x)));
    const union = new Set([...a, ...b]);
    return intersection.size / union.size;
}

function calcSphereMatch(studentInterests, mentorSpecializations) {
    return jaccardSimilarity(studentInterests, mentorSpecializations) * 100;
}

function calcGoalMatch(studentGoals, mentorSpecializations) {
    const goalSphereMap = {
        'career_switch': ['data_science', 'web_dev', 'ml', 'product_mgmt', 'architecture'],
        'skill_up': ['web_dev', 'ml', 'design', 'ux', 'python', 'frontend'],
        'project_help': ['web_dev', 'ml', 'data_science', 'startups', 'product_mgmt'],
    };

    if (!studentGoals || studentGoals.length === 0) return 50;

    const matchedSpheres = new Set();
    for (const goal of studentGoals) {
        const spheres = goalSphereMap[goal] || [];
        for (const s of spheres) {
            matchedSpheres.add(s);
        }
    }

    const goalRelevantSpheres = Array.from(matchedSpheres);
    return jaccardSimilarity(goalRelevantSpheres, mentorSpecializations) * 100;
}

function calcFormatMatch(studentPreferredFormat, mentorFormats) {
    if (!studentPreferredFormat) return 75;
    if (!mentorFormats || mentorFormats.length === 0) return 50;

    const studentFormat = Array.isArray(studentPreferredFormat)
        ? studentPreferredFormat
        : [studentPreferredFormat];

    return jaccardSimilarity(studentFormat, mentorFormats) * 100;
}

function calcExperienceLevelMatch(studentLevel, mentorYears) {
    const levelMap = { 'beginner': 1, 'intermediate': 2, 'advanced': 3 };
    const sl = levelMap[studentLevel] || 0;
    const my = mentorYears || 0;

    if (sl === 0) return 50;
    if (my === 0) return 30;

    if (sl === 1 && my >= 3 && my <= 6) return 90;
    if (sl === 1 && my > 6) return 70;
    if (sl === 2 && my >= 5 && my <= 10) return 85;
    if (sl === 2 && my > 10) return 75;
    if (sl === 2 && my < 5) return 50;
    if (sl === 3 && my >= 8) return 80;
    if (sl === 3 && my >= 5) return 60;
    return 40;
}

function calcTimeAvailability(mentorSlots, studentPreferredTimes) {
    if (!mentorSlots || mentorSlots.length === 0) return 30;
    if (!studentPreferredTimes || studentPreferredTimes.length === 0) return 75;

    let matches = 0;
    for (const slot of mentorSlots) {
        for (const pref of studentPreferredTimes) {
            if (slot.day_of_week === pref.day_of_week) {
                matches++;
            }
        }
    }
    return Math.min(100, (matches / Math.max(mentorSlots.length, 1)) * 100);
}

function calcRatingBonus(rating, completedContracts) {
    let bonus = 0;
    if (rating >= 4.5) bonus += 5;
    else if (rating >= 4.0) bonus += 3;
    else if (rating >= 3.5) bonus += 1;

    if (completedContracts >= 10) bonus += 5;
    else if (completedContracts >= 5) bonus += 3;
    else if (completedContracts >= 1) bonus += 1;

    return Math.min(10, bonus) * 10;
}

module.exports = {
    WEIGHTS,
    calcSphereMatch,
    calcGoalMatch,
    calcFormatMatch,
    calcExperienceLevelMatch,
    calcTimeAvailability,
    calcRatingBonus,
};
