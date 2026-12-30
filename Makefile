SHELL := /usr/bin/env bash

ARDUINO_CLI ?= arduino-cli
ESP32_FQBN ?= esp32:esp32:esp32
ESP8266_FQBN ?= esp8266:esp8266:d1_mini

ESP32_URL := https://espressif.github.io/arduino-esp32/package_esp32_index.json
ESP8266_URL := https://arduino.esp8266.com/stable/package_esp8266com_index.json

ESP32_SKETCHES := \
	esp32/Hola_mundo \
	esp32/LEDs \
	esp32/Oximetro \
	esp32/Oximetro_MQTT

ESP8266_SKETCHES := \
	esp8266/Servomotores_basico \
	esp8266/Servomotores_Moviles

.PHONY: help setup build build-esp32 build-esp8266 check

help:
	@echo "Uso: make <objetivo>"
	@echo ""
	@echo "Objetivos disponibles:"
	@echo "  setup          Configura URLs e instala cores (ESP32/ESP8266) y librerías con arduino-cli"
	@echo "  build          Compila todos los sketches (ESP32 y ESP8266)"
	@echo "  build-esp32    Compila solo los sketches de ESP32 ($(ESP32_FQBN))"
	@echo "  build-esp8266  Compila solo los sketches de ESP8266 ($(ESP8266_FQBN))"
	@echo "  check          Alias de build"

setup:
	@$(ARDUINO_CLI) config init || true
	@$(ARDUINO_CLI) config add board_manager.additional_urls "$(ESP32_URL)"
	@$(ARDUINO_CLI) config add board_manager.additional_urls "$(ESP8266_URL)"
	@$(ARDUINO_CLI) core update-index
	@$(ARDUINO_CLI) core install esp32:esp32
	@$(ARDUINO_CLI) core install esp8266:esp8266
	@$(ARDUINO_CLI) lib update-index
	@$(ARDUINO_CLI) lib install "MAX30100lib"
	@$(ARDUINO_CLI) lib install "PubSubClient"

define compile_sketches
	@set -euo pipefail; \
	fqbn="$(1)"; \
	tmp_secrets=(); \
	cleanup() { \
		if [ $${#tmp_secrets[@]} -gt 0 ]; then \
			rm -f "$${tmp_secrets[@]}"; \
		fi; \
	}; \
	trap cleanup EXIT; \
	for sketch in $(2); do \
		if [ -f "$$sketch/secrets.example.h" ] && [ ! -f "$$sketch/secrets.h" ]; then \
			cp "$$sketch/secrets.example.h" "$$sketch/secrets.h"; \
			tmp_secrets+=("$$sketch/secrets.h"); \
		fi; \
		echo "==> Compilando $$sketch ($$fqbn)"; \
		$(ARDUINO_CLI) compile --fqbn "$$fqbn" "$$sketch"; \
	done
endef

build-esp32:
	$(call compile_sketches,$(ESP32_FQBN),$(ESP32_SKETCHES))

build-esp8266:
	$(call compile_sketches,$(ESP8266_FQBN),$(ESP8266_SKETCHES))

build: build-esp32 build-esp8266

check: build
