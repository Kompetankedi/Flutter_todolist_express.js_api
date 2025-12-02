// dbConfig.js

const sql = require('mssql');

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER,    
    database: process.env.DB_NAME,
    port: parseInt(process.env.DB_PORT),

    options: {
        trustServerCertificate: true, 
        // 🚨 Çözüm: Yerel IP adresi kullanıldığında TLS hatasını önlemek için şifrelemeyi kapatır.
        encrypt: false, 
    }
};

const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('MSSQL Bağlantısı Başarılı!');
        return pool;
    })
    .catch(err => {
        console.error('Veritabanı Bağlantı Hatası:', err);
        throw err;
    });

module.exports = {
    sql,
    poolPromise
};