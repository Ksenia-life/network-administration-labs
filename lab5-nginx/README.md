# Лабораторная B5. Канареечное развёртывание и ограничение запросов

Я запустила две версии сервиса в Docker и поставила перед ними Nginx. Сначала новая версия получала только 10% трафика, а тестировщики могли обращаться к ней напрямую через заголовок `X-Canary: 1`. Затем я перевела весь трафик на v2 и добавила ограничение запросов.

## Схема

```text
       Клиент
          |
        Nginx
       /     \
     v1       v2
```

## Запуск

Нужны Docker и Docker Compose. Из папки `lab5-nginx` выполните:

```bash
docker compose up -d
docker compose ps
curl -s localhost:8080
```

В `nginx.conf` сохранены итоговые настройки: весь трафик идёт на v2, ограничение запросов включено. Для запуска порт 8080 должен быть свободен.

## Как повторить лабораторную

**1. Распределение трафика 90/10.** В `nginx.conf` закомментируйте строки с `limit_req_zone`, `limit_req` и `limit_req_status`. В блоке `upstream main` замените строки с серверами на:

```nginx
server v1:5678 weight=9;
server v2:5678 weight=1;
```

После каждого изменения конфига проверяйте его и выполняйте reload:

```bash
docker compose exec nginx nginx -t && docker compose exec nginx nginx -s reload
```

Проверьте обычные запросы и запросы с заголовком `X-Canary`:

```bash
for i in $(seq 100); do curl -s localhost:8080; done | sort | uniq -c
for i in 1 2 3 4 5; do curl -s -H 'X-Canary: 1' localhost:8080; done
```

**2. Переход на v2.** В первом терминале запустите поток запросов:

```bash
for i in $(seq 300); do curl -s -o /dev/null -w '%{http_code}\n' localhost:8080; sleep 0.05; done | sort | uniq -c
```

Во втором терминале сначала установите веса 5 и 5 и выполните reload. Затем замените строку с v1 на `server v1:5678 down;` и снова выполните reload. Чтобы проверить обновление под нагрузкой, обе перезагрузки нужно успеть сделать до окончания потока запросов.

Проверьте, что отвечает только v2:

```bash
for i in $(seq 10); do curl -s localhost:8080; done | sort | uniq -c
```

**3. Ограничение запросов.** Верните три закомментированные строки, выполните reload и отправьте 50 запросов к своему стенду:

```bash
seq 50 | xargs -P 25 -I{} curl -s -o /dev/null -w '%{http_code}\n' localhost:8080 | sort | uniq -c
```

## Остановка

```bash
docker compose down
```

Результаты и ответы на вопросы преподавателя — в [results.md](results.md).
