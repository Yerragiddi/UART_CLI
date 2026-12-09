# Interrupt-driven UART CLI — ATmega328P

An AVR firmware learning project that accepts serial commands and controls the LED on PB5 (Arduino Uno digital pin 13). The UART receive ISR enqueues bytes in a circular buffer; the foreground loop consumes bytes, echoes them and parses completed command lines.

## Commands

| Command | Action |
|---|---|
| `led on` | Set PB5 high |
| `led off` | Set PB5 low |
| `status` | Print the LED pin state |
| `blink` | Blink three times, ending with LED off |
| `help` | List commands |

## Architecture

```text
USART RX interrupt -> 32-byte RX ring buffer -> foreground parser -> GPIO / UART response
```

The ring buffer reserves one slot to distinguish full from empty (31 usable bytes). New bytes are dropped when it is full. UART transmission polls the data-register-empty flag in the foreground, not inside the RX ISR.

## Build and flash

Install avr-gcc, avr-libc, avr-binutils, make and avrdude. From the repository root:

```sh
make
make flash PORT=/dev/ttyACM0
```

The flash defaults assume an Arduino Uno-compatible ATmega328P bootloader at 115200 baud; override PORT, PROGRAMMER and UPLOAD_BAUD for your setup. On Windows, use the applicable COM port. Open a serial terminal at 9600 baud, 8N1, and send a command followed by CR or LF.

## Limitations and next steps

- TX remains polling-based and the blink command uses blocking delays.
- Long input lines are truncated; overflow handling and recovery need improvement.
- Add a receive-overflow counter, non-blocking blink state machine and parser tests.
- Changes have been reviewed statically; no fresh toolchain build or hardware test is recorded.
