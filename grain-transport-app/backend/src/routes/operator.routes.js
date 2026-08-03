const express = require('express');
const router = express.Router();
const {
  getOperators,
  getOperator,
  createOperator,
  updateOperator,
  deleteOperator
} = require('../controllers/operator.controller');
const { protect } = require('../middleware/auth');
const { authorize } = require('../middleware/role');

router.use(protect);

router.route('/')
  .get(getOperators)
  .post(authorize('admin', 'empresa'), createOperator);

router.route('/:id')
  .get(getOperator)
  .put(authorize('admin', 'empresa'), updateOperator)
  .delete(authorize('admin', 'empresa'), deleteOperator);

module.exports = router;
