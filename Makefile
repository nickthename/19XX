SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -ExecutionPolicy Bypass -Command

MSYS_PATH ?= C:\msys64\ucrt64\bin;C:\msys64\usr\bin
BASS ?= .\tools\_bass.exe
N64CRC ?= .\tools\n64crc.exe
OUT_ROM ?= .\roms\19XXTE+J.z64
OUT_LOG ?= .\TE+J.log
OUT_SYM ?= .\TE+J.sym
ENTRY ?= .\19XXTE+.asm

ASM_SOURCES := $(wildcard src/*.asm)

.PHONY: all build clean

all: $(OUT_ROM)

build:
	$$ErrorActionPreference = 'Stop'; $$env:PATH = '$(MSYS_PATH);' + $$env:PATH; & 'make.exe' -C '.\tools'; if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE }; $$bass = @('.\tools\bass\bass\bass.exe', '.\tools\bass\bass\bass') | Where-Object { Test-Path -LiteralPath $$_ } | Select-Object -First 1; if ($$null -eq $$bass) { throw 'bass binary was not built' }; Copy-Item -LiteralPath $$bass -Destination '.\tools\_bass.exe' -Force; if ((Test-Path -LiteralPath '.\tools\n64crc') -and !(Test-Path -LiteralPath '.\tools\n64crc.exe')) { Copy-Item -LiteralPath '.\tools\n64crc' -Destination '.\tools\n64crc.exe' -Force }

$(OUT_ROM): $(ENTRY) $(ASM_SOURCES)
	$$ErrorActionPreference = 'Stop'; $$env:PATH = '$(MSYS_PATH);' + $$env:PATH; & '$(BASS)' -o '$(OUT_ROM)' '$(ENTRY)' -sym '$(OUT_SYM)' *> '$(OUT_LOG)'; if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE }; & '$(N64CRC)' '$(OUT_ROM)' *> $$null; exit $$LASTEXITCODE

clean:
	Remove-Item -LiteralPath '$(OUT_ROM)' -ErrorAction SilentlyContinue
	Remove-Item -LiteralPath '$(OUT_LOG)' -ErrorAction SilentlyContinue
	Remove-Item -LiteralPath '$(OUT_SYM)' -ErrorAction SilentlyContinue
