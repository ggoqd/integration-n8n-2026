# Интеграция CMS → БД исторических данных → Report API (n8n)

Интеграционное приложение для курса «Интеграция систем, разработка интеграционных сервисов».

Приложение по расписанию:
1. забирает текущий набор деталей со склада из **CMS** (REST API с пагинацией);
2. сохраняет их в **БД исторических данных** (PostgreSQL), не теряя детали, которые пропали из CMS;
3. формирует **CSV** со всеми деталями из БД и отправляет его в **Report API**.

## Стек

| Компонент | Технология | Назначение |
|---|---|---|
| Интеграционная платформа | **n8n** | оркестрация потоков, расписание, HTTP, работа с БД |
| БД исторических данных | **PostgreSQL 16** | хранение всех деталей, включая удалённые |
| Контейнеризация | **Docker Compose** | запуск всего окружения одной командой |
| Логика преобразования | JavaScript (узел Code в n8n) | сборка CSV |

## Архитектура

```mermaid
flowchart LR
    T([Расписание<br/>каждые 2 ч]) --> CMS
    subgraph EXT[Внешнее API курса]
        CMS[CMS<br/>GET /cms/spares<br/>Basic Auth]
        AUTH[POST /auth/token]
        REP[Report API<br/>POST /report/csv<br/>Bearer]
    end
    subgraph APP[Docker Compose]
        N8N[n8n<br/>workflow sync]
        PG[(PostgreSQL<br/>таблица spares)]
    end
    CMS -- JSON, постранично --> N8N
    N8N -- upsert / soft delete --> PG
    PG -- все записи --> N8N
    N8N -- логин/пароль --> AUTH
    AUTH -- token --> N8N
    N8N -- CSV UTF-8 ';' --> REP
```

## Структура репозитория

```
├── docker-compose.yml         # postgres + n8n-init + n8n
├── .env.example               # шаблон настроек (секреты в .env, он не в git)
├── db/
│   └── init.sql               # создание таблицы spares
├── n8n/
│   ├── init.sh                # автонастройка n8n при запуске
│   ├── make-credentials.js    # создание Credentials из .env
│   └── workflows/
│       └── sync.json          # схема (workflow) синхронизации
├── DOC.md                     # проектные решения и EIP-паттерны
└── README.md
```

## Быстрый старт

Требуется Docker Desktop (или Docker Engine + Compose v2).

```bash
git clone <ссылка на этот репозиторий>
cd integration-n8n
cp .env.example .env      # заполнить логин/пароль и пароль БД
docker compose up -d
```

Дальше всё происходит автоматически:
- `postgres` создаёт таблицу `spares` из `db/init.sql`;
- одноразовый контейнер `n8n-init` создаёт Credentials из `.env`, импортирует `n8n/workflows/sync.json` и публикует схему;
- `n8n` запускается и выполняет синхронизацию по расписанию.

Редактор n8n: <http://localhost:5678> (при первом входе нужно создать локальный аккаунт владельца).

Проверка запуска:
```bash
docker compose ps -a              # postgres, n8n — Up; n8n-init — Exited (0)
docker compose logs n8n-init      # журнал автонастройки
```

### Переменные окружения (`.env`)

| Переменная | Описание |
|---|---|
| `STUDENT_USERNAME`, `STUDENT_PASSWORD` | учётная запись студента (CMS Basic Auth и `/auth/token`) |
| `DB_USER`, `DB_PASSWORD` | пользователь БД исторических данных |
| `N8N_ENCRYPTION_KEY` | ключ шифрования Credentials в n8n; после первого запуска не менять |


## Эксплуатация

Резервная копия БД исторических данных:
```bash
docker compose exec postgres pg_dump -U n8n_user history > backup.sql
```

Восстановление (например, на другом компьютере):
```bash
docker compose exec -T postgres psql -U n8n_user history < backup.sql
```

Обновить схему из репозитория (если она уже была импортирована ранее):
```bash
docker compose exec n8n rm /home/node/.n8n/.workflow-imported
docker compose run --rm n8n-init
docker compose restart n8n
```

После правок схемы в редакторе: `⋯ → Download` → заменить `n8n/workflows/sync.json` → commit.


