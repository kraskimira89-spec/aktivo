# AKTIVO

Фонд коллективных инвестиций в недвижимость: документация, CRM, инвест-платформа и аналитика.

## Документы (с чего начать)

| Документ | Описание |
|----------|----------|
| [docs/aktivo-analysis.md](docs/aktivo-analysis.md) | Анализ платформы AKTIVO (продукт, витрина, кабинет, контуры) |
| [docs/npa/](docs/npa/) | НПА: 156-ФЗ, 259-ФЗ, нормативы ЦБ — конспекты для проектирования |
| [docs/fund-structure.md](docs/fund-structure.md) | Структура фонда и провайдеры |
| [docs/roadmap.md](docs/roadmap.md) | Дорожная карта |
| [docs/erd.md](docs/erd.md) | Логическая модель данных (ERD) |
| [docs/openapi.yaml](docs/openapi.yaml) | Контракт API CRM |
| [docs/tz_crm_mvp_production.md](docs/tz_crm_mvp_production.md) | ТЗ CRM MVP |
| [analytics/financial-model.xlsx](analytics/financial-model.xlsx) | Шаблон финансовой модели фонда |
| [legal/due-diligence.md](legal/due-diligence.md) | Чек-лист Due Diligence объектов |

Расширенные заметки и краул (объём) — локально в `research/` (каталог в `.gitignore`).

## Структура репозитория

| Каталог | Назначение |
|---------|------------|
| `docs/` | Документация, НПА, дорожные карты |
| `crm/` | CRM (frontend, backend, миграции БД) |
| `platform/` | Сайт: лендинг, ЛК, вторичный рынок |
| `analytics/` | Финмодели, исследования рынка |
| `legal/` | Юридические шаблоны и чек-листы |

## Python: окружение и зависимости

```powershell
cd aktivo
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -U pip
pip install -r requirements.txt
```

Для Jupyter: `jupyter lab` из активированного `.venv` (ноутбуки — `notebooks/`).
