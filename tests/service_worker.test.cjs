const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

test('a newly installed worker revalidates the HTTP cache for every release file', async () => {
    const scope = 'https://example.test/kolpamania/';
    const files = ['index.html', 'index.pck', 'index.wasm'];
    const worker = fs.readFileSync('packaging/service-worker.js', 'utf8')
        .replace('__BUILD_HASH__', 'new-release')
        .replace('__BUILD_FILES__', JSON.stringify(files));
    const listeners = new Map();
    let requests;

    vm.runInNewContext(worker, {
        URL,
        Request,
        self: {
            registration: {scope},
            addEventListener: (name, listener) => listeners.set(name, listener),
        },
        caches: {
            open: async () => ({addAll: async (received) => {requests = received;}}),
        },
    });

    let setup;
    listeners.get('install')({waitUntil: (work) => {setup = work;}});
    await setup;
    assert.deepEqual(Array.from(requests, (request) => request.url), files.map((file) => scope + file));
    for (const request of requests) {
        assert.equal(request.cache, 'no-cache');
    }
});
