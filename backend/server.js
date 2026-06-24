const express = require('express');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

// Store data in memory
let notes = [];
let users = [];
let noteId = 1;
let userId = 1;

// ==================== NOTES ROUTES ====================

// Get all notes
app.get('/api/notes', (req, res) => {
  // Get token from header
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) {
    return res.status(401).json({ message: 'No token provided' });
  }
  
  // For demo, return all notes
  res.json(notes);
});

// Create note
app.post('/api/notes', (req, res) => {
  const { title, description, color } = req.body;
  
  if (!title || !description) {
    return res.status(400).json({ message: 'Title and description required' });
  }
  
  const newNote = {
    _id: String(noteId++),
    title,
    description,
    color: color || '#FFFFFF',
    createdAt: new Date().toISOString()
  };
  notes.push(newNote);
  res.status(201).json(newNote);
});

// Update note
app.put('/api/notes/:id', (req, res) => {
  const { id } = req.params;
  const { title, description, color } = req.body;
  const index = notes.findIndex(n => n._id === id);
  
  if (index !== -1) {
    notes[index] = { 
      ...notes[index], 
      title: title || notes[index].title,
      description: description || notes[index].description,
      color: color || notes[index].color
    };
    res.json(notes[index]);
  } else {
    res.status(404).json({ message: 'Note not found' });
  }
});

// Delete note
app.delete('/api/notes/:id', (req, res) => {
  const { id } = req.params;
  notes = notes.filter(n => n._id !== id);
  res.json({ message: 'Note deleted successfully' });
});

// ==================== USER ROUTES ====================

// Register
app.post('/api/users/register', (req, res) => {
  const { name, email, password } = req.body;
  
  console.log('Register request:', { name, email, password });
  
  // Validation
  if (!name || !email || !password) {
    return res.status(400).json({ 
      success: false,
      message: 'Please provide all fields' 
    });
  }
  
  // Check if user exists
  const userExists = users.find(u => u.email === email);
  if (userExists) {
    return res.status(400).json({ 
      success: false,
      message: 'User already exists with this email' 
    });
  }
  
  // Create new user
  const newUser = {
    id: String(userId++),
    name,
    email,
    password, // In production, hash this!
    token: 'token_' + Date.now() + '_' + Math.random().toString(36),
    createdAt: new Date().toISOString()
  };
  users.push(newUser);
  
  console.log('User created:', newUser);
  
  res.status(201).json({
    success: true,
    message: 'User registered successfully',
    data: {
      id: newUser.id,
      name: newUser.name,
      email: newUser.email,
      token: newUser.token
    }
  });
});

// Login
app.post('/api/users/login', (req, res) => {
  const { email, password } = req.body;
  
  console.log('Login request:', { email, password });
  
  const user = users.find(u => u.email === email && u.password === password);
  
  if (!user) {
    return res.status(401).json({ 
      success: false,
      message: 'Invalid email or password' 
    });
  }
  
  res.json({
    success: true,
    message: 'Login successful',
    data: {
      id: user.id,
      name: user.name,
      email: user.email,
      token: 'token_' + Date.now() + '_' + Math.random().toString(36)
    }
  });
});

// Get current user
app.get('/api/users/profile', (req, res) => {
  const token = req.headers.authorization?.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({ message: 'No token provided' });
  }
  
  // Find user by token (simplified)
  const user = users.find(u => token.includes(u.id));
  
  if (!user) {
    return res.status(401).json({ message: 'Invalid token' });
  }
  
  res.json({
    success: true,
    data: {
      id: user.id,
      name: user.name,
      email: user.email
    }
  });
});

// Get all users (for testing)
app.get('/api/users', (req, res) => {
  res.json({
    success: true,
    count: users.length,
    users: users.map(u => ({ id: u.id, name: u.name, email: u.email }))
  });
});

// Test route
app.get('/', (req, res) => {
  res.json({ 
    message: '🎉 Notes API is running!', 
    status: 'OK',
    endpoints: {
      register: 'POST /api/users/register',
      login: 'POST /api/users/login',
      notes: 'GET /api/notes',
      createNote: 'POST /api/notes'
    }
  });
});

// Start server
const PORT = 7000;
app.listen(PORT, () => {
  console.log(`\n✅ Server is running!`);
  console.log(`📍 http://localhost:${PORT}`);
  console.log(`\n📝 Endpoints:`);
  console.log(`   POST   /api/users/register  - Register new user`);
  console.log(`   POST   /api/users/login     - Login user`);
  console.log(`   GET    /api/notes           - Get all notes`);
  console.log(`   POST   /api/notes           - Create note`);
  console.log(`   PUT    /api/notes/:id       - Update note`);
  console.log(`   DELETE /api/notes/:id       - Delete note`);
  console.log(`\n💡 Tip: Use Android emulator with http://10.0.2.2:7000\n`);
});