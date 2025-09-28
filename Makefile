PREFIX=/usr/local
SYSTEMD_DIR=/etc/systemd/system

install:
	mkdir -p $(PREFIX)/bin
	cp scripts/test.sh $(PREFIX)/bin/test
	chmod +x $(PREFIX)/bin/test
	cp systemd/test.service $(SYSTEMD_DIR)/
	systemctl daemon-reload
	systemctl enable --now test.service

uninstall:
	systemctl disable --now test.service || true
	rm -f $(SYSTEMD_DIR)/test.service
	systemctl daemon-reload
	rm -f $(PREFIX)/bin/test