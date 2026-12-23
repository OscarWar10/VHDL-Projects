# 🔌 SPI Master Design

Implementación VHDL de un SPI Master. Incluye el código fuente y el testbench para la simulación y la comprobación del diseño.

## 📂 Ficheros Principales
* **SPI_Master.vhdl:** Código fuente con la entidad y la arquitectura.
* **SPI_Master_tb.vhdl:** Testbench para simular el diseño y comprobar su comportamiento.

## ⚙️ Descripción de la Entidad
La entidad de encarga de realizar un intercambio de información con otro módulo diferente. Este intercambio de información se lleva a cabo mediante SPI (Serial Peripheral Interface), un protocolo de comunicación serie
síncrono, full-duplex y de tipo maestro-esclavo o master-slave.

El maestro realiza las siguientes acciones:
* Generar la señal de reloj SCLK.
* Controlar las líneas de selección del esclavo (SS).
* Iniciar y finalizar las transmisiones de datos.
* Enviar y recibir datos de forma full-duplex.
* Almacenar el dato recibido y el pendiente por enviar.

## ⚙️ Diagrama de Bloques Interno
El diagrama de bloques del diseño está formado por los siguientes componentes y sus respectivas funciones:
* Registro Datos Envío: Almacena el dato de 8 bits a enviar al esclavo y proporciona a través de MOSI cada uno de los bits en comunicación serie.
* Registro Datos Recibidos: Almacena el dato de 8 bits recibido del esclavo a través de MISO, también en comunicación serie.
* Prescaler: Proporciona la señal de reloj SCLK cuya frecuencia es de 1 MHz y cuyos pulsos duran un periodo de la señal CLK, 10 ns.
* Contador Bits: Cuenta el número de bits enviados y recibidos de acuerdo a los pulsos de activación de SCLK.
* Máquina de Estados Finita (FSM): Maneja el control de los componentes anteriores mediante tres estados (IDLE, PROCESSING, DONE) y algunas señales.

<p align="center">
  <img width="650" align = center src="../../BlocksDiagrams/SPI_Master_Diagram.jpg">
</p>

## ⚙️ Máquina de Estados FSM
La máquina de estados diseñada es de tipo Moore, las salidas dependen únicamente del estado actual. Esta FSM cuenta con dos entradas y tres salidas:
* DATA_TO_SEND_OK (input): Indica con un nivel alto '1' que hay un nuevo dato que enviar.
* count (input): Indica el número de bits enviados/recibidos.
* enableProcess (output): Habilita con un nivel alto '1' al Prescaler para la generación de la señal de reloj SCLK.
* endProcess (output): Reinicia mediante un nivel alto '1' el contador y permite la carga del dato recibido en el puerto DATA_RECEIVED.
* SS (output): Controla la línea de selección del esclavo conmutando entre '0' y '1'.

<p align="center">
  <img width="650" align = center src="../../StateDiagrams/SPI_Master_FSM.png">
</p>
