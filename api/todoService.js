// todoService.js

const { sql, poolPromise } = require('./dbConfig');

/**
 * Tüm Todo öğelerini KULLANICI ID'ye göre getirir. (READ)
 */
async function getTodos(userId) {
    try {
        const pool = await poolPromise;
        
        const result = await pool.request()
             .input('userId', sql.Int, userId) 
             // Tablo adı: 'Todo', Kullanıcı ID sütunu: 'uid'
             .query('SELECT id, task, isCompleted FROM Todo WHERE uid = @userId ORDER BY id DESC'); 
             
        return result.recordset;
    } catch (err) {
        console.error('Tüm Todoları Getirme Hatası:', err);
        throw err;
    }
}

/**
 * Yeni bir Todo öğesi ekler. (CREATE)
 */
async function createTodo(task, isCompleted, userId) {
    try {
        const pool = await poolPromise;
        
        const result = await pool.request()
            .input('task', sql.NVarChar, task)
            .input('isCompleted', sql.Bit, isCompleted)
            .input('userId', sql.Int, userId) 
            // Tablo adı: 'Todo', Kullanıcı ID sütunu: 'uid'
            .query('INSERT INTO Todo (task, isCompleted, uid) VALUES (@task, @isCompleted, @userId); SELECT SCOPE_IDENTITY() AS id;');
            
        const newId = result.recordset[0].id;
        
        return { 
            id: newId,
            task,
            isCompleted,
            uid: userId 
        };

    } catch (err) {
        console.error('Todo Oluşturma Hatası:', err);
        throw err;
    }
}

/**
 * Mevcut bir Todo öğesini günceller. (UPDATE)
 */
async function updateTodo(id, task, isCompleted, userId) {
    try {
        const pool = await poolPromise;
        
        const result = await pool.request()
            .input('id', sql.Int, id)
            .input('task', sql.NVarChar, task)
            .input('isCompleted', sql.Bit, isCompleted)
            .input('userId', sql.Int, userId)
            // uid = @userId Kısıtlaması, başkasının verisini değiştirmeyi engeller
            .query('UPDATE Todo SET task = @task, isCompleted = @isCompleted WHERE id = @id AND uid = @userId');
            
        return result.rowsAffected[0]; 
    } catch (err) {
        console.error('Todo Güncelleme Hatası:', err);
        throw err;
    }
}

/**
 * Bir Todo öğesini siler. (DELETE)
 */
async function deleteTodo(id, userId) {
    try {
        const pool = await poolPromise;
        
        const result = await pool.request()
            .input('id', sql.Int, id)
            .input('userId', sql.Int, userId)
            // uid = @userId Kısıtlaması, başkasının verisini silmeyi engeller
            .query('DELETE FROM Todo WHERE id = @id AND uid = @userId');
            
        return result.rowsAffected[0]; 
    } catch (err) {
        console.error('Todo Silme Hatası:', err);
        throw err;
    }
}

module.exports = {
    getTodos,
    createTodo,
    updateTodo,
    deleteTodo
};