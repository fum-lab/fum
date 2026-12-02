# Проверить нулевое показание заряда в Ubuntu на MacBook

Сохраните работу и оставьте MagSafe подключённым. На ноутбуке проверьте имя пользователя, локальный адрес, состояние службы и отпечаток публичного ключа SSH.

```sh
whoami
hostname -I
systemctl is-active ssh.service ssh.socket
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

На клиенте задайте `login` и `address` по данным ноутбука. При первом подключении сравните отпечаток с показанным на ноутбуке. Вводите пароль локально в терминале. Для диагностики достаточно обычных прав. Состояние зарядки снимается дважды с интервалом в минуту.

```sh
ssh -o HostKeyAlgorithms=ssh-ed25519 -o ForwardAgent=no -o ClearAllForwardings=yes -l "$login" "$address" 'sh -s' <<'DIAG'
export LC_ALL=C
cat /sys/class/dmi/id/product_name
uname -r
grep '^PRETTY_NAME=' /etc/os-release
for sample in 1 2; do
    date -u
    for f in /sys/class/power_supply/*/uevent; do
        if [ ! -r "$f" ]; then
            printf 'Нет данных питания в sysfs\n'
            continue
        fi
        printf '%s\n' "$f"
        grep -E '^POWER_SUPPLY_(TYPE|ONLINE|PRESENT|STATUS|CAPACITY|HEALTH|CYCLE_COUNT|ENERGY_(NOW|FULL|FULL_DESIGN)|CHARGE_(NOW|FULL|FULL_DESIGN)|CURRENT_NOW|POWER_NOW|VOLTAGE_NOW)=' "$f"
    done
    if command -v upower >/dev/null 2>&1; then
        upower -e | grep -E '/(battery_[^/]+|DisplayDevice)$' |
        while read -r dev; do
            printf '%s\n' "$dev"
            upower -i "$dev" | grep -E '^[[:space:]]*(state|percentage|energy|energy-full|energy-full-design|energy-rate|capacity|present|warning-level):'
        done
    fi
    if [ "$sample" = 1 ]; then sleep 60; fi
done
DIAG
```

Сравните ONLINE адаптера, PRESENT батареи, STATUS и изменение ENERGY_NOW или CHARGE_NOW. Процент заряда батареи в sysfs — CAPACITY, в UPower — percentage. В UPower поле capacity оценивает сохранившуюся полную ёмкость относительно проектной.

Рост запаса энергии подтверждает зарядку. При расхождении между ядром, UPower и индикатором рабочего стола определите, на каком уровне оно появилось. Если показания стоят на месте, снимите их через 10–15 минут. Одной минуты может оказаться мало из-за периодичности обновления и округления.

[Показания Linux](https://docs.kernel.org/power/power_supply_class.html) · [Свойства UPower](https://upower.freedesktop.org/docs/Device.html) · [SSH в Ubuntu](https://ubuntu.com/server/docs/service-openssh/)

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 19:14:03 MSK -->
<!-- content-sha256: sha256:b6733448ea651e9046e8a5c589d056368f9792e14121331caf119b013d783a5c -->
<!-- FUM-MD-RECENCY:END -->
