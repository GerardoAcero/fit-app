const express = require('express');
const router = express.Router();
const { getDashboard, exportToExcel } = require('../controllers/report.controller');
const { protect } = require('../middleware/auth');
const { authorize } = require('../middleware/role');

router.use(protect);

router.get('/dashboard', authorize('admin'), getDashboard);
router.get('/export/excel', exportToExcel);

module.exports = router;
