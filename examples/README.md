# Example Files

This directory contains example input files to test the File Management System.

## Files

### input1.txt - Basic Operations
Tests ADD, GET, DELETE, and DEFRAG operations with multiple folders.

**Operations:**
1. Add 3 folders (IDs: 10, 20, 30)
2. Query folder 10
3. Delete folder 20
4. Defragment memory
5. Query folder 10 again

### input2.txt - Simple Test
Basic test with 2 folders and queries.

**Operations:**
1. Add 2 folders (IDs: 1, 2)
2. Query folder 1
3. Query folder 2

### input3.txt - Defragmentation Test
Tests defragmentation after deletion.

**Operations:**
1. Add 3 folders (IDs: 1, 2, 3)
2. Delete folder 2 (creates gap)
3. Defragment memory
4. Query folder 3 (should have new position)

### input4_memory_full.txt - Memory Full Test
Tests behavior when memory is insufficient.

**Operations:**
1. Add folder 1 with size 10000 (fills most memory)
2. Try to add folder 2 with size 100 (should fail)

## Running Examples

### Unidimensional Version
```bash
./unidimensional < examples/input1.txt
./unidimensional < examples/input2.txt
./unidimensional < examples/input3.txt
./unidimensional < examples/input4_memory_full.txt
```

### Bidimensional Version
```bash
./bidimensional < examples/input1.txt
./bidimensional < examples/input2.txt
./bidimensional < examples/input3.txt
./bidimensional < examples/input4_memory_full.txt
```

### Using Makefile
```bash
make test-unidim
make test-bidim
```
