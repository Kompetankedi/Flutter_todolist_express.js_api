// middleware/auth.js

const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET;

module.exports = (req, res, next) => {
    // 1. İsteğin başlığındaki Authorization alanını al
    const authHeader = req.header('Authorization');

    // Başlık yoksa veya "Bearer " ile başlamıyorsa yetkilendirme yok.
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
        return res.status(401).json({ error: 'Erişim reddedildi. Geçerli bir jeton gerekli.' });
    }

    // 2. Jetonu (Token) "Bearer " kısmından ayır
    const token = authHeader.split(' ')[1]; 
    
    try {
        // 3. Jetonu doğrula (İmza ve süre kontrolü yapılır)
        const decoded = jwt.verify(token, JWT_SECRET);
        
        // 4. Doğrulanmış kullanıcı ID'sini isteğe ekle
        req.userId = decoded.id; 
        
        // 5. İsteği bir sonraki rotaya geçir
        next();
    } catch (ex) {
        // Jeton geçerli değilse veya süresi dolmuşsa
        res.status(400).json({ error: 'Geçersiz veya süresi dolmuş jeton.' });
    }
};