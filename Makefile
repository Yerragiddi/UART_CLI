MCU ?= atmega328p
F_CPU ?= 16000000UL
BAUD ?= 9600

CC = avr-gcc
OBJCOPY = avr-objcopy
AVRDUDE ?= avrdude
PROGRAMMER ?= arduino
PORT ?= /dev/ttyACM0
UPLOAD_BAUD ?= 115200
CFLAGS = -mmcu=$(MCU) -DF_CPU=$(F_CPU) -DBAUD=$(BAUD) -Os -Wall -Wextra
TARGET = main

SRC_DIR = src
INC_DIR = inc
SRCS = $(wildcard $(SRC_DIR)/*.c)

all: $(TARGET).hex

$(TARGET).hex: $(TARGET).elf
	$(OBJCOPY) -O ihex -R .eeprom $< $@
	@echo "Build complete! Flash with: make flash"

$(TARGET).elf: $(SRCS)
	$(CC) $(CFLAGS) -I$(INC_DIR) -o $@ $^
	avr-size --format=avr --mcu=$(MCU) $@

flash: $(TARGET).hex
	$(AVRDUDE) -p $(MCU) -c $(PROGRAMMER) -P $(PORT) -b $(UPLOAD_BAUD) -U flash:w:$<:i

clean:
	rm -f *.elf *.hex *.o

.PHONY: all flash clean
