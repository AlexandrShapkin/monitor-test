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

После выполнения команды будет создан процесс [test](scripts/test.sh), который демонизируется через [systemd сервис](systemd/test.service)

> Обратите внимание, что для выполнения make требуются права суперпользователя!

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