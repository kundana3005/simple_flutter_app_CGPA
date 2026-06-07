const mongoose = require('mongoose');

const studentSchema = new mongoose.Schema({
  rollNumber: { type: String, unique: true, required: true },
  passwordHash: { type: String, required: true }, // store hash
  sgpas: { type: [Number], default: [] },
});

module.exports = mongoose.model('Student', studentSchema);