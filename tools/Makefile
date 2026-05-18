all: n64crc bass

n64crc: n64crc.c
	gcc -o n64crc n64crc.c

bass:
	test -d bass || git clone https://github.com/ARM9/bass.git -b v14
	cd bass/bass && make
