-- MentorMatch Seed Data (for development & testing)

-- ========== USERS ==========
INSERT INTO users (email, password_hash, role, full_name, is_verified, seriousness_rating) VALUES
('alice@example.com', '$2a$10$Cd5i0I0p4qDp5QFoRJ04GORQRASMjP1/NzUxIhvhurpc6Jd.LAFGa', 'student', 'Алиса Смирнова', 1, 65.0),
('bob@example.com', '$2a$10$Cd5i0I0p4qDp5QFoRJ04GORQRASMjP1/NzUxIhvhurpc6Jd.LAFGa', 'student', 'Боб Иванов', 1, 72.0),
('charlie@example.com', '$2a$10$Cd5i0I0p4qDp5QFoRJ04GORQRASMjP1/NzUxIhvhurpc6Jd.LAFGa', 'student', 'Чарли Петров', 0, 30.0),
('diana@example.com', '$2a$10$y6cFDXEadVV1nfN3saB40.p/g7KT7HllBJUUQlCwV1k/Nw/Jwp69W', 'mentor', 'Диана Кузнецова', 1, 90.0),
('eve@example.com', '$2a$10$y6cFDXEadVV1nfN3saB40.p/g7KT7HllBJUUQlCwV1k/Nw/Jwp69W', 'mentor', 'Евгений Соколов', 1, 85.0),
('frank@example.com', '$2a$10$y6cFDXEadVV1nfN3saB40.p/g7KT7HllBJUUQlCwV1k/Nw/Jwp69W', 'mentor', 'Франк Васильев', 0, 40.0),
('grace@example.com', '$2a$10$AURopmBNIjkK66vO.AV3D.xM2oIs0DEP.ZpgVQ.AAm5OUllzOIN8K', 'admin', 'Грейс Админова', 1, 100.0);

-- ========== STUDENT PROFILES ==========
INSERT INTO student_profiles (user_id, university, major, year_of_study, bio, goals, interests, experience_level) VALUES
(1, 'МГУ', 'Прикладная математика', 3,
 'Ищу ментора для перехода в Data Science',
 '["career_switch", "skill_up"]',
 '["ml", "data_science", "python"]',
 'intermediate'),
(2, 'МФТИ', 'Программная инженерия', 4,
 'Хочу прокачать навыки веб-разработки для стартапа',
 '["project_help", "skill_up"]',
 '["web_dev", "startups", "product_mgmt"]',
 'intermediate'),
(3, 'НИУ ВШЭ', 'Дизайн', 2,
 'Начинающий дизайнер, нужна поддержка',
 '["skill_up"]',
 '["design", "ux", "frontend"]',
 'beginner');

-- ========== MENTOR PROFILES ==========
INSERT INTO mentor_profiles (user_id, company, position, experience_years, bio, specializations, formats, time_pledge, price_per_hour, is_available, completed_contracts, rating) VALUES
(4, 'Яндекс', 'Senior Data Scientist', 8,
 'Помогаю junior-специалистам войти в Data Science. Провожу code review, помогаю с проектами.',
 '["data_science", "ml", "python"]',
 '["online", "offline"]',
 6, 0, 1, 12, 4.7),
(5, 'Тинькофф', 'Tech Lead', 10,
 'Тимлид с опытом управления продуктовыми командами. Наставляю в веб-разработке и архитектуре.',
 '["web_dev", "architecture", "product_mgmt", "startups"]',
 '["online"]',
 4, 0, 1, 8, 4.5),
(6, 'Сбер', 'UX-дизайнер', 3,
 'Начинающий наставник, готов помогать с основами UX/UI дизайна.',
 '["design", "ux", "frontend"]',
 '["online", "hybrid"]',
 2, 0, 1, 1, 3.5);

-- ========== MENTOR AVAILABILITY ==========
INSERT INTO mentor_availability (mentor_id, day_of_week, start_time, end_time) VALUES
(1, 1, '18:00', '21:00'), -- Diana: Monday
(1, 3, '18:00', '21:00'), -- Diana: Wednesday
(1, 5, '14:00', '18:00'), -- Diana: Friday
(2, 2, '10:00', '14:00'), -- Eve: Tuesday
(2, 4, '14:00', '18:00'), -- Eve: Thursday
(3, 1, '10:00', '12:00'), -- Frank: Monday
(3, 3, '10:00', '12:00'); -- Frank: Wednesday

-- ========== DEPOSITS (sample) ==========
INSERT INTO deposits (student_id, mentor_id, amount, status) VALUES
(1, 4, 500.0, 'held'),
(2, 5, 500.0, 'frozen');

-- ========== CONTRACTS ==========
INSERT INTO contracts (deposit_id, student_id, mentor_id, status, max_meetings, completed_meetings, expires_at) VALUES
(1, 1, 4, 'active', 2, 1, datetime('now', '+21 days')),
(2, 2, 5, 'pending', 2, 0, datetime('now', '+21 days'));

-- ========== MEETINGS ==========
INSERT INTO meetings (contract_id, student_id, mentor_id, status, scheduled_at, format, student_confirmed, mentor_confirmed) VALUES
(1, 1, 4, 'completed', datetime('now', '-7 days', '14:00'), 'online', 1, 1),
(1, 1, 4, 'scheduled', datetime('now', '+3 days', '16:00'), 'online', 0, 0);

-- ========== REVIEWS ==========
INSERT INTO reviews (contract_id, from_user_id, to_user_id, rating, comment) VALUES
(1, 1, 4, 5, 'Отличный ментор! Помог разобраться с ML-пайплайнами.'),
(1, 4, 1, 4, 'Мотивированный студент, выполнены все домашние задания.');

-- ========== MESSAGES ==========
INSERT INTO messages (contract_id, sender_id, receiver_id, content) VALUES
(1, 1, 4, 'Здравствуйте! Очень рад начать работу.'),
(1, 4, 1, 'Привет! Я тоже. Давай обсудим план на первой встрече.'),
(1, 1, 4, 'Отлично, жду встречи в среду!'),
(1, 4, 1, 'Договорились. Подготовь список тем, которые хочешь разобрать.');

-- ========== MATCH SCORES (pre-calculated) ==========
INSERT INTO match_scores (student_id, mentor_id, score, features) VALUES
(1, 4, 92.5, '{"sphere_match":95,"goal_match":80,"format_match":100,"time_match":90,"rating_bonus":10}'),
(1, 5, 45.0, '{"sphere_match":30,"goal_match":70,"format_match":50,"time_match":40,"rating_bonus":5}'),
(1, 6, 20.0, '{"sphere_match":10,"goal_match":40,"format_match":30,"time_match":10,"rating_bonus":0}'),
(2, 4, 35.0, '{"sphere_match":20,"goal_match":60,"format_match":50,"time_match":20,"rating_bonus":5}'),
(2, 5, 88.0, '{"sphere_match":90,"goal_match":85,"format_match":80,"time_match":70,"rating_bonus":8}'),
(2, 6, 25.0, '{"sphere_match":15,"goal_match":50,"format_match":40,"time_match":10,"rating_bonus":0}'),
(3, 4, 15.0, '{"sphere_match":10,"goal_match":20,"format_match":30,"time_match":10,"rating_bonus":0}'),
(3, 5, 30.0, '{"sphere_match":20,"goal_match":40,"format_match":40,"time_match":20,"rating_bonus":0}'),
(3, 6, 85.0, '{"sphere_match":95,"goal_match":80,"format_match":80,"time_match":70,"rating_bonus":5}');

-- ========== NOTIFICATIONS ==========
INSERT INTO notifications (user_id, type, title, body, link) VALUES
(1, 'meeting_reminder', 'Напоминание о встрече', 'Встреча с Дианой через 2 часа', '/meetings/1'),
(4, 'new_request', 'Новый запрос на менторство', 'Алиса хочет стать вашим менти', '/contracts/1');
