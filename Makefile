# Makefile for File Management System

# Compiler and flags
CC = gcc
CFLAGS = -m32 -no-pie

# Target executables
UNIDIM_TARGET = unidimensional
BIDIM_TARGET = bidimensional

# Source files
UNIDIM_SRC = Unidimensional.s
BIDIM_SRC = Bidimensional.s

# Default target
all: $(UNIDIM_TARGET) $(BIDIM_TARGET)

# Compile unidimensional version
$(UNIDIM_TARGET): $(UNIDIM_SRC)
	@echo "Compiling unidimensional version..."
	$(CC) $(CFLAGS) $(UNIDIM_SRC) -o $(UNIDIM_TARGET)
	@echo "✓ Unidimensional executable created"

# Compile bidimensional version
$(BIDIM_TARGET): $(BIDIM_SRC)
	@echo "Compiling bidimensional version..."
	$(CC) $(CFLAGS) $(BIDIM_SRC) -o $(BIDIM_TARGET)
	@echo "✓ Bidimensional executable created"

# Clean compiled files
clean:
	@echo "Cleaning compiled files..."
	rm -f $(UNIDIM_TARGET) $(BIDIM_TARGET)
	rm -f *.o
	@echo "✓ Clean complete"

# Run tests
test-unidim: $(UNIDIM_TARGET)
	@echo "Running unidimensional tests..."
	@if [ -f examples/input1.txt ]; then \
		./$(UNIDIM_TARGET) < examples/input1.txt; \
	else \
		echo "No test file found"; \
	fi

test-bidim: $(BIDIM_TARGET)
	@echo "Running bidimensional tests..."
	@if [ -f examples/input1.txt ]; then \
		./$(BIDIM_TARGET) < examples/input1.txt; \
	else \
		echo "No test file found"; \
	fi

# Run all tests
test: test-unidim test-bidim

# Help
help:
	@echo "File Management System - Makefile Commands"
	@echo "==========================================="
	@echo "make              - Build both versions"
	@echo "make unidimensional - Build unidimensional version only"
	@echo "make bidimensional  - Build bidimensional version only"
	@echo "make clean        - Remove compiled files"
	@echo "make test         - Run tests on both versions"
	@echo "make test-unidim  - Run tests on unidimensional version"
	@echo "make test-bidim   - Run tests on bidimensional version"
	@echo "make help         - Show this help message"

.PHONY: all clean test test-unidim test-bidim help
