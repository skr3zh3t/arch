# Отчёт по лабораторной SP_LAB_3 (GNU make)

## Разбор makefile

Переменные собраны вверху, поменять программу или флаги можно в одном месте:

```make
CC      := gcc
CFLAGS  := -g -O0 -std=c17 -Wall
ASFLAGS := -g
SRC_DIR := src
BIN_DIR := bin
```

Список объектных файлов второй части выводится из списка исходников: `patsubst` заменяет `src/` на `bin/` и расширение на `.o`, `filter` отбирает Си- и ассемблерные файлы по отдельности:

```make
PART2_OBJ := $(patsubst $(SRC_DIR)/%.c,$(BIN_DIR)/%.o,$(filter %.c,$(PART2_SRCS))) \
             $(patsubst $(SRC_DIR)/%.S,$(BIN_DIR)/%.o,$(filter %.S,$(PART2_SRCS)))
```

Компиляция описана шаблонными правилами:

```make
$(BIN_DIR)/%.o: $(SRC_DIR)/%.c $(FLAGSTAMP)
	$(CC) $(CFLAGS) -MMD -c $< -o $@

$(BIN_DIR)/%.o: $(SRC_DIR)/%.S
	$(CC) $(ASFLAGS) -c $< -o $@
```

Автоматические переменные здесь обязательны, правило одно, а файлов оно касается многих, поэтому `$<` подставляет исходник, `$@` цель.

Для Си-файлов включён `-MMD`: gcc попутно с компиляцией пишет файл `bin/part2.d` с зависимостями от заголовков, и make подключает их все сразу:

```make
-include $(wildcard $(BIN_DIR)/*.d)
```

`wildcard` нужен т.к. до первой сборки файлов `.d` ещё нет, и без него `include` упал бы с ошибкой. Сейчас у программы один `.c`-файл и заголовков нет, но при появлении любого `#include` пересборка начнёт работать сама, без правок makefile.

Часть 1 собирается отдельно, с `-nostdlib`, потому что у неё своя точка входа и нет кода на Си:

```make
$(PART1): $(SRC_DIR)/part1_intel.S | $(BIN_DIR)
	$(CC) $(ASFLAGS) -nostdlib -static -no-pie $< -o $@
```

`| $(BIN_DIR)` - зависимость только по порядку, каталог нужен к моменту сборки, но его создание не должно портить счётчик свежести объекта. Ещё есть `clean` и `.PHONY` для `all` и `clean`.

## Инкрементальная пересборка

При изменении одного исходника пересобирается только он. Проверка:

```
$ make

$ touch src/part2.c
$ make
gcc -g -O0 -std=c17 -Wall -MMD -c src/part2.c -o bin/part2.o
gcc -g -O0 -std=c17 -Wall bin/part2.o bin/part2_intel.o -o bin/part2

$ touch src/part2_intel.S
$ make
gcc -g -c src/part2_intel.S -o bin/part2_intel.o
gcc -g -O0 -std=c17 -Wall bin/part2.o bin/part2_intel.o -o bin/part2
```

После `touch` одного файла пересобирается только его объектник и линковка, ассемблерный модуль не компилируется заново после правки Си и наоборот.

## Доп. 6 (автоматизация)

Имя программы и флаги - переменные, каталоги `src` и `bin` - переменные `SRC_DIR`/`BIN_DIR`, зависимости от заголовков строятся динамически (`-MMD` + `include $(wildcard *.d)`), есть `clean`, проект разложен по каталогам `src`, `bin` и корню с makefile.

## Доп. 7 (управление поведением через make)

Сделаны два пункта.

Отладочные сообщения - `make LOG=1` добавляет `-DLOG_ENABLED`, и Си-модуль печатает отладочную строку:

```
$ ./bin/part2 2 3
count = 6
1 2 3
3 2 1
```

Метод получения данных - `make INPUT=console`, вместо аргументов командной строки размеры спрашиваются с клавиатуры:

```
$ ./bin/part2
rows and cols: 3 2
1 2
3 3
2 1
```

У `.o`-файлов нет зависимости от `CFLAGS`, и после обычной сборки `make LOG=1` сказал бы «Nothing to be done». Поэтому добавлен файл-отпечаток `bin/cflags.stamp`. Правило сравнивает текущие флаги с записанными и обновляет файл только при изменении, а `.o` от него зависят. Поэтому смена режима пересобирает ровно то, что собрано с этими флагами, и не трогает ассемблерный модуль:

```
$ make LOG=1
gcc -g -O0 -std=c17 -Wall -DLOG_ENABLED -MMD -c src/part2.c -o bin/part2.o
gcc -g -O0 -std=c17 -Wall -DLOG_ENABLED bin/part2.o bin/part2_intel.o -o bin/part2

$ make
gcc -g -O0 -std=c17 -Wall -MMD -c src/part2.c -o bin/part2.o
gcc -g -O0 -std=c17 -Wall bin/part2.o bin/part2_intel.o -o bin/part2
```

## Как пользоваться

```
make                  # собрать bin/part1 и bin/part2
./bin/part1           # 1 или 0
./bin/part2 2 3       # матрица 2 на 3
make LOG=1            # пересобрать part2 с отладочным выводом
make INPUT=console    # пересобрать part2 с вводом размеров с клавиатуры
make clean            # убрать bin
```
