const { getDb } = require('../../database/db');

function createDeposit(studentId, mentorId, amount = 500.0) {
    const db = getDb();

    const activeDeposit = db.prepare(`
        SELECT id FROM deposits
        WHERE student_id = ? AND mentor_id = ? AND status IN ('frozen', 'held')
    `).get(studentId, mentorId);

    if (activeDeposit) {
        throw new Error('Активный депозит уже существует');
    }

    const result = db.prepare(
        'INSERT INTO deposits (student_id, mentor_id, amount) VALUES (?, ?, ?)'
    ).run(studentId, mentorId, amount);

    return db.prepare('SELECT * FROM deposits WHERE id = ?').get(result.lastInsertRowid);
}

function acceptDeposit(depositId) {
    const db = getDb();

    const deposit = db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId);
    if (!deposit) throw new Error('Депозит не найден');
    if (deposit.status !== 'frozen') throw new Error('Депозит не в статусе frozen');

    db.prepare("UPDATE deposits SET status = 'held', updated_at = datetime('now') WHERE id = ?").run(depositId);

    const contract = createContract(deposit);

    return { deposit: db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId), contract };
}

function returnDeposit(depositId) {
    const db = getDb();

    const deposit = db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId);
    if (!deposit) throw new Error('Депозит не найден');
    if (deposit.status !== 'held') throw new Error('Депозит не в статусе held');

    db.prepare("UPDATE deposits SET status = 'returned', updated_at = datetime('now') WHERE id = ?").run(depositId);
    return db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId);
}

function forfeitDeposit(depositId) {
    const db = getDb();

    const deposit = db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId);
    if (!deposit) throw new Error('Депозит не найден');

    db.prepare("UPDATE deposits SET status = 'forfeited', updated_at = datetime('now') WHERE id = ?").run(depositId);
    return db.prepare('SELECT * FROM deposits WHERE id = ?').get(depositId);
}

function createContract(deposit) {
    const db = getDb();

    const result = db.prepare(`
        INSERT INTO contracts (deposit_id, student_id, mentor_id, status, max_meetings, expires_at)
        VALUES (?, ?, ?, 'active', 2, datetime('now', '+21 days'))
    `).run(deposit.id, deposit.student_id, deposit.mentor_id);

    return db.prepare('SELECT * FROM contracts WHERE id = ?').get(result.lastInsertRowid);
}

module.exports = { createDeposit, acceptDeposit, returnDeposit, forfeitDeposit, createContract };
