// server.js

// 1. ADIM: .env dosyasındaki değişkenleri yükle
require('dotenv').config(); 

const express = require('express');
const app = express();
const todoService = require('./todoService'); 
const authService = require('./authService'); 
const authMiddleware = require('./middleware/auth'); 
// Eğer .env dosyasında PORT tanımladıysanız onu kullanın, yoksa 3000
const PORT = process.env.PORT || 3000; 

// Gelen JSON verilerini okuyabilmek için middleware
app.use(express.json());

// Basit bir test rotası
app.get('/', (req, res) => {
    res.send('Todo Listesi API çalışıyor!');
});

// --- AUTHENTICATION ROTLARI (KORUMASIZ) ---

// Kayıt Rotası: POST /api/auth/register
app.post('/api/auth/register', async (req, res) => {
    const { username, password } = req.body;
    if (!username || !password) {
        return res.status(400).json({ error: 'Kullanıcı adı ve şifre zorunludur.' });
    }
    
    try {
        const result = await authService.registerUser(username, password);
        res.status(201).json({ message: "Kullanıcı başarıyla kaydedildi.", token: result.token, userId: result.userId });
    } catch (error) {
        // Benzersiz kullanıcı adı hatası gibi hataları yakala
        res.status(400).json({ error: error.message });
    }
});

// Giriş Rotası: POST /api/auth/login
app.post('/api/auth/login', async (req, res) => {
    const { username, password } = req.body;
    if (!username || !password) {
        return res.status(400).json({ error: 'Kullanıcı adı ve şifre zorunludur.' });
    }
    
    try {
        const result = await authService.loginUser(username, password);
        
        if (!result) {
            return res.status(401).json({ error: 'Kullanıcı adı veya şifre hatalı.' });
        }
        
        res.status(200).json({ message: "Giriş başarılı.", token: result.token, userId: result.userId });
    } catch (error) {
        console.error("Giriş hatası:", error);
        res.status(500).json({ error: 'Giriş işlemi sırasında beklenmedik bir hata oluştu.' });
    }
});

// --- KORUMALI TODO ROTLARI (authMiddleware gerektirir) ---

// 1. Tüm Todoları Getir (READ - GET /api/todos)
app.get('/api/todos', authMiddleware, async (req, res) => {
    try {
        // req.userId, middleware tarafından JWT'den alınır.
        const todos = await todoService.getTodos(req.userId); 
        res.status(200).json(todos);
    } catch (error) {
        res.status(500).json({ error: 'Todoları getirirken bir hata oluştu.' });
    }
});

// 2. Yeni Todo Ekle (CREATE - POST /api/todos)
app.post('/api/todos', authMiddleware, async (req, res) => {
    const { task } = req.body; 
    if (!task) {
        return res.status(400).json({ error: 'Görev (task) alanı zorunludur.' });
    }
    
    try {
        const newTodo = await todoService.createTodo(task, false, req.userId); 
        res.status(201).json(newTodo); 
    } catch (error) {
        res.status(500).json({ error: 'Yeni Todo oluşturulurken bir hata oluştu.' });
    }
});

// 3. Todo Güncelle (UPDATE - PUT /api/todos/:id)
app.put('/api/todos/:id', authMiddleware, async (req, res) => {
    const todoId = parseInt(req.params.id);
    const { task, isCompleted } = req.body;
    
    if (task === undefined || isCompleted === undefined || isNaN(todoId)) {
        return res.status(400).json({ error: 'Geçersiz veri formatı. ID, görev ve tamamlanma durumu zorunludur.' });
    }
    
    try {
        // req.userId, kullanıcının başkasının todo'sunu değiştirmesini engeller
        const rowsAffected = await todoService.updateTodo(todoId, task, isCompleted, req.userId); 
        
        if (rowsAffected > 0) {
            res.status(200).json({ message: 'Todo başarıyla güncellendi.', id: todoId });
        } else {
            res.status(404).json({ message: 'Belirtilen ID ile Todo bulunamadı veya yetkiniz yok.' });
        }
    } catch (error) {
        res.status(500).json({ error: 'Todo güncellenirken bir hata oluştu.' });
    }
});

// 4. Todo Sil (DELETE - DELETE /api/todos/:id)
app.delete('/api/todos/:id', authMiddleware, async (req, res) => {
    const todoId = parseInt(req.params.id);
    
    if (isNaN(todoId)) {
        return res.status(400).json({ error: 'Geçersiz Todo ID formatı.' });
    }
    
    try {
        // req.userId, kullanıcının başkasının todo'sunu silmesini engeller
        const rowsAffected = await todoService.deleteTodo(todoId, req.userId);
        
        if (rowsAffected > 0) {
            res.status(200).json({ message: 'Todo başarıyla silindi.', id: todoId }); 
        } else {
            res.status(404).json({ message: 'Belirtilen ID ile Todo bulunamadı veya yetkiniz yok.' });
        }
    } catch (error) {
        console.error('Todo silme hatası:', error);
        res.status(500).json({ error: 'Todo silinirken bir hata oluştu.' });
    }
});


// Sunucuyu başlatma
app.listen(PORT, () => {
    console.log(`Sunucu http://localhost:${PORT} adresinde çalışıyor.`);
});