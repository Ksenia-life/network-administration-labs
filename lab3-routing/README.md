# B3. IP-адресация и маршрутизация

В Ubuntu я создала три сетевых пространства: `lab1`, `router` и `db`. Настроила две подсети и связь между ними через `router` по IPv4 и IPv6. Потом удалила маршрут у `db`, проверила, что связь пропала, и восстановила её.

## Схема сети

```text
lab1 ── br-mgmt ── router ── br-svc ── db
```

| Узел | Интерфейс | IPv4 | IPv6 |
|---|---|---|---|
| lab1 | eth1 | 10.10.1.10/24 | fd00:10:1::10/64 |
| router | eth1 | 10.10.1.1/24 | fd00:10:1::1/64 |
| router | eth2 | 10.10.2.1/24 | fd00:10:2::1/64 |
| db | eth1 | 10.10.2.11/24 | fd00:10:2::11/64 |

## Запуск

Для работы в Ubuntu нужны следующие инструменты:

```bash
sudo apt update
sudo apt install -y iproute2 iputils-ping traceroute tcpdump
```

Настройка сети из папки `lab3-routing`:

```bash
bash setup.sh
```

В `setup.sh` собрала команды с вебинара. Скрипт рассчитан на чистое окружение, без одноимённых сетевых пространств и мостов. Проверила синтаксис через `bash -n`, сам скрипт повторно не запускала.

## Проверка связи

```bash
sudo ip netns list
sudo ip -n router -br addr
sudo ip netns exec lab1 ping -c 2 10.10.2.11
sudo ip netns exec lab1 ping -6 -c 2 fd00:10:2::11
sudo ip netns exec lab1 traceroute -n 10.10.2.11
```

[Результаты проверок](results.md)
