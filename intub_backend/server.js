const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// === MongoDB Connect ===
mongoose.connect('mongodb://127.0.0.1:27017/intub_app')
  .then(() => console.log("MongoDB Connected"))
  .catch(err => console.log("MongoDB Connection Error:", err));

// === Models ===
const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  name: { type: String, required: true },
  specialite: { type: String, required: true },
});
const User = mongoose.model('User', UserSchema);

const PatientSchema = new mongoose.Schema({
  nom: String,
  prenom: String,
  telephone: String,
  sexe: String,
  dateNaissance: Date,
  bmi: Number,
  createdAt: { type: Date, default: Date.now },
});
const Patient = mongoose.model('Patient', PatientSchema);

const IntubationSchema = new mongoose.Schema({
  patientId: { type: mongoose.Schema.Types.ObjectId, ref: 'Patient' },
  // Step 1
  intubationDifficileAtcd: Boolean, saos: Boolean, diabete: Boolean,
  goitre: Boolean, maladieRhumatismale: Boolean, traumatismeCervical: Boolean,
  brulureCervicoFaciale: Boolean, brulureLocalisation: String,
  dysmorphieFaciale: Boolean, dysmorphieLocalisation: String,
  tumeurCervicoFaciale: Boolean, tumeurLocalisation: String,
  ronflement: Boolean, dysphonie: Boolean, dysphagie: Boolean,
  acteOperatoire: String,
  // Step 2
  scoreASA: String, mallampati: String, distanceThyromentonniere: String,
  ouvertureBuccale: String, tourDeCou: String, mobiliteCervicale: String,
  macroglossie: Boolean, scoreStopBang: Number,
  // Step 3
  intubationPrevue: String,
  // Step 4
  typeIntubation: String, nombreTentatives: Number,
  videoLaryngoscope: Boolean, guideEichmann: Boolean, scoreCormack: String,
  // Step 5
  intubationDifficileSfar: Boolean, complications: String,
  // Step 6
  photoFace: String,
  photoProfil: String,
  photoBoucheOuverte: String,
  photoProfilNeutre: String,
  photoProfilExtension: String,
  audioA: String,
  audioKha: String,
  audioHa: String,
  audioHaa: String,
  audioGha: String,
  audioAa: String,
  date: { type: Date, default: Date.now }
});
const Intubation = mongoose.model('Intubation', IntubationSchema);

// === Endpoints ===

// User Registration
app.post('/api/users/register', async (req, res) => {
  try {
    const existing = await User.findOne({ email: req.body.email });
    if (existing) return res.status(400).json({ error: 'Email already exists' });
    const user = new User(req.body);
    await user.save();
    res.json(user);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// User Login
app.post('/api/users/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email, password }); // Passwords hashed on client side
    if (!user) return res.status(401).json({ error: 'Invalid credentials' });
    res.json(user);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Patients CRUD
app.get('/api/patients', async (req, res) => {
  try {
    const query = req.query.search
      ? { $or: [{ nom: new RegExp(req.query.search, 'i') }, { prenom: new RegExp(req.query.search, 'i') }] }
      : {};
    let patients = await Patient.find(query).sort({ createdAt: -1 });
    // MongoDB returns _id, Map it slightly for Flutter to ease parsing
    patients = patients.map(p => {
      let obj = p.toObject();
      obj.id = obj._id.toString();
      // Remove mongoose id
      delete obj._id;
      delete obj.__v;
      return obj;
    });
    res.json(patients);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/patients', async (req, res) => {
  try {
    const patient = new Patient(req.body);
    await patient.save();
    const result = patient.toObject();
    result.id = result._id.toString();
    res.json(result);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/patients/:id', async (req, res) => {
  try {
    const patient = await Patient.findByIdAndUpdate(req.params.id, req.body, { new: true });
    res.json(patient);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/patients/:id', async (req, res) => {
  try {
    await Patient.findByIdAndDelete(req.params.id);
    await Intubation.deleteMany({ patientId: req.params.id });
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Intubations CRUD
app.get('/api/intubations/patient/:patientId', async (req, res) => {
  try {
    let intubations = await Intubation.find({ patientId: req.params.patientId }).sort({ date: -1 });
    intubations = intubations.map(i => {
      let obj = i.toObject();
      obj.id = obj._id.toString();
      return obj;
    });
    res.json(intubations);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/intubations/stats', async (req, res) => {
  try {
    const totalPatients = await Patient.countDocuments();
    const totalIntubations = await Intubation.countDocuments();
    const difficileCount = await Intubation.countDocuments({ intubationDifficileSfar: true });
    res.json({ totalPatients, totalIntubations, difficileCount });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/intubations', async (req, res) => {
  try {
    const intubation = new Intubation(req.body);
    await intubation.save();
    res.json({ success: true, id: intubation._id });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/intubations/:id', async (req, res) => {
  try {
    const intubation = await Intubation.findByIdAndUpdate(req.params.id, req.body, { new: true });
    res.json(intubation);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/intubations/:id', async (req, res) => {
  try {
    await Intubation.findByIdAndDelete(req.params.id);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Start Server
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Serveur démarré sur http://localhost:${PORT}`);
});
