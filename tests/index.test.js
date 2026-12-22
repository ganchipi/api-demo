const request = require('supertest');
const app = require('../src/index');

describe('GET /', () => {
  it('debería devolver 200 y el mensaje correcto', async () => {
    const res = await request(app).get('/');
    expect(res.statusCode).toBe(200);
    expect(res.body).toEqual({ message: 'CI/CD Pipeline - ganchipi', version: '1.0.0' });
  });
});

describe('GET /health', () => {
  it('debería devolver 200 y status ok', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('ok');
  });
});
