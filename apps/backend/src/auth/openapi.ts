import {classroomPaths} from '../classroom/openapi';
import { financePaths } from '../finance/openapi';
import { reportPaths } from '../reports/openapi';
import { subscriptionPaths } from '../subscription/openapi';
import { adminPaths } from '../admin/openapi';
import { agendaPaths } from '../agenda/openapi';
import { messagePaths } from '../messages/openapi';
import { summaryPaths } from '../summaries/openapi';
import { notificationPaths } from '../notifications/openapi';
import { price } from '../lessons/contracts';
import { learningPaths } from '../learning/openapi';
import { lessonPaths } from '../lessons/openapi';
import { z } from 'zod';
import * as invites from '../invitations/contracts';
import { redeem } from '../invitations/code';
import * as input from './contracts';
import { pageSize, studentId, studentInput, studentQuery } from '../students/contracts';

const summary = z.strictObject({
  id: studentId, fullName: z.string(), subject: z.string(), grade: z.string().nullable(),
  ...price,
});
const profile = summary.extend({ goal: z.string().nullable() });
const studentPage = z.strictObject({
  items: z.array(summary), total: z.int().nonnegative(), page: z.int().positive(), pageSize: z.literal(pageSize),
});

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
  linkedStudents: z.array(z.strictObject({ fullName: z.string(), subject: z.string() })),
});

const credentials = { email: 'demo@example.test', password: 'synthetic-password' };
const code = 'a'.repeat(32);
const workspace = { id: 'b93291ce-0851-4803-92c2-a5aac031ec07', name: 'Fen' };
const choice = { membershipId: 'c9fb2472-8e61-44d7-84cf-e9d308a56646', role: 'teacher' };
const examples: Record<string, { request?: object; response?: object }> = {
  issueInvitation: { request: { email: credentials.email, role: 'guardian' } },
  listInvitations: { response: { items: [] } },
  revokeInvitation: { request: { linked: false } },
  previewInvitation: { request: { code: 'ABCD2345EFGH6789' }, response: { workspace: 'Fen', role: 'guardian' } },
  acceptInvitation: { request: { code: 'ABCD2345EFGH6789' } },
  createStudent: { request: { fullName: 'Örnek Öğrenci', subject: 'Fizik' } },
  listStudents: { response: { items: [], total: 0, page: 1, pageSize } },
  getStudent: {},
  health: { response: { status: 'ok' } },
  register: { request: credentials },
  verifyEmail: { request: { code, password: credentials.password } },
  login: { request: credentials, response: { token: 'b'.repeat(64) } },
  forgot: { request: { email: credentials.email } },
  reset: { request: { code, password: 'synthetic-replacement' } },
  me: { response: {
    user: { id: '10348bad-84bc-42a6-8e21-bf6faa4785f8', email: credentials.email },
    memberships: [{ id: choice.membershipId, workspace, roles: [choice.role] }],
    context: choice, linkedStudents: [],
  } },
  selectContext: { request: choice, response: choice },
  createWorkspace: { request: { name: workspace.name }, response: workspace },
};

const json = (type: z.ZodType, example?: object) => ({
  'application/json': { schema: z.toJSONSchema(type, { io: 'input' }), example },
});
const codes: Record<string, [string, ...string[]]> = {
  400: ['INVALID_INPUT', 'REQUEST_FAILED'],
  401: ['UNAUTHORIZED'],
  403: ['CONTEXT_FORBIDDEN'],
  404: ['STUDENT_NOT_FOUND'],
  409: ['WORKSPACE_EXISTS'],
  429: ['RATE_LIMITED'],
  500: ['REQUEST_FAILED'],
  503: ['DATABASE_UNAVAILABLE', 'MAIL_UNAVAILABLE'],
};
const error = (options: [string, ...string[]]) => json(
  z.strictObject({ code: z.enum(options) }),
  { code: options[0] },
);
function endpoint(
  method: string,
  operationId: string,
  status: number,
  secured: boolean,
  body?: z.ZodType,
  output?: z.ZodType,
) {
  const invitation = operationId.includes('Invitation');
  const manages = invitation && !['previewInvitation', 'acceptInvitation'].includes(operationId);
  const students = ['listStudents', 'getStudent', 'createStudent'].includes(operationId);
  const verifiesCode = operationId === 'verifyEmail' || operationId === 'resetPassword';
  const errors: typeof codes = { ...codes };
  if (verifiesCode) errors[400] = ['INVALID_INPUT', 'INVALID_CODE', 'REQUEST_FAILED'];
  if (invitation) {
    errors[404] = ['INVITATION_NOT_FOUND'];
    errors[409] = ['LINK_CONFLICT'];
    errors[503] = ['DATABASE_UNAVAILABLE'];
  }
  if (students) errors[409] = ['REQUEST_CONFLICT'];
  return {
    [method]: {
      operationId,
      ...(manages && {
        description: 'Yalnız etkin alan sahibi. 24 saatlik tek kullanımlık kod yalnız üretildiğinde döner. Aynı kayıt, e-posta ve rol için yeni kod önceki bekleyen kodu iptal eder.',
        parameters: (operationId === 'revokeInvitation' ? ['id', 'invitationId'] : ['id']).map(name => ({
          name, in: 'path', required: true, schema: z.toJSONSchema(z.uuid()),
        })),
      }),
      ...(invitation && !manages && { description: 'Doğrulanmış alıcı hesabı gerekir. Önizleme kodu tüketmez ve öğrenci bilgisi döndürmez.' }),
      ...(students && { description: 'Yalnız etkin alanın sahibi olan öğretmen. Alan oturumdan belirlenir.' }),
      ...(operationId === 'listStudents' && {
        parameters: Object.entries(studentQuery.shape).map(([name, type]) => ({
          name, in: 'query', required: false, schema: z.toJSONSchema(type.unwrap()),
          description: name === 'q' ? 'Türkçe harfler düz karşılıklarıyla da eşleşir' : 'İlk sayfa 1, en yeni kayıt önce, 20 kayıt',
        })),
      }),
      ...(operationId === 'getStudent' && {
        parameters: [{ name: 'id', in: 'path', required: true, schema: z.toJSONSchema(studentId) }],
      }),
      security: secured ? [{ bearer: [] }] : [],
      ...(body && { requestBody: { required: true, content: json(body, examples[operationId].request) } }),
      responses: {
        [status]: { description: 'Başarılı', ...(output && { content: json(output, examples[operationId].response) }) },
        ...Object.fromEntries(
          Object.entries({
            400: operationId === 'verifyEmail'
              ? 'Geçersiz istek, süresi geçmiş kod veya kod ve kayıt şifresi uyuşmazlığı'
              : verifiesCode ? 'Geçersiz istek veya kod' : 'Geçersiz istek',
            401: 'Geçersiz kimlik veya oturum',
            403: 'Yetkisiz seçim',
            404: invitation ? 'Davet veya hedef kullanılamıyor' : 'Öğrenci bu alanda bulunamadı',
            409: invitation ? 'Bağlantı çakışıyor' : students ? 'İstek kimliği farklı bilgilerle kullanıldı' : 'Alan zaten mevcut',
            429: 'İstek sınırı veya geçici kapasite aşımı',
            500: 'Sunucu hatası',
            503: invitation ? 'Veritabanı yapılandırılmadı' : 'Veritabanı veya posta hizmeti yapılandırılmadı',
          })
            .filter(
              ([code]) =>
                code === '500' ||
                (operationId !== 'health' &&
                  (code === '429' ||
                    (code === '401' && (secured || operationId === 'login')) ||
                    (code === '403' && (manages || students || operationId === 'selectContext')) ||
                    (code === '404' && (invitation || operationId === 'getStudent')) ||
                    (code === '409' && ['createWorkspace', 'createStudent', 'issueInvitation'].includes(operationId)) ||
                    code === '503' ||
                    (code === '400' && (body || students || manages)))),
            )
            .map(([code, description]) => [code, {
              description,
              content: error(errors[code]),
            }]),
        ),
      },
    },
  };
}

export const openapi = {
  openapi: '3.1.0',
  info: { title: 'Ders Defteri', version: '1.0.0' },
  servers: [{ url: '/api/v1' }],
  components: { securitySchemes: { bearer: { type: 'http', scheme: 'bearer' }, admin: { type: 'http', scheme: 'bearer' } } },
  paths: {
    ...lessonPaths,
    ...classroomPaths,
    ...learningPaths,
    ...financePaths,
    ...reportPaths,
    ...subscriptionPaths,
    ...notificationPaths,
    ...summaryPaths,
    ...messagePaths,
    ...agendaPaths,
    ...adminPaths,
    '/students/{id}/invitations': {
      ...endpoint('get', 'listInvitations', 200, true, undefined, invites.page),
      ...endpoint('post', 'issueInvitation', 201, true, invites.issue, invites.issued),
    },
    '/students/{id}/invitations/{invitationId}/revoke': endpoint('post', 'revokeInvitation', 204, true, invites.revocation),
    '/invitations/preview': endpoint('post', 'previewInvitation', 200, true, redeem, invites.preview),
    '/invitations/accept': endpoint('post', 'acceptInvitation', 204, true, redeem),
    '/students': {
      ...endpoint('post', 'createStudent', 201, true, studentInput, profile),
      ...endpoint('get', 'listStudents', 200, true, undefined, studentPage),
    },
    '/students/{id}': endpoint('get', 'getStudent', 200, true, undefined, profile),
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
