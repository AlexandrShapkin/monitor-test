# Monitor Test Process

Решение тестового задания по мониторингу процесса `test` в Linux с использованием Bash и systemd.

## Поведение

- тестовый процесс работает как systemd service;
- проверка выполняется отдельным oneshot service по systemd timer;
- если процесс запущен, скрипт отправляет запрос на мониторинговый endpoint;
- перезапуск процесса фиксируется в `/var/log/monitoring.log`;
- недоступность мониторингового сервера также записывается в лог;
- установка и удаление выполняются через Makefile.

## Структура

```text
monitor-test-task/
├── scripts/
│   ├── test.sh
│   └── monitor_test.sh
├── systemd/
│   ├── test.service
│   ├── monitor-test.service
│   └── monitor-test.timer
├── Makefile
└── README.md
```

## Установка

Для установки требуются Linux с systemd, Bash, `curl`, `make` и права суперпользователя.

```bash
git clone https://github.com/AlexandrShapkin/monitor-test-task.git
cd monitor-test-task
sudo make install
```

После установки:

- скрипты размещаются в `/usr/local/bin`;
- unit-файлы копируются в `/etc/systemd/system`;
- `test.service` и `monitor-test.timer` включаются и запускаются;
- журнал создаётся в `/var/log/monitoring.log`.

## Проверка

Состояние тестового процесса:

```bash
systemctl status test.service
```

Состояние таймера:

```bash
systemctl list-timers --all | grep monitor-test
```

Журнал мониторинга:

```bash
tail -f /var/log/monitoring.log
```

Ручной запуск проверки:

```bash
systemctl start monitor-test.service
```

## Удаление

```bash
sudo make uninstall
```

Команда останавливает и отключает созданные units, удаляет установленные скрипты и обновляет конфигурацию systemd.

## Что демонстрирует проект

- написание Bash-скриптов для Linux;
- работу с systemd service и timer;
- хранение состояния между запусками проверки;
- журналирование событий и обработку ошибок внешнего endpoint;
- упаковку установки и удаления в Makefile.
