PREFIX ?= /usr/local

all: bin/icongen

bin/icongen: icongen.swift
	mkdir -p bin
	swiftc -O icongen.swift -o bin/icongen

install: bin/icongen
	install -d $(PREFIX)/bin
	install -m 0755 bin/icongen $(PREFIX)/bin/icongen

clean:
	rm -rf bin

.PHONY: all install clean
