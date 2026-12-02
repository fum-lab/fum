# Установить настольное приложение с Codex на Ubuntu

Для Ubuntu 26.04 LTS на Intel x64 OpenAI выпускает предварительную версию приложения ChatGPT с Codex. [Официальная инструкция](https://learn.chatgpt.com/docs/linux/linux-app)

На целевом компьютере проверьте `uname -m` и `dpkg --print-architecture`. Для x86_64 и amd64 выполните в Bash. При подключении по SSH используйте проверенный ключ сервера и терминал с вводом пароля.

```sh
set -eu
cd "$(xdg-user-dir DOWNLOAD)"
pkg=chatgpt_amd64.deb
test ! -e "$pkg"
test ! -e "$pkg.part"
wget --https-only -O "$pkg.part" 'https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb'
test "$(dpkg-deb -f "$pkg.part" Architecture)" = amd64
test "$(dpkg-deb -f "$pkg.part" Package)" = chatgpt
dpkg-deb -f "$pkg.part" Version
sha256sum "$pkg.part"
mv -n "$pkg.part" "$pkg"
sudo apt-get --no-remove install "./$pkg"
dpkg-query -W -f='${Package} ${Version} ${Architecture} ${Status}\n' chatgpt
command -v chatgpt
```

Адрес latest меняется с выпуском версии. При проверке 2 декабря 2026 года пакет 26.1123.92249 имел SHA-256 `9fed7f04ee06c1bb96497a2d4fb737b1ec9c117b155e6e7c8365d21396b46711`. При уже установленном пакете начните с проверки версии и состояния через dpkg-query.

В меню приложений Ubuntu откройте ChatGPT, войдите в свою учётную запись и выберите Codex. Для запуска по SSH в активном графическом сеансе этого же пользователя можно вызвать `systemd-run --user --collect --unit=fum-chatgpt-desktop "$(command -v chatgpt)"`. Состояние процесса проверяется через `systemctl --user is-active fum-chatgpt-desktop.service`. Появление окна и вход проверяются на экране ноутбука.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 19:30:26 MSK -->
<!-- content-sha256: sha256:605a60d8c5d02924550245672a40f9952b676cfc2f819e68282db2c32507acbf -->
<!-- FUM-MD-RECENCY:END -->
