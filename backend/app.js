require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const bodyParser = require('body-parser');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Student = require('./models/student');

const app = express();
app.use(cors());
app.use(bodyParser.json());

const PORT = process.env.PORT || 5000;
const MONGO_URI = process.env.MONGO_URI;
const JWT_SECRET = process.env.JWT_SECRET;


mongoose.connect(MONGO_URI, { useNewUrlParser: true, useUnifiedTopology: true })
  .then(()=> console.log('MongoDB connected'))
  .catch(err => console.error('MongoDB connection error', err));

  function verifyToken(req, res, next) {
    const authHeader = req.headers['authorization'];
    if (!authHeader) return res.status(401).send('No token provided');
  
    const token = authHeader.split(' ')[1]; // Expecting "Bearer <token>"
    if (!token) return res.status(401).send('Invalid token format');
  
    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      req.user = decoded; // contains { rollNumber: ... }
      next();
    } catch (err) {
      res.status(403).send('Invalid or expired token');
    }
  }
// Signup
app.post('/signup', async (req, res) => {
  try {
    const { rollNumber, password } = req.body;
    if(!rollNumber || !password) return res.status(400).send('Missing fields');

    const existing = await Student.findOne({ rollNumber });
    if (existing) return res.status(400).send('User already exists');

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    const student = new Student({ rollNumber, passwordHash, sgpas: [] });
    await student.save();
    res.status(200).send('Signup successful');
  } catch (err) {
    console.error(err);
    res.status(500).send('Server error');
  }
});

// Login
app.post('/login', async (req, res) => {
  try {
    const { rollNumber, password } = req.body;
    const student = await Student.findOne({ rollNumber });
    if (!student) return res.status(401).send('Invalid credentials');

    const isMatch = await bcrypt.compare(password, student.passwordHash);
    if (!isMatch) return res.status(401).send('Invalid credentials');
   
    const token = jwt.sign(
         { rollNumber: student.rollNumber },
         JWT_SECRET,
         { expiresIn: '2h' }
       );
    // Return student data (but not passwordHash)
    res.json({
      message: 'Login successful',
      token,
      rollNumber: student.rollNumber,
      sgpas: student.sgpas
    });
  } catch (err) {
    console.error(err);
    res.status(500).send('Server error');
  }
});

// Get student by roll (safe read)
app.get('/student/:roll',verifyToken, async (req, res) => {
  try {
    if (req.user.rollNumber !== req.params.roll)
      return res.status(403).send('Access denied');

    const student = await Student.findOne({ rollNumber: req.params.roll });
    if (!student) return res.status(404).send('Not found');
    res.json({ rollNumber: student.rollNumber, sgpas: student.sgpas });
  } catch (err) {
    res.status(500).send('Server error');
  }
});

// Update sgpas (replace entire sgpas array)
app.post('/update',verifyToken, async (req, res) => {
  try {
    const { rollNumber, sgpas } = req.body;
    if (!rollNumber || !Array.isArray(sgpas)) return res.status(400).send('Bad request');
   
    if (req.user.rollNumber !== rollNumber)
      return res.status(403).send('Access denied');

    const student = await Student.findOneAndUpdate(
      { rollNumber },
      { sgpas },
      { new: true }  // returns updated record
    );
    if (!student) return res.status(404).send('Student not found');
    res.json({ rollNumber: student.rollNumber, sgpas: student.sgpas });
  } catch (err) {
    res.status(500).send('Server error');
  }
});


app.listen(PORT, ()=> console.log(`Server listening on http://localhost:${PORT}`));