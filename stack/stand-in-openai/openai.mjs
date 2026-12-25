// A stand-in for OpenAI: its sign-in, its model catalog, and a scripted Responses API that refuses
// what the ChatGPT plan refuses. Never the live service.
import { createHash, createSign, generateKeyPairSync, randomUUID } from 'node:crypto';
import { createServer } from 'node:http';
import { setTimeout as sleep } from 'node:timers/promises';

const issuer = 'http://openai:9000';
const browser = process.env.BROWSER_URL;
const { privateKey, publicKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
const codes = new Map();
const tokens = new Set();
const calls = [];

const b64 = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');
const sign = (claims) => {
  const data = `${b64({ alg: 'RS256', kid: 'k', typ: 'JWT' })}.${b64(claims)}`;
  return `${data}.${createSign('RSA-SHA256').update(data).sign(privateKey, 'base64url')}`;
};

const UNSUPPORTED = ['background', 'conversation', 'max_output_tokens', 'max_tool_calls', 'metadata',
  'moderation', 'multi_agent', 'prompt', 'prompt_cache_retention', 'safety_identifier', 'temperature',
  'top_logprobs', 'top_p', 'truncation', 'user', 'previous_response_id'];

function refusal(body) {
  if (body.store !== false || body.stream !== true) return 'store/stream';
  if (!Array.isArray(body.input)) return 'input';
  const field = UNSUPPORTED.find((name) => name in body);
  if (field) return field;
  if ((body.tools ?? []).some((tool) => tool.type !== 'namespace')) return 'tools';
  if (body.input.some((item) => item.type === 'function_call' && !item.namespace)) return 'input.namespace';
}

// One tool call per answer, by how many results the history already has.
const SCRIPT = [
  ['commit_work_item', { understanding: 'I will write the greeting to a file and return it.' }],
  ['shell', { command: 'echo "hello from the ChatGPT plan" > greeting.txt && cat greeting.txt' }],
  ['return_result', { result: 'Wrote greeting.txt: hello from the ChatGPT plan' }],
];

async function respond(body, res) {
  const names = (body.tools ?? []).flatMap((group) => group.tools.map((tool) => tool.name));
  const step = body.input.filter((item) => item.type === 'function_call_output').length;
  const find = (wanted) => names.find((name) => name === wanted || name.endsWith(wanted));
  const [wanted, args] = SCRIPT[step] ?? [];
  res.writeHead(200, { 'content-type': 'text/event-stream' });
  const send = (event) => res.write(`event: ${event.type}\ndata: ${JSON.stringify(event)}\n\n`);
  const id = `resp_${randomUUID()}`;
  send({ type: 'response.created', response: { id, status: 'in_progress' } });
  if (wanted) {
    const item = { id: `fc_${step}`, type: 'function_call', call_id: `call_${step}`, namespace: 'ducktory', name: find(wanted) ?? wanted, arguments: '' };
    const text = JSON.stringify(args);
    send({ type: 'response.output_item.added', output_index: 0, item });
    send({ type: 'response.function_call_arguments.delta', output_index: 0, item_id: item.id, delta: text });
    send({ type: 'response.function_call_arguments.done', output_index: 0, item_id: item.id, arguments: text });
    send({ type: 'response.output_item.done', output_index: 0, item: { ...item, arguments: text } });
  } else {
    for (const delta of ['All ', 'done', '.']) {
      send({ type: 'response.output_text.delta', output_index: 0, content_index: 0, item_id: 'msg', delta });
      await sleep(1000);
    }
  }
  const usage = { input_tokens: 10000, input_tokens_details: { cached_tokens: 4000 }, output_tokens: 1000, output_tokens_details: { reasoning_tokens: 0 }, total_tokens: 11000 };
  send({ type: 'response.completed', response: { id, status: 'completed', output: [], usage } });
  res.end();
}

createServer(async (req, res) => {
  const url = new URL(req.url, issuer);
  const chunks = [];
  for await (const chunk of req) chunks.push(chunk);
  const text = Buffer.concat(chunks).toString();
  const json = (status, value) => {
    res.writeHead(status, { 'content-type': 'application/json' });
    res.end(JSON.stringify(value));
  };
  const signedIn = tokens.has(req.headers.authorization?.replace('Bearer ', ''));
  switch (url.pathname) {
    case '/.well-known/openid-configuration':
      return json(200, {
        issuer, authorization_endpoint: `${browser}/authorize`, token_endpoint: `${issuer}/token`,
        revocation_endpoint: `${issuer}/revoke`, jwks_uri: `${issuer}/jwks`, response_types_supported: ['code'],
        subject_types_supported: ['public'], id_token_signing_alg_values_supported: ['RS256'],
      });
    case '/jwks':
      return json(200, { keys: [{ ...publicKey.export({ format: 'jwk' }), kid: 'k', use: 'sig', alg: 'RS256' }] });
    case '/authorize': {
      const query = Object.fromEntries(url.searchParams);
      const code = randomUUID();
      codes.set(code, query);
      const back = new URL(query.redirect_uri);
      back.search = new URLSearchParams({ code, state: query.state, client_id: 'oaiapp_stand_in' });
      res.writeHead(302, { location: back.href });
      return res.end();
    }
    case '/token': {
      const form = Object.fromEntries(new URLSearchParams(text));
      const query = codes.get(form.code);
      if (form.grant_type === 'authorization_code') {
        const challenge = createHash('sha256').update(form.code_verifier).digest('base64url');
        if (query?.redirect_uri !== form.redirect_uri || query.code_challenge !== challenge)
          return json(400, { error: 'invalid_grant' });
      }
      const access_token = randomUUID();
      tokens.add(access_token);
      const now = Math.floor(Date.now() / 1000);
      return json(200, {
        access_token, refresh_token: randomUUID(), token_type: 'Bearer', expires_in: 3600,
        scope: 'openid profile email offline_access resource.invoke chatgpt.tokens.use.direct',
        ...(query && { id_token: sign({ iss: issuer, aud: form.client_id, sub: 'user-1', email: 'stand-in@example.com', nonce: query.nonce, iat: now, exp: now + 600 }) }),
      });
    }
    case '/revoke':
      return json(200, {});
    case '/v1/models':
      if (!signedIn) return json(401, { detail: 'unauthorized' });
      return json(200, { models: [{ slug: 'gpt-6-luna', visibility: 'list', context_window: 272000 }] });
    case '/v1/responses': {
      if (!signedIn) return json(401, { detail: 'unauthorized' });
      const body = JSON.parse(text);
      const param = refusal(body);
      calls.push({ param, bytes: text.length, keys: Object.keys(body), tools: body.tools?.[0]?.tools?.length });
      if (param) return json(400, { error: { code: 'subscription_sharing_unsupported_capability', param, message: `unsupported: ${param}` } });
      return respond(body, res);
    }
    case '/calls':
      return json(200, calls);
    default:
      return json(404, {});
  }
}).listen(9000, () => console.log('stand-in for OpenAI on 9000'));
