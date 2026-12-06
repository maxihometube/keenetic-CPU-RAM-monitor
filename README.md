# Keenetic Entware Monitor

![Version](https://img.shields.io/badge/version-0.0.2-blue)
![Platform](https://img.shields.io/badge/platform-Keenetic%20%2B%20Entware-informational)
![License](https://img.shields.io/badge/license-MIT-green)

Лёгкий веб-монитор CPU, ОЗУ и процессов для роутеров **Keenetic** с **Entware**. Работает на чистом `sh` + `awk` + `lighttpd` без Python и сторонних зависимостей.

## Возможности

- **Все процессы роутера** с разделением на **Entware** и **KeeneticOS**.
- **Привязка к пакетам `opkg`** для каждого процесса Entware.
- **Разделение Python-скриптов:** процессы `python3` отображаются раздельно с именем скрипта (например, `python3 (app/main.py)`).
- **Сводка по системе:** загрузка CPU, доступная ОЗУ (`MemAvailable`), `Swap`, количество процессов и аптайм.
- **Удобный веб-интерфейс:** фильтры, живой поиск, сохранение сортировки в браузере, встроенный фавикон.
- **Минимальная нагрузка:** ~1.8 МБ ОЗУ, 0% CPU при свёрнутой или закрытой вкладке.

## Быстрая установка и обновление

Подключитесь к роутеру по SSH (Entware) и выполните одну команду:

```sh
curl -fsSL [https://raw.githubusercontent.com/maxihometube/keenetic-CPU-RAM-monitor/main/install.sh](https://raw.githubusercontent.com/maxihometube/keenetic-CPU-RAM-monitor/main/install.sh) | sh

- После установки откройте в браузере:

- http://192.168.1.1:18474
- (или <ip вашего роутера>:18474)

- Управление сервисом:
- Bash
- /opt/etc/init.d/S99entware-top-web start # Запуск
- /opt/etc/init.d/S99entware-top-web stop # Остановка
- /opt/etc/init.d/S99entware-top-web restart # Перезапуск

- Смена порта:
- По умолчанию используется порт 18474. Чтобы изменить его, отредактируйте server.port в файле /opt/etc/lighttpd/entware-top.conf и перезапустите сервис.
