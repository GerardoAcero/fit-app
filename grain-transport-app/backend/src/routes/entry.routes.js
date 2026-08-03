const express = require('express');
const router = express.Router();
const {
  getEntries,
  getEntry,
  createEntry,
  updateEntry,
  approveEntry,
  rejectEntry,
  syncEntries
} = require('../controllers/entry.controller');
const { protect } = require('../middleware/auth');
const { authorize } = require('../middleware/role');

router.use(protect);

router.route('/')
  .get(getEntries)
  .post(authorize('admin', 'empresa', 'operador'), createEntry);

router.post('/sync', syncEntries);

router.route('/:id')
  .get(getEntry)
  .put(authorize('admin', 'empresa', 'operador'), updateEntry);

router.put('/:id/approve', authorize('admin'), approveEntry);
router.put('/:id/reject', authorize('admin'), rejectEntry);

module.exports = router;
