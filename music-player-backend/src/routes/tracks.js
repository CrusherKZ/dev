const express = require('express');
const db = require('../config/database');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// All routes require authentication
router.use(authMiddleware);

// Get all tracks for current user
router.get('/', async (req, res) => {
  try {
    const result = await db.query(
      'SELECT id, title, artist, album, duration, file_uri, created_at FROM tracks WHERE user_id = $1 ORDER BY created_at DESC',
      [req.userId]
    );

    res.json({ tracks: result.rows });
  } catch (error) {
    console.error('Get tracks error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Add new track
router.post('/', async (req, res) => {
  try {
    const { title, artist, album, duration, fileUri } = req.body;

    if (!title || !fileUri) {
      return res.status(400).json({ error: 'Title and fileUri are required' });
    }

    const result = await db.query(
      'INSERT INTO tracks (user_id, title, artist, album, duration, file_uri) VALUES ($1, $2, $3, $4, $5, $6) RETURNING *',
      [req.userId, title, artist || null, album || null, duration || null, fileUri]
    );

    res.status(201).json({
      message: 'Track added successfully',
      track: result.rows[0],
    });
  } catch (error) {
    console.error('Add track error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Delete track
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const result = await db.query(
      'DELETE FROM tracks WHERE id = $1 AND user_id = $2 RETURNING id',
      [id, req.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Track not found' });
    }

    res.json({ message: 'Track deleted successfully' });
  } catch (error) {
    console.error('Delete track error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

module.exports = router;