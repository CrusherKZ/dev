const express = require('express');
const db = require('../config/database');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// All routes require authentication
router.use(authMiddleware);

// Get all playlists for current user
router.get('/', async (req, res) => {
  try {
    const result = await db.query(
      'SELECT id, name, created_at FROM playlists WHERE user_id = $1 ORDER BY created_at DESC',
      [req.userId]
    );

    res.json({ playlists: result.rows });
  } catch (error) {
    console.error('Get playlists error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Create new playlist
router.post('/', async (req, res) => {
  try {
    const { name } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Playlist name is required' });
    }

    const result = await db.query(
      'INSERT INTO playlists (user_id, name) VALUES ($1, $2) RETURNING *',
      [req.userId, name]
    );

    res.status(201).json({
      message: 'Playlist created successfully',
      playlist: result.rows[0],
    });
  } catch (error) {
    console.error('Create playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Get playlist by id with tracks
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const playlistResult = await db.query(
      'SELECT id, name, created_at FROM playlists WHERE id = $1 AND user_id = $2',
      [id, req.userId]
    );

    if (playlistResult.rows.length === 0) {
      return res.status(404).json({ error: 'Playlist not found' });
    }

    const tracksResult = await db.query(
      `SELECT t.id, t.title, t.artist, t.album, t.duration, t.file_uri, pt.position
       FROM tracks t
       JOIN playlist_tracks pt ON t.id = pt.track_id
       WHERE pt.playlist_id = $1
       ORDER BY pt.position ASC`,
      [id]
    );

    res.json({
      playlist: playlistResult.rows[0],
      tracks: tracksResult.rows,
    });
  } catch (error) {
    console.error('Get playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Add track to playlist
router.post('/:id/tracks', async (req, res) => {
  try {
    const { id } = req.params;
    const { trackId } = req.body;

    if (!trackId) {
      return res.status(400).json({ error: 'Track ID is required' });
    }

    const playlistResult = await db.query(
      'SELECT id FROM playlists WHERE id = $1 AND user_id = $2',
      [id, req.userId]
    );

    if (playlistResult.rows.length === 0) {
      return res.status(404).json({ error: 'Playlist not found' });
    }

    const trackResult = await db.query(
      'SELECT id FROM tracks WHERE id = $1 AND user_id = $2',
      [trackId, req.userId]
    );

    if (trackResult.rows.length === 0) {
      return res.status(404).json({ error: 'Track not found' });
    }

    const existingResult = await db.query(
      'SELECT id FROM playlist_tracks WHERE playlist_id = $1 AND track_id = $2',
      [id, trackId]
    );

    if (existingResult.rows.length > 0) {
      return res.status(400).json({ error: 'Track already in playlist' });
    }

    const positionResult = await db.query(
      'SELECT COALESCE(MAX(position), 0) + 1 as next_position FROM playlist_tracks WHERE playlist_id = $1',
      [id]
    );

    const nextPosition = positionResult.rows[0].next_position;

    await db.query(
      'INSERT INTO playlist_tracks (playlist_id, track_id, position) VALUES ($1, $2, $3)',
      [id, trackId, nextPosition]
    );

    res.status(201).json({ message: 'Track added to playlist' });
  } catch (error) {
    console.error('Add track to playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Remove track from playlist
router.delete('/:id/tracks/:trackId', async (req, res) => {
  try {
    const { id, trackId } = req.params;

    const playlistResult = await db.query(
      'SELECT id FROM playlists WHERE id = $1 AND user_id = $2',
      [id, req.userId]
    );

    if (playlistResult.rows.length === 0) {
      return res.status(404).json({ error: 'Playlist not found' });
    }

    const result = await db.query(
      'DELETE FROM playlist_tracks WHERE playlist_id = $1 AND track_id = $2 RETURNING id',
      [id, trackId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Track not in playlist' });
    }

    res.json({ message: 'Track removed from playlist' });
  } catch (error) {
    console.error('Remove track from playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Update playlist name
router.patch('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { name } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Playlist name is required' });
    }

    const result = await db.query(
      'UPDATE playlists SET name = $1 WHERE id = $2 AND user_id = $3 RETURNING *',
      [name, id, req.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Playlist not found' });
    }

    res.json({
      message: 'Playlist updated successfully',
      playlist: result.rows[0],
    });
  } catch (error) {
    console.error('Update playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

// Delete playlist
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const result = await db.query(
      'DELETE FROM playlists WHERE id = $1 AND user_id = $2 RETURNING id',
      [id, req.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Playlist not found' });
    }

    res.json({ message: 'Playlist deleted successfully' });
  } catch (error) {
    console.error('Delete playlist error:', error);
    res.status(500).json({ error: 'Server error' });
  }
});

module.exports = router;