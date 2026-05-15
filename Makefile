APP := source_to_zhuyin_image
SRC := source_to_zhuyin_image.m

.PHONY: all run test clean

all: $(APP)

$(APP): $(SRC)
	clang -fobjc-arc -framework AppKit $(SRC) -o $(APP)

run: $(APP)
	./$(APP) source.txt

test: $(APP)
	sh tests/run_tests.sh

clean:
	rm -f $(APP) output-*.jpg output.jpg
