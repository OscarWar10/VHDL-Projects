# 🔌 SPI Master Design

Implementación VHDL de un SPI Master. Incluye el código fuente y el testbench para la simulación y la comprobación del diseño.

## 📂 Ficheros Principales
* **SPI_Master.vhdl:** Código fuente con la entidad y la arquitectura.
* **SPI_Master_tb.vhdl:** Testbench para simular el diseño y comprobar su comportamiento.

## ⚙️ Descripción de la Entidad
La entidad se encarga de realizar un intercambio de información a través de SPI (Serial Peripheral Interface) con otro módulo esclavo. SPI es un protocolo de comunicación serie síncrono, full-duplex y de tipo maestro-esclavo o master-slave. Este módulo se trata del maestro. El maestro debe seleccionar el esclavo con el que desea comunicarse y generar una señal de reloj SCLK que permita la sincronización en el intercambio de datos entre ambos módulos. Además, deberá permitir almacenar tanto el dato recibido como el que se dispone a enviar, entre otras cosas.

Normalmente un único maestro se mantiene conectado a varios dispositivos esclavos, los cuales selecciona mediante las líneas de selección SS0, SS1, SS2... En este caso el maestro está conectado únicamente a un esclavo
por simplicidad. De todos modos, en caso de querer modificar y permitir la comunicación con varios esclavos, dicha modificación no supondría un gran problema. Convendría añadir varios puertos de salida SS0, SS1, SS2...
según el número de esclavos y tratar su activación o desactivación mediante la FSM, de igual forma que se hace ahora. Por parte del esclavo no haría falta ningún cambio. Cada esclavo esta diseñado para atender las
comunicaciones solamente cuando su línea de selección SS pasa a nivel bajo '0'.

SPI cuenta con 4 modos de funcionamiento en función de la polaridad del reloj en reposo **CPOL** y la fase de muestro **CPHA**. En este caso se utiliza el Modo 0, tanto para el maestro como el esclavo ya que ambos
deben compartirlo.

| Modo SPI | CPOL | CPHA | Estado en reposo (SCLK) | Flanco de Muestreo (Lectura) | Cambio de Dato (Escritura) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Modo 0** | 0 | 0 | Bajo '0' | Flanco de subida | Flanco de bajada |
| **Modo 1** | 0 | 1 | Bajo '0' | Flanco de bajada | Flanco de subida |
| **Modo 2** | 1 | 0 | Alto '1' | Flanco de bajada | Flanco de subida |
| **Modo 3** | 1 | 1 | Alto '1' | Flanco de subida | Flanco de bajada |

* **CPOL (`0` / `1`):** Define el nivel lógico de la señal de reloj SCLK cuando no hay transmisión activa.
* **CPHA (`0` / `1`):** Define si los datos se capturan en el primer flanco `0` o en el segundo flanco `1` de cada ciclo de reloj.

En resúmen, el maestro realiza las siguientes acciones:
* Generar la señal de reloj SCLK.
* Controlar las líneas de selección del esclavo (SS).
* Iniciar y finalizar las transmisiones de datos.
* Enviar y recibir datos de forma full-duplex.
* Almacenar el dato recibido y el pendiente por enviar.

### ⚙️ Puertos de la Entidad
| Puerto | Tipo | Descripción |
| :--- | :---: | :--- |
| CLK | IN | Señal de reloj de 100 MHz compartida por todos los bloques secuenciales. |
| RST | IN | Señal asíncrona de reset activa a nivel alto. |
| DATA_TO_SEND | IN | Dato de 8 bits a enviar al esclavo. |
| DATA_TO_SEND_OK | IN | Señal de validación del nuevo dato a enviar. |
| MISO | IN | Master-In-Slave-Out: Puerto por el que llegan los bits en serie del esclavo. |
| MOSI | OUT | Master-Out-Slave-In: Puerto por el que salen los bits en serie hacia el esclavo. |
| SCLK | OUT | Señal de reloj de 1 MHz generada por el maestro. |
| SS | OUT | Línea de selección del esclavo. |
| DATA_RECEIVED | OUT | Dato de 8 bits recibido del esclavo. |
| DATA_RECEIVED_OK | OUT | Señal de validación del dato recibido. |

## ⚙️ Diagrama de Bloques Interno
El diagrama de bloques del diseño está formado por los siguientes componentes y sus respectivas funciones:
* Registro Datos Envío: Almacena el dato de 8 bits a enviar al esclavo y proporciona a través de MOSI cada uno de los bits en comunicación serie.
* Registro Datos Recibidos: Almacena el dato de 8 bits recibido del esclavo a través de MISO, también en comunicación serie.
* Prescaler: Proporciona la señal de reloj SCLK cuya frecuencia es de 1 MHz y cuyos pulsos duran un periodo de la señal CLK, 10 ns.
* Contador Bits: Cuenta el número de bits enviados y recibidos de acuerdo a los pulsos de activación de SCLK.
* Máquina de Estados Finita (FSM): Maneja el control de los componentes anteriores mediante tres estados (IDLE, PROCESSING, DONE) y algunas señales.

Los bloques secuenciales trabajan de acuerdo a la señal de reloj común CLK (cuya frecuencia es 100 MHz). Por otro lado, cuentan con la señal asíncrona RST que permite operar un reset sobre estos bloques y establecerlos en un estado inicial. La conexión entre estos bloques secuenciales y las señales CLK y RST no se ha ilustrado por simplicidad en el esquemático.

<p align="center">
  <img width="900" align = center src="../../BlockDiagrams/SPI_Master_Diagram.jpg">
</p>

## ⚙️ Máquina de Estados FSM
La máquina de estados diseñada es de tipo Moore, las salidas dependen únicamente del estado actual. Esta FSM cuenta con dos entradas y tres salidas:
* DATA_TO_SEND_OK (input): Indica con un nivel alto '1' que hay un nuevo dato que enviar.
* count (input): Indica el número de bits enviados/recibidos.
* enableProcess (output): Habilita con un nivel alto al Prescaler para la generación de la señal de reloj SCLK.
* endProcess (output): Reinicia mediante un nivel alto el contador y permite la carga del dato recibido en el puerto DATA_RECEIVED.
* SS (output): Controla la línea de selección del esclavo conmutando entre y '0' y '1'.

<p align="center">
  <img width="650" align = center src="../../StateDiagrams/SPI_Master_FSM.png">
</p>

## ⚙️ Simulación y Salidas Esperadas
Para verificar el funcionamiento de la entidad se hace uso de un test bench que lanza estímulos sobre los puertos de entrada para verificar el comportamiento de los puertos de salida. En la simulación el maestro envía tres datos x"10", x"33", x"80" al esclavo y en los tres casos siempre recibe x"FF" de su parte.

Cada uno de los intercambios de datos dura alrededor de 8000 ns (8 pulsos de SCLK con ciclos de 1000 ns --> 1 MHz) ya que se deben generar 8 pulsos de SCLK correspondientes a cada uno de los bits del dato enviado y recibido.

En las formas de onda se puede ver como por cada dato generado el maestro produce 8 pulsos de la señal de reloj SCLK. La señal SS que controla la línea de selección permanece a nivel bajo durante toda la transmisión y vuelve a nivel alto cuando esta acaba. En el final de la transmisión también podemos ver como el dato recibido se actualiza en el puerto DATA_RECEIVED y la señal de validación DATA_RECEIVED_OK se activa (durante un ciclo de CLK) en el mismo pulso de CLK que se actualiza DATA_RECEIVED. El puerto MOSI, por el que se transmiten los datos bit a bit al esclavo cambia en función de los bits que se envían. En cada dato se empieza siempre por el LSB. De la misma forma funciona MISO.
* x"10": 0 - 0 - 0 - 0 - 1 - 0 - 0 - 0. 
* x"33": 1 - 1 - 0 - 0 - 1 - 1 - 0 - 0.
* x"80": 0 - 0 - 0 - 0 - 0 - 0 - 0 - 1.

### 📊 Formas de Ondas
<img width="2000" align = center src="../../Waveforms/SPI_Master.png">

