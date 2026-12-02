# Отправить большие файлы с Mac на Ubuntu

На рабочем столе откройте «Отправить на MacBook.command». Выберите один или несколько обычных файлов. При запросе пароля Ubuntu введите его в Terminal. На ноутбуке откройте `~/From-Mac`. После обрыва выберите исходные файлы повторно. Пока передача и сверка не закончились, не редактируйте их и не закрывайте крышку ноутбука.

SSH проверяет заранее сохранённый ключ сервера. При смене адреса исправьте только HostName в личном конфигурационном файле. Не отключайте проверку ключа. При смене ключа отдельно проверьте его отпечаток на самом ноутбуке.

rsync использует частичные копии в скрытом подкаталоге `.partial` и пропускает существующие файлы. После передачи программа сравнивает SHA-256 каждой пары. При конфликте содержимого дайте новой версии другое имя. Для возобновления может потребоваться место под неполную и полную копии одновременно. Отчёт о сверке появляется после чтения всего файла на обеих машинах.

## Подготовка

Нужны встроенные SSH и rsync macOS, на Ubuntu — SSH-сервер, rsync, flock и sha256sum. Создайте в домашнем каталоге пользователя Ubuntu папку `From-Mac` с режимом 0700. На Mac в личной папке `~/.ssh/fum-transfer` с режимом 0700 сохраните `known_hosts` с проверенным ключом и `config` с режимом 0600. В шаблоне подставьте адрес, имя пользователя и соответствующий псевдоним из known_hosts.

```sshconfig
Host receiver
    HostName ADDRESS
    HostKeyAlias ALIAS
    User LOGIN
    UserKnownHostsFile ~/.ssh/fum-transfer/known_hosts
    GlobalKnownHostsFile /dev/null
    HostKeyAlgorithms ssh-ed25519
    StrictHostKeyChecking yes
    UpdateHostKeys no
    ForwardAgent no
    ClearAllForwardings yes
    ConnectTimeout 12
    ServerAliveInterval 15
    ServerAliveCountMax 3
    ControlMaster auto
    ControlPersist 120
    ControlPath ~/.ssh/fum-transfer/session-%C
```

Из корня FUM выполните команды для первой установки.

```sh
set -eu
swift test --filter ПроверкиПередачи
swift build -c release --product fum-send
dir="$HOME/.ssh/fum-transfer"
name="Отправить на MacBook.command"
test ! -e "$dir/fum-send"
test ! -e "$HOME/Desktop/$name"
cp -n "$(swift build -c release --show-bin-path)/fum-send" "$dir/fum-send"
cp -n "Инструменты/передача-файлов/$name" "$HOME/Desktop/$name"
chmod 700 "$dir/fum-send" "$HOME/Desktop/$name"
```

В терминале можно передать пути аргументами ярлыка. Режим без аргументов открывает диалог выбора. Соединение SSH может использоваться повторно в течение двух минут. Пароль на диск не записывается.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 20:46:40 MSK -->
<!-- content-sha256: sha256:e118af2c536504af33a63e7dc0c39532046559d2104cd9f61ac85e1d3758d8b1 -->
<!-- FUM-MD-RECENCY:END -->
