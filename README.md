# ESP32-ESP8266CODES

[![Build Arduino Sketches](https://github.com/Satoxehclim/ESP32-ESP8266CODES/actions/workflows/build.yml/badge.svg)](https://github.com/Satoxehclim/ESP32-ESP8266CODES/actions/workflows/build.yml)
![ESP32](https://img.shields.io/badge/MCU-ESP32-E7352C?logo=espressif&logoColor=white)
![ESP8266](https://img.shields.io/badge/MCU-ESP8266%20%2F%20Wemos%20D1%20Mini-00979D?logo=arduino&logoColor=white)
![Framework](https://img.shields.io/badge/Framework-Arduino-00878F?logo=arduino&logoColor=white)

Colección de proyectos de **sistemas embebidos, IoT y Edge** para plataformas **ESP32** y **ESP8266 (Wemos D1 Mini)**, desarrollados en el marco de las asignaturas de la **Escuela Superior de Cómputo (ESCOM - IPN)**.

El repositorio abarca desde pruebas base de periféricos (UART y GPIO) hasta adquisición biométrica con publicación por **MQTT** y control inalámbrico de actuadores mediante **Wi-Fi SoftAP + UDP**.

---

## Catálogo de proyectos

| Proyecto | Plataforma | Sensores / Actuadores y Protocolos | Descripción |
| :--- | :--- | :--- | :--- |
| [Hola_mundo](esp32/Hola_mundo) | ESP32 | UART / Monitor Serie (`115200` bps) | Verificación básica de comunicación serial diferenciando `setup()` y `loop()`. |
| [LEDs](esp32/LEDs) | ESP32 | 3 LEDs vía GPIO (`18`, `21`, `22`) | Secuencia de encendido y apagado temporizado de salidas digitales. |
| [Oximetro](esp32/Oximetro) | ESP32 | Sensor MAX30100, I2C (`Wire`), UART (`115200` bps) | Lectura local de frecuencia cardiaca (BPM) y saturación de oxígeno (SpO2) con callback de detección de latido. |
| [Oximetro_MQTT](esp32/Oximetro_MQTT) | ESP32 | Sensor MAX30100, I2C (`Wire`), Wi-Fi STA, MQTT (`PubSubClient`) | Telemetría de ritmo cardiaco y SpO2 con filtrado de rango válido, reconexión automática y publicación en el tópico `oximetro/datos`. |
| [Servomotores_basico](esp8266/Servomotores_basico) | ESP8266 (Wemos D1 Mini) | 2 servomotores PWM (`D8`, `D2`) | Rutina cíclica de prueba y calibración de pulsos (`500–2500 µs`) para dos servomotores. |
| [Servomotores_Moviles](esp8266/Servomotores_Moviles) | ESP8266 (Wemos D1 Mini) | 2 servomotores PWM (`D8`, `D2`), Wi-Fi SoftAP, UDP (`8888`) | Punto de acceso Wi-Fi con servidor UDP para controlar el ángulo de cada servo remotamente mediante comandos `"SERVO,ANGULO"`. |

---

## Estructura del repositorio

```text
.
├── .github/workflows/
│   └── build.yml                       # CI con arduino-cli para ESP32 y ESP8266
├── esp32/
│   ├── Hola_mundo/
│   │   └── Hola_mundo.ino
│   ├── LEDs/
│   │   └── LEDs.ino
│   ├── Oximetro/
│   │   └── Oximetro.ino
│   └── Oximetro_MQTT/
│       ├── Oximetro_MQTT.ino
│       └── secrets.example.h
├── esp8266/
│   ├── Servomotores_basico/
│   │   └── Servomotores_basico.ino
│   └── Servomotores_Moviles/
│       ├── Servomotores_Moviles.ino
│       └── secrets.example.h
├── .gitignore
├── Makefile                            # Compilación reproducible local con arduino-cli
└── README.md
```

---

## Requisitos y dependencias

### Software y cores

- **Arduino IDE** (2.x recomendado) o **`arduino-cli`**.
- **URLs de Gestor de Tarjetas**:
  - ESP32 (`esp32:esp32`): `https://espressif.github.io/arduino-esp32/package_esp32_index.json`
  - ESP8266 (`esp8266:esp8266`): `https://arduino.esp8266.com/stable/package_esp8266com_index.json`

### Librerías usadas en el código

**Externas (instalar desde el Gestor de Librerías o `arduino-cli`):**

| Librería | Header `#include` | Proyectos que la utilizan |
| :--- | :--- | :--- |
| `MAX30100lib` (OXullo) | `"MAX30100_PulseOximeter.h"` | `Oximetro`, `Oximetro_MQTT` |
| `PubSubClient` (Nick O'Leary) | `<PubSubClient.h>` | `Oximetro_MQTT` |

**Incluidas en los cores oficiales:**

- ESP32: `<Wire.h>`, `<WiFi.h>`
- ESP8266: `<ESP8266WiFi.h>`, `<WiFiUdp.h>`, `<Servo.h>`

---

## Configuración, compilación y flasheo

### 1. Configurar credenciales locales

Los proyectos con conectividad de red leen sus credenciales desde un archivo `secrets.h` ignorado por Git. Antes de compilar para tu hardware, copia las plantillas y edita tus valores:

```bash
cp esp32/Oximetro_MQTT/secrets.example.h esp32/Oximetro_MQTT/secrets.h
cp esp8266/Servomotores_Moviles/secrets.example.h esp8266/Servomotores_Moviles/secrets.h
```

- En `esp32/Oximetro_MQTT/secrets.h`: define `WIFI_SSID`, `WIFI_PASSWORD`, `MQTT_SERVER`, `MQTT_PORT`, `MQTT_USER` y `MQTT_PASSWORD`.
- En `esp8266/Servomotores_Moviles/secrets.h`: define `AP_SSID` y `AP_PASSWORD` (mínimo 8 caracteres para WPA2).

### 2. Compilar y flashear con Arduino IDE

1. Instala los paquetes de tarjetas **esp32** y **esp8266** y las librerías `MAX30100lib` y `PubSubClient`.
2. Abre el archivo `.ino` del proyecto deseado (cada sketch reside en una carpeta con su mismo nombre).
3. Selecciona la placa y el puerto serial correspondiente:
   - Proyectos en `esp32/`: **ESP32 Dev Module** (`esp32:esp32:esp32`).
   - Proyectos en `esp8266/`: **LOLIN(WEMOS) D1 R2 & mini** (`esp8266:esp8266:d1_mini`).
4. Compila y carga el firmware; abre el Monitor Serie a **`115200` baudios** para ver los logs.

### 3. Compilación reproducible por línea de comandos (`Makefile` + `arduino-cli`)

```bash
# Instalar cores y librerías necesarias (solo la primera vez)
make setup

# Compilar todos los sketches (ESP32 y ESP8266)
make build

# O compilar por plataforma
make build-esp32
make build-esp8266
```

> Si aún no existe `secrets.h` en local, el `Makefile` copia temporalmente `secrets.example.h` durante la compilación y lo elimina automáticamente al finalizar para no dejar archivos sin rastrear. Si ya tienes tu propio `secrets.h`, se respeta sin sobrescribirlo ni borrarlo.

### Notas rápidas de prueba en ejecución

- **`Oximetro_MQTT`:** publica lecturas en el tópico MQTT `oximetro/datos` con el formato `Frecuencia Cardiaca:<bpm> bpm / SpO2:<spo2>%` cuando `30 < hr < 200` y `70 < spo2 <= 100`.
- **`Servomotores_Moviles`:** levanta un Access Point Wi-Fi y escucha paquetes UDP en el puerto `8888` con el formato `"SERVO,ANGULO"` (`1` = servo izquierdo, `2` = servo derecho, ángulo acotado a `0–180`), por ejemplo:
  ```bash
  # Conectado al AP del Wemos (IP por defecto 192.168.4.1)
  printf "1,90" | nc -u -w1 192.168.4.1 8888
  printf "2,180" | nc -u -w1 192.168.4.1 8888
  ```

---

## Conexiones y pinout

| Proyecto | Componente / Señal | Pin en código | Notas de hardware |
| :--- | :--- | :--- | :--- |
| `esp32/Hola_mundo` | Monitor Serie | USB / UART (`115200` bps) | Sin hardware externo adicional. |
| `esp32/LEDs` | LED rojo | `GPIO 18` | Resistencia limitadora de `220 Ω` (también funcional con `330 Ω`), cátodo a `GND`. |
| `esp32/LEDs` | LED verde | `GPIO 21` | Resistencia limitadora de `220 Ω` (también funcional con `330 Ω`), cátodo a `GND`. |
| `esp32/LEDs` | LED RGB | `GPIO 22` | LED RGB de 4 pines (cátodo común a `GND`, un canal conectado a `GPIO 22` con resistencia limitadora de `220 Ω` / `330 Ω`). |
| `esp32/Oximetro` y `Oximetro_MQTT` | Sensor MAX30100 (I2C) | Bus I2C por defecto (`SDA = GPIO 21`, `SCL = GPIO 22`) | Alimentación a `3.3 V` y `GND` desde el ESP32; el módulo integra resistencias pull-up I2C. |
| `esp8266/Servomotores_basico` y `Servomotores_Moviles` | Servo izquierdo (PWM) | `D8` (`GPIO 15`) | Servomotor `SG90` (pulsos `500–2500 µs`). Alimentación con fuente externa (batería de `9 V`) y `GND` común con el Wemos. |
| `esp8266/Servomotores_basico` y `Servomotores_Moviles` | Servo derecho (PWM) | `D2` (`GPIO 4`) | Servomotor `SG90` (pulsos `500–2500 µs`). Alimentación con fuente externa (batería de `9 V`) y `GND` común con el Wemos. |
