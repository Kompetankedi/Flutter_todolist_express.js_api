// authService.js

const { sql, poolPromise } = require('./dbConfig');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET;
const saltRounds = 10; 

/**
 * Yeni Kullanıcı Kaydı (POST /api/auth/register)
 */
async function registerUser(username, password) {
    try {
        const pool = await poolPromise;
        
        // 1. Şifreyi şifrele (hash)
        const passwordHash = await bcrypt.hash(password, saltRounds);

        // 2. Kullanıcıyı veritabanına ekle
        const result = await pool.request()
            .input('username', sql.NVarChar, username)
            .input('passwordHash', sql.NVarChar, passwordHash)
            .query('INSERT INTO Users (username, passwordHash) VALUES (@username, @passwordHash); SELECT SCOPE_IDENTITY() AS id;');
            
        const userId = result.recordset[0].id;
        
        // 3. Kullanıcıya bir JWT jetonu oluştur
        const token = jwt.sign({ id: userId }, JWT_SECRET, { expiresIn: '1h' }); 

        return { userId, token };
    } catch (err) {
        // SQL Hata kodu 2627 (Benzersiz anahtar ihlali) kullanıcı adı zaten alınmış demek.
        if (err.number === 2627) {
             throw new Error("Bu kullanıcı adı zaten alınmış.");
        }
        console.error('Kayıt Hatası:', err);
        throw new Error("Kullanıcı kaydı sırasında bir hata oluştu.");
    }
}

/**
 * Kullanıcı Girişi (POST /api/auth/login)
 */
async function loginUser(username, password) {
    try {
        const pool = await poolPromise;
        
        // 1. Kullanıcıyı veritabanında bul
        const result = await pool.request()
            .input('username', sql.NVarChar, username)
            .query('SELECT id, passwordHash FROM Users WHERE username = @username');

        const user = result.recordset[0];

        if (!user) {
            return null; // Kullanıcı bulunamadı
        }

        // 2. Şifreyi karşılaştır
        const isMatch = await bcrypt.compare(password, user.passwordHash);

        if (!isMatch) {
            return null; // Şifre yanlış
        }

        // 3. Yeni bir JWT jetonu oluştur
        const token = jwt.sign({ id: user.id }, JWT_SECRET, { expiresIn: '1h' });

        return { userId: user.id, token };

    } catch (err) {
        console.error('Giriş Hatası:', err);
        throw new Error("Giriş işlemi sırasında bir hata oluştu.");
    }
}

module.exports = {
    registerUser,
    loginUser
};