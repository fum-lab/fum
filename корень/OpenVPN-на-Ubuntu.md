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

## Если YouTube зависает после соединения TCP

Сначала проверьте в графическом сеансе Ubuntu, что профиль активен и сайт маршрутизируется через туннель. Пример для IPv4 выводит только имя интерфейса.

```sh
id='Red Shield VPN'
nmcli -g GENERAL.STATE connection show "$id"
addr=$(getent ahostsv4 www.youtube.com | awk 'NR==1{print $1}')
ip -4 route get "$addr" | awk '{for (i=1;i<=NF;i++) if ($i=="dev") print $(i+1)}'
wget -4 --timeout=15 --tries=1 -O /dev/null https://www.youtube.com/
```

Если TCP установлен, а TLS зависает, сравните обычное соединение с ограничением размера сегмента для одного сокета. Этот диагностический вызов не меняет сетевые настройки.

```sh
env -i PATH=/usr/bin:/bin python3 -I -S -B - <<'PY'
import socket, ssl, time, concurrent.futures
host="www.youtube.com"
addr=socket.getaddrinfo(host,443,socket.AF_INET,socket.SOCK_STREAM)[0][4]
def probe(m):
    step="TCP"
    try:
        with socket.socket() as s:
            s.settimeout(9)
            if m: s.setsockopt(socket.IPPROTO_TCP,socket.TCP_MAXSEG,m)
            s.connect(addr)
            step="TLS"
            with ssl.create_default_context().wrap_socket(s,server_hostname=host) as t:
                step="HTTP"
                t.sendall(b"GET /generate_204 HTTP/1.1\r\nHost: www.youtube.com\r\nConnection: close\r\n\r\n")
                print(m,t.recv(1024).split(b"\r")[0][:24],flush=True)
    except Exception as err: print(m,step,type(err).__name__,flush=True)
with concurrent.futures.ThreadPoolExecutor(4) as pool: list(pool.map(probe,[0,1360,1200,1000]))
PY
```

На проверенном соединении меньшие сегменты позволили завершить TLS и получить страницу. [Плагин NetworkManager 1.12.5](https://gitlab.gnome.org/GNOME/NetworkManager-openvpn/-/blob/1.12.5/src/nm-openvpn-service.c) принимает числовой [параметр OpenVPN mssfix](https://openvpn.net/community-docs/community-articles/openvpn-2-6-manual.html). Это ограничение пакета туннеля, которое OpenVPN учитывает при расчёте MSS. Значение подбирается для конкретного пути.

В примере исходное значение отсутствовало. При переподключении возможен прямой выход других приложений в сеть. До отключения получите согласие владельца.

```sh
nmcli connection modify "$id" +vpn.data 'mssfix=1140,ping=10' connection.permissions "user:$(id -un)" connection.autoconnect no
nmcli connection down "$id"
nmcli connection up "$id"
```

Повторите проверку маршрута и загрузки. В данном случае дополнительно потребовался ping=10. До его установки OpenVPN перезапустился после 89 секунд, а интерфейс остался выключенным при активном статусе в NetworkManager. Проверьте состояние интерфейса и загрузку через несколько минут.

Сверьте разрешения после настройки и подключения. В ходе диагностики одна из проверок обнаружила пустой список разрешений. Режимы файлов сохранялись. Причина изменения неизвестна. Для восстановления ограничения без разрыва связи подходят команды ниже.

```sh
nmcli connection modify "$id" connection.permissions "user:$(id -un)" connection.autoconnect no
nmcli -g connection.permissions,connection.autoconnect,GENERAL.STATE connection show "$id"
```

Для возврата к исходным отсутствующим значениям выполните `nmcli connection modify "$id" -vpn.data mssfix -vpn.data ping connection.permissions "user:$(id -un)"` и переподключитесь. Если ранее были свои значения, восстановите их.

## Проверить видео в открытом окне

В Ubuntu через SSH можно запустить отдельное видимое окно Firefox в графическом сеансе пользователя. Проверка ниже использует установленный geckodriver только на петлевом адресе, открывает [фильм Blender](https://www.youtube.com/watch?v=aqz-KE-bpKQ) без звука, печатает число кадров и закрывает собственное окно. Основной профиль пользователя не используется. При ручной проверке убедитесь, что виден фильм и время растёт. В автоматической проверке признак успеха — рост счётчика и времени при ненулевом размере, правильном заголовке и отсутствии рекламы.

```sh
set -eu
test "$(( $(cat /sys/class/net/tun0/flags) & 1 ))" = 1
systemd-run --user --collect --wait --pipe --quiet -p RuntimeMaxSec=150 bash -s <<'FF'
set -eu
coproc DRIVER { exec /snap/bin/geckodriver --host 127.0.0.1 --port 0 2>&1; }
pid=$DRIVER_PID
trap 'kill "$pid" 2>/dev/null || :' EXIT
while IFS= read -r line <&"${DRIVER[0]}";do
  if [[ $line =~ Listening\ on\ 127.0.0.1:([0-9]+) ]];then port=${BASH_REMATCH[1]};break;fi
done
echo ready
gjs -c 'imports.gi.versions.Soup="3.0";
const {Soup,GLib,GdkPixbuf}=imports.gi;
const http=new Soup.Session({timeout:40});
let endpoint="http://127.0.0.1:"+ARGV[0];
function request(method,path,data) {
  const msg=Soup.Message.new(method,endpoint+path);
  if(data)msg.set_request_body_from_bytes("application/json",new GLib.Bytes(new TextEncoder().encode(JSON.stringify(data))));
  const res=JSON.parse(new TextDecoder().decode(http.send_and_read(msg,null).get_data())).value;
  if(msg.status_code>=400)throw Error(res.error);
  return res;
}
const s=request("POST","/session",{capabilities:{alwaysMatch:{browserName:"firefox",pageLoadStrategy:"eager","moz:firefoxOptions":{prefs:{"media.volume_scale":"0.0"}}}}});
endpoint+="/session/"+s.sessionId;
try {
 request("POST","/timeouts",{pageLoad:22000});
 try{request("POST","/url",{url:"https://www.youtube.com/watch?v=aqz-KE-bpKQ&mute=1"})}catch(e){print(e.message)}
 let passes=0,last=-1;
 for(let i=0;i<12;i++){
   GLib.usleep(3000000);
   const x=request("POST","/execute/sync",{args:[],script:`
     const reject=[...document.querySelectorAll("button")].find(b=>/^(Reject all|Отклонить все|Отклонить всё|Atmesti viską)$/i.test(b.innerText.trim()));
     if(reject){reject.click();return {consent:"reject"}}
     const v=document.querySelector("video"), title=/Big Buck Bunny/i.test(document.title);
     if(!v)return {title,site:location.hostname};
     v.muted=true;if(v.paused)v.play().catch(()=>{});
     return {title,ad:!!document.querySelector(".ad-showing"),time:v.currentTime,frames:v.getVideoPlaybackQuality().totalVideoFrames,height:v.videoHeight,width:v.videoWidth,ready:v.readyState};
   `});
   print(JSON.stringify(x));
   if(x.title&&!x.ad&&x.frames>0&&x.time>last) {passes++;last=x.time}
   if(passes>=7 || i===11) {
     if(passes<7) throw Error("Воспроизведение не подтверждено");
     break;
   }
 }
}finally{request("DELETE","")}' "$port"
FF
```

Для визуальной проверки в том же сеансе доступен запрос WebDriver GET /screenshot. Обрабатывайте результат в оперативной памяти без записи изображения в Git.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 21:15:41 MSK -->
<!-- content-sha256: sha256:4bbf5cfa9999c8c6e26693d03df04d72a3141a6738996eed18947b36a070fb3d -->
<!-- FUM-MD-RECENCY:END -->
