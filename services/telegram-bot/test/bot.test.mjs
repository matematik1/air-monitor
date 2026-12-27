import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';
import { reset, state } from 'sdk';
import message from '../tgcloud/handlers/message.js';
import deliver from '../tgcloud/tasks/deliver.js';
import setup from '../tgcloud/tasks/setup.js';

const from = (text, extra = {}) => ({ chat: { id: 7, type: 'private' }, from: { language_code: 'uk' }, text, ...extra });
const nonce = 'A'.repeat(39) + '_';

beforeEach(reset);

test('start with a valid link answers with the code', async () => {
  state.answers.bot_start = '042137';
  await message(from(`/start ${nonce}`));
  assert.deepEqual(state.rpc[0].body, { p_secret: 's'.repeat(43), p_nonce: nonce, p_chat_id: 7 });
  assert.match(state.sent[0].text, /042137/);
});

test('used or unknown link explains what to do', async () => {
  state.answers.bot_start = null;
  await message(from(`/start ${nonce}`));
  assert.match(state.sent[0].text, /не діє/);
});

test('plain start and malformed links never reach the backend', async () => {
  for (const text of ['/start', '/start short', `/start ${nonce}'; drop`, 'привіт']) await message(from(text));
  assert.equal(state.rpc.length, 0);
  assert.equal(state.sent.length, 4);
});

test('groups are ignored', async () => {
  await message(from(`/start ${nonce}`, { chat: { id: -5, type: 'group' } }));
  assert.equal(state.rpc.length + state.sent.length, 0);
});

test('flood is limited per chat', async () => {
  for (let i = 0; i < 15; i++) await message(from('x'));
  assert.equal(state.sent.length, 10);
});

test('stop unlinks, English users get English', async () => {
  state.answers.bot_stop = true;
  await message(from('/stop', { from: { language_code: 'en-GB' } }));
  assert.match(state.sent[0].text, /Alerts are off/);
});

test('backend failure is reported without details', async () => {
  state.status = 500;
  await message(from('/stop'));
  assert.match(state.sent[0].text, /Спробуйте за хвилину/);
});

test('delivers, acknowledges and drops chats that blocked the bot', async () => {
  state.answers.bot_claim = [
    { id: 'a', chat_id: 1, body: 'one' },
    { id: 'b', chat_id: 2, body: 'two' },
    { id: 'c', chat_id: 3, body: 'three' },
  ];
  state.failFor = { 2: 403 };
  await deliver();
  const ack = state.rpc.at(-1);
  assert.equal(ack.name, 'bot_ack');
  assert.deepEqual([ack.body.p_sent, ack.body.p_blocked], [['a', 'c'], [2]]);
});

test('stops at the Telegram rate limit and keeps the rest queued', async () => {
  state.answers.bot_claim = [{ id: 'a', chat_id: 1, body: '1' }, { id: 'b', chat_id: 2, body: '2' }];
  state.failFor = { 1: 429 };
  await deliver();
  assert.deepEqual(state.rpc.at(-1).body.p_sent, []);
  assert.deepEqual(state.rpc.at(-1).body.p_untried, ['a', 'b']);
  assert.equal(state.sent.length, 0);
});

test('confirms what was sent before the connection broke', async () => {
  state.answers.bot_claim = [{ id: 'a', chat_id: 1, body: '1' }, { id: 'b', chat_id: 2, body: '2' }];
  state.failFor = { 2: 'network' };
  await assert.rejects(deliver());
  assert.deepEqual(state.rpc.at(-1).body.p_sent, ['a']);
  assert.deepEqual(state.rpc.at(-1).body.p_untried, []);
});

test('a refused text disconnects nobody, a missing chat does', async () => {
  state.answers.bot_claim = [{ id: 'a', chat_id: 1, body: '1' }, { id: 'b', chat_id: 2, body: '2' }];
  state.failFor = { 1: 400, 2: [400, 'Bad Request: chat not found'] };
  await deliver();
  assert.deepEqual(state.rpc.at(-1).body.p_blocked, [2]);
});

test('an idle minute makes one call only', async () => {
  state.answers.bot_claim = [];
  await deliver();
  assert.equal(state.rpc.length, 1);
});

test('setup stores the secret and returns the bot name', async () => {
  await assert.rejects(setup({ secret: 'short' }));
  assert.deepEqual(await setup({ secret: 'x'.repeat(43) }), { username: 'air_test_bot' });
  assert.equal(state.kv.get('bridge_secret'), 'x'.repeat(43));
});
