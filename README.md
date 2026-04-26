# AKTIVO

Фонд коллективных инвестиций в недвижимость: документация, CRM, инвест-платформа и аналитика.

## Структура репозитория

| Каталог | Назначение |
|---------|------------|
| `docs/` | Документация, НПА, дорожные карты |
| `crm/` | CRM (frontend, backend, миграции БД) |
| `platform/` | Сайт: лендинг, ЛК, вторичный рынок |
| `analytics/` | Финмодели, исследования рынка, визуализация |
| `legal/` | Шаблоны юридических документов |

Исследовательские выгрузки (объём) — в `research/`, каталог в `.gitignore`.

## Python: окружение и зависимости

```powershell
cd aktivo
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -U pip
pip install -r requirements.txt
```

Для Jupyter: из корня с активированным `.venv` — `jupyter lab` (ноутбуки — каталог `notebooks/`).

## Существующие артефакты

- OpenAPI и ТЗ CRM: `docs/openapi.yaml`, `docs/tz_crm_mvp_production.md`
- ERD: `docs/erd.md`
