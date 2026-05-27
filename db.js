const initSqlJs = require('sql.js');
const fs = require('fs');
const path = require('path');

const DB_PATH = process.env.DB_PATH || path.join(__dirname, '..', 'data', 'mentormatch.db');

let _sql = null;
let _rawDb = null;
let _db = null;
let _initialized = false;

class StatementProxy {
    constructor(rawDb, sql) {
        this._rawDb = rawDb;
        this._sql = sql;
    }

    get(...params) {
        const flat = flattenParams(params);
        const stmt = this._rawDb.prepare(this._sql);
        if (flat.length > 0) stmt.bind(flat);
        let row = null;
        if (stmt.step()) {
            row = stmt.getAsObject();
        }
        stmt.free();
        return row || undefined;
    }

    all(...params) {
        const flat = flattenParams(params);
        const stmt = this._rawDb.prepare(this._sql);
        if (flat.length > 0) stmt.bind(flat);
        const rows = [];
        while (stmt.step()) {
            rows.push(stmt.getAsObject());
        }
        stmt.free();
        return rows;
    }

    run(...params) {
        const flat = flattenParams(params);
        this._rawDb.run(this._sql, flat);
        const changes = this._rawDb.getRowsModified();
        const idResult = this._rawDb.exec('SELECT last_insert_rowid() as id');
        const lastInsertRowid = idResult.length > 0 ? idResult[0].values[0][0] : null;
        saveDb();
        return { lastInsertRowid, changes };
    }
}

function flattenParams(params) {
    const flat = [];
    for (const p of params) {
        if (Array.isArray(p)) {
            flat.push(...p);
        } else {
            flat.push(p);
        }
    }
    return flat;
}

class DatabaseProxy {
    constructor(rawDb) {
        this._rawDb = rawDb;
    }

    prepare(sql) {
        return new StatementProxy(this._rawDb, sql);
    }

    exec(sql) {
        const result = this._rawDb.exec(sql);
        saveDb();
        return result;
    }

    run(sql, params = []) {
        this._rawDb.run(sql, params);
        saveDb();
    }

    pragma(str) {
        this._rawDb.run('PRAGMA ' + str);
        saveDb();
    }
}

function saveDb() {
    if (!_rawDb) return;
    const data = _rawDb.export();
    fs.writeFileSync(DB_PATH, Buffer.from(data));
}

function getDb() {
    if (!_db) {
        throw new Error('Database not initialized. Call initDb() first.');
    }
    return _db;
}

async function initDb() {
    if (_initialized) return _db;

    const dbDir = path.dirname(DB_PATH);
    if (!fs.existsSync(dbDir)) {
        fs.mkdirSync(dbDir, { recursive: true });
    }

    if (!_sql) {
        _sql = await initSqlJs();
    }

    if (fs.existsSync(DB_PATH)) {
        const buffer = fs.readFileSync(DB_PATH);
        _rawDb = new _sql.Database(buffer);
    } else {
        _rawDb = new _sql.Database();
    }

    _rawDb.run('PRAGMA foreign_keys = ON');

    const schemaPath = path.join(__dirname, 'schema.sql');
    if (fs.existsSync(schemaPath)) {
        const schema = fs.readFileSync(schemaPath, 'utf-8');
        _rawDb.run(schema);
        saveDb();
    }

    _db = new DatabaseProxy(_rawDb);
    _initialized = true;
    console.log('[DB] Database initialized');

    return _db;
}

async function seedDb() {
    if (!_rawDb) await initDb();

    const result = _rawDb.exec('SELECT COUNT(*) as c FROM users');
    const count = result.length > 0 ? result[0].values[0][0] : 0;

    if (count > 0) {
        console.log('[DB] Database already has data, skipping seed');
        return;
    }

    const seedPath = path.join(__dirname, 'seed.sql');
    if (!fs.existsSync(seedPath)) {
        console.log('[DB] Seed file not found');
        return;
    }

    const seed = fs.readFileSync(seedPath, 'utf-8');
    _rawDb.run(seed);
    saveDb();
    console.log('[DB] Seed data inserted');
}

function closeDb() {
    if (_rawDb) {
        saveDb();
        _rawDb.close();
        _rawDb = null;
        _db = null;
        _initialized = false;
    }
}

module.exports = { getDb, initDb, seedDb, closeDb };
