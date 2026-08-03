const express = require('express');
const router = express.Router();
const { login, register, getMe } = require('../controllers/auth.controller');
const { protect } = require('../middleware/auth');
const { authorize } = require('../middleware/role');

router.post('/login', login);
router.post('/register', protect, authorize('admin'), register);
router.get('/me', protect, getMe);

module.exports = router;
