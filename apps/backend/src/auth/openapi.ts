import { z } from 'zod';
import * as input from './contracts';

const area = z.strictObject({ id: z.uuid(), name: z.string() });
const me = z.strictObject({
  user: z.strictObject({ id: z.uuid(), email: z.email() }),
  memberships: z.array(
    z.strictObject({
      id: z.uuid(),
      workspace: area,
      roles: z.array(input.role),
    }),
  ),
  context: input.selection.nullable(),
});

const credentials = { email: 'demo@example.test', password: 'synthetic-password' };
const code = 'a'.repeat(32);
const workspace = { id: 'b93291ce-0851-4803-92c2-a5aac031ec07', name: 'Fen' };
const choice = { membershipId: 'c9fb2472-8e61-44d7-84cf-e9d308a56646', role: 'teacher' };
const examples: Record<string, { request?: object; response?: object }> = {
  health: { response: { status: 'ok' } },
  register: { request: credentials },
  verifyEmail: { request: { code, password: credentials.password } },
  login: { request: credentials, response: { token: 'b'.repeat(64) } },
  forgot: { request: { email: credentials.email } },
  reset: { request: { code, password: 'synthetic-replacement' } },
  me: { response: {
    user: { id: '10348bad-84bc-42a6-8e21-bf6faa4785f8', email: credentials.email },
    memberships: [{ id: choice.membershipId, workspace, roles: [choice.role] }],
    context: choice,
  } },
  selectContext: { request: choice, response: choice },
  createWorkspace: { request: { name: workspace.name }, response: workspace },
};

const json = (type: z.ZodType, example?: object) => ({
  'application/json': { schema: z.toJSONSchema(type, { io: 'input' }), example },
});
const codes: Record<string, [string, ...string[]]> = {
  400: ['INVALID_INPUT', 'INVALID_CODE', 'REQUEST_FAILED'],
  401: ['UNAUTHORIZED'],
  403: ['CONTEXT_FORBIDDEN'],
  409: ['WORKSPACE_EXISTS'],
  429: ['RATE_LIMITED'],
  500: ['REQUEST_FAILED'],
  503: ['DATABASE_UNAVAILABLE', 'MAIL_UNAVAILABLE'],
};
const error = (status: string) => json(
  z.strictObject({ code: z.enum(codes[status]) }),
  { code: codes[status][0] },
);
function endpoint(
  method: string,
  operationId: string,
  status: number,
  secured: boolean,
  body?: z.ZodType,
  output?: z.ZodType,
) {
  return {
    [method]: {
      operationId,
      security: secured ? [{ bearer: [] }] : [],
      ...(body && { requestBody: { required: true, content: json(body, examples[operationId].request) } }),
      responses: {
        [status]: { description: 'Başarılı', ...(output && { content: json(output, examples[operationId].response) }) },
        ...Object.fromEntries(
          Object.entries({
            400: operationId === 'verifyEmail'
              ? 'Geçersiz istek, süresi geçmiş kod veya kod ve kayıt şifresi uyuşmazlığı'
              : 'Geçersiz istek veya kod',
            401: 'Geçersiz kimlik veya oturum',
            403: 'Yetkisiz seçim',
            409: 'Alan zaten mevcut',
            429: 'İstek sınırı veya geçici kapasite aşımı',
            500: 'Sunucu hatası',
            503: 'Veritabanı veya posta hizmeti yapılandırılmadı',
          })
            .filter(
              ([code]) =>
                code === '500' ||
                (operationId !== 'health' &&
                  (code === '429' ||
                    (code === '401' && (secured || operationId === 'login')) ||
                    (code === '403' && operationId === 'selectContext') ||
                    (code === '409' && operationId === 'createWorkspace') ||
                    code === '503' ||
                    (code === '400' && body))),
            )
            .map(([code, description]) => [code, { description, content: error(code) }]),
        ),
      },
    },
  };
}

export const openapi = {
  openapi: '3.1.0',
  info: { title: 'Ders Defteri', version: '1.0.0' },
  servers: [{ url: '/api/v1' }],
  components: { securitySchemes: { bearer: { type: 'http', scheme: 'bearer' } } },
  paths: {
    '/health': endpoint(
      'get',
      'health',
      200,
      false,
      undefined,
      z.strictObject({ status: z.literal('ok') }),
    ),
    '/auth/register': endpoint('post', 'register', 202, false, input.credentials),
    '/auth/verify-email': endpoint('post', 'verifyEmail', 204, false, input.verification),
    '/auth/login': endpoint(
      'post',
      'login',
      200,
      false,
      input.credentials,
      z.strictObject({ token: z.string() }),
    ),
    '/auth/password/forgot': endpoint('post', 'forgot', 202, false, input.recovery),
    '/auth/password/reset': endpoint('post', 'reset', 204, false, input.replacement),
    '/me': endpoint('get', 'me', 200, true, undefined, me),
    '/me/context': endpoint('put', 'selectContext', 200, true, input.selection, input.selection),
    '/workspaces': endpoint('post', 'createWorkspace', 201, true, input.workspace, area),
    '/auth/logout': endpoint('post', 'logout', 204, true),
  },
};
if (require.main === module) console.log(JSON.stringify(openapi, null, 2));
