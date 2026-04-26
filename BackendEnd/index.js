const express    = require('express');
const cors       = require('cors');
const dotenv     = require('dotenv');
dotenv.config();

const app = express();
app.use(express.json());
app.use(cors());

// ── Routes ──
const bookRoutes   = require('./routes/bookRoutes');
const authRoutes   = require('./routes/authRoutes');
const memberRoutes = require('./routes/memberRoutes');
const adminRoutes  = require('./routes/adminRoutes');

app.use('/api/books',  bookRoutes);   // public  — no auth
app.use('/api/auth',   authRoutes);   // public  — login/register
app.use('/api/member', memberRoutes); // private — member only
app.use('/api/admin',  adminRoutes);  // private — admin only

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));