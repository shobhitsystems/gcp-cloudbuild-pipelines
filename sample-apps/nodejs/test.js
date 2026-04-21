const assert = require('assert');
console.log('Running Node.js pipeline tests...');
assert.ok(process.version.startsWith('v'), 'Node version must start with v');
assert.ok(Number(process.env.PORT || 8080) > 0, 'PORT must be positive');
console.log('✓ All tests passed');
