// Формирует файл credentials для n8n из переменных окружения (.env).
// ID фиксированные: на них ссылаются узлы в схеме workflows/sync.json.
const e = process.env;
const required = ['API_BASE_URL', 'STUDENT_USERNAME', 'STUDENT_PASSWORD', 'HISTORY_DB_USER', 'HISTORY_DB_PASSWORD'];
for (const k of required) {
  if (!e[k] || e[k].includes('CHANGE_ME')) {
    console.error(`[init] Не задана переменная ${k} — заполните .env`);
    process.exit(1);
  }
}

const credentials = [
  {
    id: 'PgHistory0000001',
    name: 'Postgres (история)',
    type: 'postgres',
    data: {
      host: 'postgres',          
      port: 5432,
      database: 'history',
      user: e.HISTORY_DB_USER,
      password: e.HISTORY_DB_PASSWORD,
      ssl: 'disable',
    },
  },
  {
    id: 'CmsBasicAuth0001',
    name: 'CMS Basic Auth',
    type: 'httpBasicAuth',
    data: { user: e.STUDENT_USERNAME, password: e.STUDENT_PASSWORD },
  },
];

process.stdout.write(JSON.stringify(credentials, null, 2));