# ERD: CRM фонда недвижимости

Согласовано с `docs/tz_crm_mvp_production.md` (§3) и ресурсами `docs/openapi.yaml`.  
Нотация: **UUID** первичные ключи, мягкое удаление опционально (`deleted_at`).

---

## 1. Диаграмма (Mermaid)

Диаграмма ниже — логическая модель для PostgreSQL (или аналога). Полиморфные `tasks` / `comments` заданы через `(entity_type, entity_id)` с контролем на уровне приложения и частичными индексами.

```mermaid
erDiagram
  organizations ||--o{ funds : owns
  organizations ||--o{ users : employs

  funds ||--o{ deals : pipeline
  funds ||--o{ investors : admits
  funds ||--o{ subscriptions : receives

  users ||--o{ user_roles : has
  roles ||--o{ user_roles : granted
  roles ||--o{ role_permissions : maps
  permissions ||--o{ role_permissions : maps

  users ||--o{ audit_logs : performs
  users ||--o{ leads : owns
  users ||--o{ tasks : assigned
  users ||--o{ comments : writes
  users ||--o{ ic_votes : casts

  leads ||--o{ lead_contacts : links
  contacts ||--o{ lead_contacts : links

  leads ||--o| investors : converts_to
  contacts ||--o{ investors : natural_person
  accounts ||--o{ investors : legal_entity

  investors ||--o{ kyc_cases : has
  investors ||--o{ consents : gives
  investors ||--o{ aml_flags : triggers
  investors ||--o{ subscriptions : places

  kyc_cases ||--o{ kyc_documents : contains
  files ||--o{ kyc_documents : stores

  properties ||--o{ deals : subject
  deals ||--o{ deal_documents : attaches
  files ||--o{ deal_documents : stores

  deals ||--o{ ic_votes : records

  subscriptions ||--o{ payments : settles
  investors ||--o{ communications : receives

  organizations {
    string id PK
    string name
    timestamptz created_at
  }

  funds {
    string id PK
    string organization_id FK
    string name
    string external_uk_fund_id
    timestamptz created_at
  }

  users {
    string id PK
    string organization_id FK
    string email UK
    string display_name
    string status
    timestamptz created_at
  }

  roles {
    string id PK
    string code UK
    string name
  }

  permissions {
    string id PK
    string code UK
    string description
  }

  role_permissions {
    string role_id FK
    string permission_id FK
  }

  user_roles {
    string user_id FK
    string role_id FK
  }

  audit_logs {
    string id PK
    string actor_user_id FK
    string action
    string entity_type
    string entity_id
    string diff_json
    timestamptz created_at
  }

  leads {
    string id PK
    string owner_user_id FK
    string status
    string source
    string utm_json
    timestamptz created_at
    timestamptz updated_at
  }

  contacts {
    string id PK
    string full_name
    string phone
    string email
    timestamptz created_at
  }

  lead_contacts {
    string lead_id FK
    string contact_id FK
    boolean is_primary
  }

  accounts {
    string id PK
    string legal_name
    string inn_masked
    timestamptz created_at
  }

  investors {
    string id PK
    string lead_id FK
    string fund_id FK
    string contact_id FK
    string account_id FK
    string type
    boolean qualified_investor
    string active_kyc_case_id FK
    timestamptz created_at
  }

  kyc_cases {
    string id PK
    string investor_id FK
    string status
    string notes_internal
    timestamptz updated_at
  }

  kyc_documents {
    string id PK
    string kyc_case_id FK
    string file_id FK
    string document_type
    string status
    string reviewed_by_user_id FK
    timestamptz created_at
  }

  aml_flags {
    string id PK
    string investor_id FK
    string flag_type
    string status
    string rationale
    timestamptz created_at
  }

  consents {
    string id PK
    string investor_id FK
    string purpose
    string policy_version
    string channel
    timestamptz recorded_at
  }

  files {
    string id PK
    string storage_key
    string mime_type
    int byte_size
    string checksum
    string uploaded_by_user_id FK
    timestamptz retention_until
    timestamptz created_at
  }

  properties {
    string id PK
    string address_line
    string region_code
    string cadastral_number
    string asset_type
    float area_sqm
    string status
    timestamptz created_at
  }

  deals {
    string id PK
    string property_id FK
    string fund_id FK
    string status
    float amount
    string currency
    timestamptz created_at
  }

  deal_documents {
    string id PK
    string deal_id FK
    string file_id FK
    string doc_role
    timestamptz created_at
  }

  ic_votes {
    string id PK
    string deal_id FK
    string user_id FK
    string decision
    string comment
    timestamptz created_at
  }

  subscriptions {
    string id PK
    string investor_id FK
    string fund_id FK
    string status
    string external_uk_reference
    string idempotency_key UK
    timestamptz created_at
  }

  payments {
    string id PK
    string subscription_id FK
    string provider_ref
    string status
    float amount
    timestamptz created_at
  }

  tasks {
    string id PK
    string title
    string status
    string assignee_user_id FK
    timestamptz due_at
    string entity_type
    string entity_id
    timestamptz created_at
  }

  comments {
    string id PK
    string entity_type
    string entity_id
    string author_user_id FK
    string body
    timestamptz created_at
  }

  communications {
    string id PK
    string investor_id FK
    string template_code
    string channel
    string status
    timestamptz created_at
  }
```

---

## 2. Индексы (рекомендации)

| Таблица | Индекс | Назначение |
|---------|--------|------------|
| `leads` | `(status, created_at DESC)` | Списки CRM |
| `investors` | `(fund_id, created_at DESC)` | Портфель по фонду |
| `kyc_cases` | `(investor_id, status)` | Активный кейс |
| `audit_logs` | `(entity_type, entity_id, created_at DESC)` | Расследования |
| `subscriptions` | `(investor_id)`, `(fund_id, status)` | Операции |
| `tasks` | `(assignee_user_id, status, due_at)` | Рабочий стол |
| `comments` | `(entity_type, entity_id, created_at)` | Лента по сущности |

---

## 3. Соответствие OpenAPI ↔ сущности

| OpenAPI schema (основное) | Таблица(ы) |
|---------------------------|------------|
| `Organization`, `Fund` | `organizations`, `funds` |
| `User`, `Role`, `Permission` | `users`, `roles`, `permissions`, связи |
| `AuditLogEntry` | `audit_logs` |
| `Lead` | `leads` + `contacts` через `lead_contacts` |
| `Investor`, `KycCase`, `KycDocument` | `investors`, `kyc_cases`, `kyc_documents` |
| `Consent` | `consents` |
| `Property`, `Deal`, `IcVote` | `properties`, `deals`, `ic_votes` |
| `Subscription` | `subscriptions` (+ `payments` при появлении в API) |
| `Task`, `Comment` | `tasks`, `comments` |
| Presigned `File*` | `files` |

---

## 4. Отдельный PR

Рекомендуемая ветка: `docs/erd-openapi`. В состав PR: `docs/erd.md`, `docs/openapi.yaml`, перекрёстные ссылки в `docs/tz_crm_mvp_production.md`.
