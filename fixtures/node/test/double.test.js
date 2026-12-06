// ABOUTME: Test for the Node fixture module.
// ABOUTME: Run by the shared Node workflow through `npm test`.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { double } from '../double.js';

test('doubles a number', () => {
  assert.equal(double(21), 42);
});
