#!/usr/bin/env bash
set -e

# Создание сетевых пространств
for ns in lab1 router db; do
    sudo ip netns add "$ns"
    sudo ip -n "$ns" link set lo up
done

# Создание сетевых мостов
sudo ip link add br-mgmt type bridge
sudo ip link set br-mgmt up

sudo ip link add br-svc type bridge
sudo ip link set br-svc up

# Подключение интерфейсов к мостам
plug() {
    sudo ip link add "$1-$2" type veth peer name "$2" netns "$1"
    sudo ip link set "$1-$2" master "$3" up
    sudo ip -n "$1" link set "$2" up
}

plug lab1 eth1 br-mgmt
plug router eth1 br-mgmt
plug router eth2 br-svc
plug db eth1 br-svc

# Настройка IPv4 и IPv6
sudo ip -n lab1 addr add 10.10.1.10/24 dev eth1
sudo ip -n lab1 addr add fd00:10:1::10/64 dev eth1

sudo ip -n router addr add 10.10.1.1/24 dev eth1
sudo ip -n router addr add fd00:10:1::1/64 dev eth1

sudo ip -n router addr add 10.10.2.1/24 dev eth2
sudo ip -n router addr add fd00:10:2::1/64 dev eth2

sudo ip -n db addr add 10.10.2.11/24 dev eth1
sudo ip -n db addr add fd00:10:2::11/64 dev eth1

# Включение маршрутизации
sudo ip netns exec router sysctl -w net.ipv4.ip_forward=1
sudo ip netns exec router sysctl -w net.ipv6.conf.all.forwarding=1

# Настройка маршрутов
sudo ip -n lab1 route add default via 10.10.1.1
sudo ip -n lab1 -6 route add default via fd00:10:1::1

sudo ip -n db route add default via 10.10.2.1
sudo ip -n db -6 route add default via fd00:10:2::1

echo "Настройка сети завершена"
