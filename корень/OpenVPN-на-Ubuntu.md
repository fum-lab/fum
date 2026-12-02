# Подключить Red Shield через OpenVPN на Ubuntu

[Red Shield](https://redshieldvpn.net/ru/help/faq/service) допускает ручную настройку OpenVPN. Профиль, ключи и пароли храните вне Git. Передавайте профиль только по SSH с проверенным ключом сервера. Создайте личный каталог с правами 0700 и задайте файлам режим 0600. Сравните SHA-256 исходной и переданной копий без публикации значений.

В Ubuntu проверьте установленные пакеты.

```sh
dpkg-query -W openvpn network-manager-openvpn network-manager-openvpn-gnome
```

Для автоматического импорта через [libnm](https://networkmanager.dev/docs/libnm/latest/NMVpnPluginInfo.html) загрузите редактор из описания службы OpenVPN. Вызовите import для личной копии. До сохранения задайте имя Red Shield VPN, новый UUID, autoconnect=false и единственное разрешение user для текущего пользователя. Защитите извлечённые ключи и сертификаты. Проверьте подключение через normalize и verify. Если локальный графический сеанс разрешает изменение своих профилей, сохраните через NM.Client.add_connection_async в этом сеансе. При отказе проверьте наличие профиля до новой попытки.

```sh
nmcli -g connection.id,connection.permissions,connection.autoconnect,vpn.service-type connection show 'Red Shield VPN'
```

Включите профиль через меню VPN на ноутбуке. Если система запросит учётные данные OpenVPN, введите их локально. Проверяйте подключение отдельно от импорта. Не публикуйте полный вывод настроек.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 20:41:40 MSK -->
<!-- content-sha256: sha256:d9ec3310e6c963e704582ab147b0d1b6c91dc03fe1f900980ae4786a307e5782 -->
<!-- FUM-MD-RECENCY:END -->
