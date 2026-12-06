# B5. Канареечное развёртывание и ограничение запросов

Запустила две версии сервиса в Docker и настроила Nginx для распределения запросов. Сначала на новую версию уходило около 10% трафика, а с заголовком `X-Canary: 1` можно было сразу попасть на v2. Затем постепенно перевела все запросы на v2 и добавила ограничение их частоты.

## Схема

```text
       Клиент
          |
        Nginx
       /     \
     v1       v2
```

## Запуск

Нужны Docker, Docker Compose и свободный порт 8080. Команды из папки `lab5-nginx`:

```bash
docker compose up -d
docker compose ps
curl -s localhost:8080
```

В `nginx.conf` оставила настройки, которые были в конце работы: отвечает только v2, ограничение запросов включено.

## Этапы работы

### 1. Распределение трафика 90/10

В `nginx.conf` нужно закомментировать строки с `limit_req_zone`, `limit_req` и `limit_req_status`, а в блоке `upstream main` поставить такие веса:

```nginx
server v1:5678 weight=9;
server v2:5678 weight=1;
```

После каждого изменения конфига:

```bash
docker compose exec nginx nginx -t && docker compose exec nginx nginx -s reload
```

Проверка обычных запросов и запросов с заголовком для тестировщиков:

```bash
for i in $(seq 100); do curl -s localhost:8080; done | sort | uniq -c
for i in 1 2 3 4 5; do curl -s -H 'X-Canary: 1' localhost:8080; done
```

### 2. Переход на v2

В первом терминале запускаем 300 запросов и смотрим HTTP-коды:

```bash
for i in $(seq 300); do curl -s -o /dev/null -w '%{http_code}\n' localhost:8080; sleep 0.05; done | sort | uniq -c
```

Во втором терминале меняем веса на 5 и 5, делаем reload, затем заменяем строку с v1 на `server v1:5678 down;` и ещё раз делаем reload. Для проверки под нагрузкой оба изменения нужно применить, пока идут запросы.

Проверка, что осталась только v2:

```bash
for i in $(seq 10); do curl -s localhost:8080; done | sort | uniq -c
```

### 3. Ограничение запросов

Возвращаем три закомментированные строки, делаем reload и отправляем 50 запросов на свой стенд:

```bash
seq 50 | xargs -P 25 -I{} curl -s -o /dev/null -w '%{http_code}\n' localhost:8080 | sort | uniq -c
```

## Остановка

```bash
docker compose down
```

[Результаты проверок и ответы на вопросы](results.md)
