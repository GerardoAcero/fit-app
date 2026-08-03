const express = require('express');
const router = express.Router();
const {
  getTrucks,
  getTruck,
  createTruck,
  updateTruck,
  deleteTruck
} = require('../controllers/truck.controller');
const { protect } = require('../middleware/auth');
const { authorize } = require('../middleware/role');

router.use(protect);

router.route('/')
  .get(getTrucks)
  .post(authorize('admin', 'empresa'), createTruck);

router.route('/:id')
  .get(getTruck)
  .put(authorize('admin', 'empresa'), updateTruck)
  .delete(authorize('admin', 'empresa'), deleteTruck);

module.exports = router;
