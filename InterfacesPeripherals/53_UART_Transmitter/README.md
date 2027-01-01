# 🔌 UART Transmitter Design.

Implementación VHDL de un UART Transmitter. Incluye el código fuente y el testbench para la simulación y la comprobación del diseño.

## 📂 Ficheros Principales
* **UART_Transmitter.vhdl:** Código fuente con la entidad y la arquitectura.
* **UART_Transmitter_tb.vhdl:** Testbench para simular el diseño y comprobar su comportamiento.

## 🧩 Descripción de la Entidad
Esta entidad es la parte de un controlador UART encargada de convertir datos en paralelo en una señal serie asíncrona que se envía por el puerto TX a otra entidad receptora UART Receiver. Al ser un intercambio asíncrono, no existe una señal de reloj compartida. Por este motivo, tanto el transmisor como el receptor deben conocer la velocidad a la que se transmite cada bit a través del puerto/cable TX y así no provocar errores en la recepción de los datos. Esta velocidad es conocida como Baud Rate y dentro de UART existe una lista de velocidades estándar: 1200, 2400, 9600, 19200, 230400... En este caso usaremos un Baud Rate de 9600. Esta velocidad equivale a 9600 bits/segundo o 0.104 ms/bit.

A diferencia de otras interfaces como SPI, la comunicación UART es punto a punto, es decir, se da únicamente entre dos dispositivos, el transmisor y el receptor.

Además de la velocidad a la que se transmite cada bit, el transmisor y receptor deben conocer el formato de la trama enviada/recibida. Este formato se suele escribir con una nomenclatura de tres caracteres en función de:
* **Bits de Datos:** Normalmente son 8 bits (1 byte), aunque están permitidos 5, 6, 7, 8 o 9 bits.
* **Bit de Paridad:** Sin paridad (N), paridad par (E), paridad impar (O) o el bit de paridad se establece fijo en 1 o 0 (M/S).
* **Bit de Parada:** Suele ser 1 bit aunque también se pueden enviar 2 bits.

Este UART Transmitter utiliza una estructura 8-N-1, es decir, 8 bits de datos, sin bit de paridad y con 1 bit de parada. La trama completa tendrá un tamaño de 10 bits: 1 bit de START + 8 bits de datos + 1 bit de STOP.

### 🔌 Puertos de la Entidad
| Puerto | Tipo | Descripción |
| :--- | :---: | :--- |
| CLK | IN | Señal de reloj de 100 MHz compartida por todos los bloques secuenciales. |
| RST | IN | Señal asíncrona de reset activa a nivel alto. |
| DATA | IN | Dato de 8 bits a enviar al UART Receiver. |
| DATA_OK | IN | Señal de validación del nuevo dato a enviar. |
| TX | OUT | Puerto por el que se transmiten los bits de la trama al UART Receiver. |
| BUSY | OUT | Señal activa a nivel bajo que indica que el UART Transmitter está realizando una transmisión. |

## 🗺️ Diagrama de Bloques Interno


## 🔄 Máquina de Estados FSM


## 🧪 Simulación y Salidas Esperadas


### 📈 Formas de Ondas

