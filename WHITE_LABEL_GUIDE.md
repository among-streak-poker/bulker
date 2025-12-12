# 🌊 DataFlow Platform - White Label Implementation Guide

Этот документ содержит пошаговые инструкции по завершению создания white label версии на основе Bulker.

## ✅ Что уже сделано

### 1. Структура проекта
- ✅ Переименованы основные папки:
  - `bulkerapp` → `dataflow-app`
  - `bulkerlib` → `dataflow-core`
  - `jitsubase` → `dataflow-base`
  - `kafkabase` → `messaging`
  - `ingest` → `gateway`
  - `config-keeper` → `config-manager`

### 2. Конфигурация
- ✅ Обновлен `go.work` файл
- ✅ Обновлены основные `go.mod` файлы
- ✅ Создан `docker-compose.yml` для локальной разработки
- ✅ Обновлен `all.Dockerfile` с новыми именами сервисов
- ✅ Создан `Makefile` с командами управления

### 3. Документация
- ✅ Обновлен `README.md` с новым брендингом
- ✅ Создан `DEPLOYMENT.md` с инструкциями по развертыванию
- ✅ Создан скрипт инициализации базы данных

### 4. Мониторинг
- ✅ Конфигурация Prometheus
- ✅ Интеграция с Grafana в docker-compose

## 🔧 Что нужно доделать

### 1. Обновление импортов в Go файлах

Запустите скрипт автоматического ребрендинга:

```bash
cd /workspace/project/dataflow-platform
./rebrand.sh
```

Этот скрипт обновит:
- Все импорты в Go файлах
- Переменные и константы
- Сообщения логирования
- Environment variables
- Документацию

### 2. Ручное обновление специфичных файлов

После запуска скрипта проверьте и обновите вручную:

#### Основные файлы приложений:
```bash
# Обновите main.go файлы
vim dataflow-app/main.go
vim gateway/main.go
vim config-manager/main.go
vim admin/main.go
```

#### Конфигурационные файлы:
```bash
# Проверьте конфигурации
vim dataflow-app/app/app_config.go
vim gateway/config.go
vim config-manager/config.go
```

### 3. Обновление зависимостей

```bash
# Синхронизация workspace
go work sync

# Обновление зависимостей в каждом модуле
cd dataflow-app && go mod tidy
cd ../dataflow-core && go mod tidy
cd ../dataflow-base && go mod tidy
cd ../messaging && go mod tidy
cd ../gateway && go mod tidy
cd ../config-manager && go mod tidy
```

### 4. Тестирование

```bash
# Сборка проекта
make build-local

# Запуск тестов
make test

# Запуск локально
make run-local

# Проверка API
make test-api
```

## 🎨 Кастомизация под ваш бренд

### 1. Замените названия и описания

В файле `rebrand.sh` измените маппинги на ваши:

```bash
declare -A replacements=(
    ["DataFlow Platform"]="YourCompany Data Platform"
    ["DataFlow"]="YourBrand"
    ["dataflow"]="yourbrand"
    ["github.com/dataflow-platform"]="github.com/yourcompany"
)
```

### 2. Обновите Docker registry

В `Makefile` и `docker-compose.yml`:

```bash
# Замените
DOCKER_REGISTRY ?= dataflow-platform

# На ваш registry
DOCKER_REGISTRY ?= your-company
```

### 3. Настройте домены и URL

В конфигурационных файлах замените:
- `dataflow-platform.com` → `your-domain.com`
- `api.dataflow-platform.com` → `api.your-domain.com`

### 4. Обновите логотипы и ассеты

```bash
# Создайте папку для ассетов
mkdir -p assets/logos
mkdir -p assets/images

# Добавьте ваши логотипы
cp your-logo.png assets/logos/
cp your-favicon.ico assets/images/
```

## 🔐 Настройка безопасности

### 1. Генерация API токенов

```bash
# Генерация безопасных токенов
openssl rand -hex 32  # Для production
```

### 2. Настройка TLS сертификатов

```bash
# Для development
make generate-certs

# Для production используйте Let's Encrypt или корпоративные сертификаты
```

### 3. Настройка секретов

Создайте файл `.env.production`:

```bash
# Production Configuration
DATAFLOW_AUTH_TOKENS=your-secure-token-1,your-secure-token-2
DATAFLOW_DATABASE_URL=postgresql://user:password@prod-db:5432/dataflow
DATAFLOW_KAFKA_BOOTSTRAP_SERVERS=prod-kafka-1:9092,prod-kafka-2:9092
DATAFLOW_REDIS_URL=redis://prod-redis:6379
```

## 🚀 Развертывание

### Локальная разработка

```bash
# Запуск всех сервисов
make run-local

# Проверка статуса
make status

# Просмотр логов
make logs
```

### Production развертывание

```bash
# Сборка production образов
VERSION=v1.0.0 make build

# Развертывание в Kubernetes
make deploy-k8s

# Или с Docker Compose
docker-compose -f docker-compose.prod.yml up -d
```

## 📊 Мониторинг

### Доступ к сервисам мониторинга

После запуска `make run-local`:

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (admin/admin123)
- **DataFlow API**: http://localhost:8080
- **Admin Panel**: http://localhost:3046

### Импорт дашбордов

В Grafana импортируйте дашборды из папки `monitoring/grafana/dashboards/`.

## 🔧 Кастомные функции

### Добавление новых адаптеров баз данных

1. Создайте новый файл в `dataflow-core/implementations/sql/`:
```go
// your_database.go
package sql

func init() {
    RegisterAdapter("yourdatabase", NewYourDatabaseAdapter)
}
```

2. Реализуйте интерфейс `DatabaseAdapter`

3. Добавьте тесты в `dataflow-core/implementations/sql/`

### Добавление новых API endpoints

1. В `gateway/router.go` добавьте новые маршруты:
```go
func (r *Router) setupCustomRoutes() {
    r.engine.POST("/api/v1/custom", r.handleCustomEndpoint)
}
```

2. Реализуйте обработчики в отдельных файлах

### Добавление новых метрик

1. В соответствующем сервисе добавьте метрики:
```go
var customMetric = prometheus.NewCounterVec(
    prometheus.CounterOpts{
        Name: "dataflow_custom_operations_total",
        Help: "Total number of custom operations",
    },
    []string{"operation", "status"},
)
```

## 🐛 Устранение неполадок

### Проблемы с импортами

Если после ребрендинга есть ошибки импортов:

```bash
# Очистка модулей
go clean -modcache

# Повторная синхронизация
go work sync

# Обновление зависимостей
find . -name "go.mod" -execdir go mod tidy \;
```

### Проблемы с Docker

```bash
# Очистка Docker кэша
make clean-all

# Пересборка без кэша
docker-compose build --no-cache
```

### Проблемы с базой данных

```bash
# Сброс базы данных
make db-reset

# Проверка подключения
make db-test
```

## 📝 Чек-лист завершения

- [ ] Запущен скрипт `rebrand.sh`
- [ ] Обновлены все `go.mod` файлы
- [ ] Исправлены ошибки компиляции
- [ ] Пройдены все тесты (`make test`)
- [ ] Успешный запуск локально (`make run-local`)
- [ ] Работают API endpoints (`make test-api`)
- [ ] Настроен мониторинг
- [ ] Обновлена документация
- [ ] Настроены production конфигурации
- [ ] Проведено тестирование безопасности

## 🎯 Следующие шаги

1. **Тестирование**: Проведите полное тестирование всех функций
2. **Производительность**: Настройте оптимизации для вашей нагрузки
3. **Безопасность**: Проведите аудит безопасности
4. **Документация**: Создайте пользовательскую документацию
5. **CI/CD**: Настройте автоматическое развертывание
6. **Мониторинг**: Настройте алерты и дашборды

## 📞 Поддержка

Если у вас возникли вопросы или проблемы:

1. Проверьте логи: `make logs`
2. Изучите документацию: `DEPLOYMENT.md`
3. Создайте issue в репозитории
4. Обратитесь к сообществу

---

🌊 **Добро пожаловать в DataFlow Platform!**

Теперь у вас есть полнофункциональная white label версия системы обработки данных, готовая для кастомизации под ваши потребности.