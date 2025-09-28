PREFIX=/usr/local
SYSTEMD_DIR=/etc/systemd/system

install:
	mkdir -p $(PREFIX)/bin
	cp scripts/test.sh $(PREFIX)/bin/test
	chmod +x $(PREFIX)/bin/test
	cp scripts/monitor_test.sh $(PREFIX)/bin/monitor_test.sh
	chmod +x $(PREFIX)/bin/monitor_test.sh
	cp systemd/test.service $(SYSTEMD_DIR)/
	cp systemd/monitor-test.service $(SYSTEMD_DIR)/
	cp systemd/monitor-test.timer $(SYSTEMD_DIR)/
	systemctl daemon-reload
	systemctl enable --now test.service
	systemctl enable --now monitor-test.timer
	systemctl start monitor-test.service
	touch /var/log/monitoring.log
	chmod 644 /var/log/monitoring.log

uninstall:
	systemctl disable --now monitor-test.timer || true
	systemctl disable --now test.service || true
	rm -f $(SYSTEMD_DIR)/monitor-test.timer
	rm -f $(SYSTEMD_DIR)/monitor-test.service
	rm -f $(SYSTEMD_DIR)/test.service
	systemctl daemon-reload
	rm -f $(PREFIX)/bin/test
	rm -f $(PREFIX)/bin/monitor_test.sh
	rm -rf /run/monitor-test