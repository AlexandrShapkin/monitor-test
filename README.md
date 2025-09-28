# Monitor Test Process

## 📌 Описание работы
Цель работы - написать решение для мониторинга процесса `test` в Linux.
Функции:

* Запускается при старте системы и затем каждую минуту.
* Если процесс запущен — отправляет ping на `https://test.com/monitoring/test/api`.
* Если процесс был перезапущен — пишет запись в `/var/log/monitoring.log`.
* Если мониторинговый сервер недоступен — пишет запись в лог.

---

## 🗂️ Структура репозитория
```
monitor-test/
├── scripts/
│   ├── test.sh                 # Скрипт процесса test
│   └── monitor_test.sh         # Скрипт мониторинга
├── systemd/
│   ├── test.service            # Юнит процесса test
│   ├── monitor-test.service    # Юнит мониторинга
│   └── monitor-test.timer      # Юнит таймера мониторинга
├── Makefile                    # Развертывание и удаленеие
└── README.md
```

---

## 🚀 Установка и запуск

```bash
git clone https://github.com/AlexandrShapkin/monitor-test.git
cd monitor-test
make install
```

После выполнения команды будет создан процесс [test](scripts/test.sh), который демонизируется через [systemd сервис](systemd/test.service). Так же первоначально запускается oneshot [демон мониторинга процесса](/systemd/monitor-test.service), а затем его запуск выполняется по [таймеру](systemd/monitor-test.timer).

> Обратите внимание, что для выполнения make требуются права суперпользователя!

### Вариант ручной установки

```bash
# Для выполнения требуются права суперпользователя

# Убедиться что директория для размещения скриптов существует
mkdir -p /usr/local/bin

# Скопировать скрипт и добавить право на выполнение (разрешение файла опускается при копировании для корректной работы pgrep -x test)
cp scripts/test.sh /usr/local/bin/test
chmod +x /usr/local/bin/test

# Скопировать скрипт мониторинга и добавить право на выполнение
cp scripts/monitor_test.sh /usr/local/bin/monitor_test.sh
chmod +x /usr/local/bin/monitor_test.sh

# Скопировать юниты для systemd
cp systemd/test.service /etc/systemd/system/
cp systemd/monitor-test.service /etc/systemd/system/
cp systemd/monitor-test.timer /etc/systemd/system/

# Обновить конфигурацию systemd, затем включить сервис процесса и мониторинга
systemctl daemon-reload
systemctl enable --now test.service
systemctl enable --now monitor-test.timer

# Первичный запуск скрипта мониторинга для того, чтобы таймер корректно задал свое расписание выполнения (шаг не обязателен, требуется в случае, если была произведена переустановка)
systemctl start monitor-test.service

# Убедиться в том, что файл лога существует и установить права на него
touch /var/log/monitoring.log
chmod 644 /var/log/monitoring.log
```

---

## 🧪 Проверка

* Проверить таймер:

  ```bash
  systemctl list-timers --all | grep monitor-test
  ```
* Проверить логи:

  ```bash
  tail -f /var/log/monitoring.log
  ```

---

## 🗑️ Удаление

```bash
make uninstall
```
> Обратите внимание, что для выполнения make требуются права суперпользователя!

### Вариант ручного удаления

```bash
# Для выполнения требуются права суперпользователя

# Остановить и отключить юниты для мониторинга и процесса
systemctl disable --now monitor-test.timer || true
systemctl disable --now test.service || true

# Удалить файлы юнитов
rm -f /etc/systemd/system/monitor-test.timer
rm -f /etc/systemd/system/monitor-test.service
rm -f /etc/systemd/system/test.service

# Обновить конфигурацию systemd
systemctl daemon-reload

# Удалить скрипты и удалить директорию для хранения pid процесса
rm -f /usr/local/bin/test
rm -f /usr/local/bin/monitor_test.sh
rm -rf /run/monitor-test
```