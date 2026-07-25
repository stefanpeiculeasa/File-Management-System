# File Management System

A file management system simulator implemented in x86 assembly language (32-bit), featuring both unidimensional and bidimensional memory management strategies.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Memory Models](#memory-models)
- [Operations](#operations)
- [Building and Running](#building-and-running)
- [Input Format](#input-format)
- [Output Format](#output-format)
- [Examples](#examples)
- [Implementation Details](#implementation-details)
- [Requirements](#requirements)

## Overview

This project implements a simple file system simulator that manages "folders" (file blocks) in a simulated memory space. It provides two different memory management approaches:

- **Unidimensional**: Linear 1024-byte memory space
- **Bidimensional**: 1024×1024 byte matrix (1MB total)

Both implementations support adding, querying, deleting, and defragmenting folders in memory.

## Features

- **Dynamic Memory Allocation**: First-fit algorithm for space allocation
- **Memory Defragmentation**: Compacts memory by eliminating gaps
- **Query Operations**: Find and display folder locations
- **Delete Operations**: Remove folders and free memory
- **Two Memory Models**: Choose between 1D or 2D memory representation

## Memory Models

### Unidimensional Model (`Unidimensional.s`)

- **Memory Size**: 1024 bytes (linear array)
- **Address Format**: Single index (0-1023)
- **Output Format**: `(start, end)` - linear positions

### Bidimensional Model (`Bidimensional.s`)

- **Memory Size**: 1024×1024 bytes (1MB matrix)
- **Address Format**: Row and column coordinates
- **Output Format**: `((row_start, col_start), (row_end, col_end))`
- **Layout**: Memory organized as 1024 rows × 1024 columns

## Operations

### 1. ADD (Operation Code: 1)
Adds one or more folders to memory.

**Input:**
- Number of folders to add
- For each folder: ID and size (in bytes)

**Output:**
- For each folder: `ID: (start_position, end_position)` on success
- `ID: (0, 0)` or `ID: ((0, 0), (0, 0))` on failure (insufficient space)

**Note:** Sizes are rounded up to the nearest multiple of 8 bytes.

### 2. GET (Operation Code: 2)
Retrieves the location of a specific folder.

**Input:**
- Folder ID to query

**Output:**
- Position(s) of the folder in memory
- `(0, 0)` if not found (unidimensional) or equivalent in bidimensional

### 3. DELETE (Operation Code: 3)
Removes a folder from memory.

**Input:**
- Folder ID to delete

**Output:**
- List of all remaining folders with their locations

### 4. DEFRAG (Operation Code: 4)
Defragments memory by eliminating gaps.

**Output:**
- List of all folders with their new locations after compaction

## Building and Running

### Prerequisites

- GCC (with 32-bit support)
- Linux operating system
- 32-bit libraries (on 64-bit systems)

### Install 32-bit Support (Ubuntu/Debian)

```bash
sudo apt-get install gcc-multilib
sudo apt-get install libc6-i386
```

### Compile

```bash
# Compile unidimensional version
gcc -m32 -no-pie Unidimensional.s -o unidimensional

# Compile bidimensional version
gcc -m32 -no-pie Bidimensional.s -o bidimensional
```

### Run

```bash
# Run with input from file
./unidimensional < input.txt

# Run with input from file
./bidimensional < input.txt

# Or run interactively
./unidimensional
```

## Input Format

```
<number_of_operations>
<operation_code> [operation_specific_parameters]
...
```

### Example Input

```
5
1 3 10 100 20 200 30 150
2 10
3 20
4
2 10
```

**Explanation:**
1. **Line 1**: 5 operations to perform
2. **Line 2**: ADD operation - add 3 folders (ID=10, size=100), (ID=20, size=200), (ID=30, size=150)
3. **Line 3**: GET operation - query folder with ID=10
4. **Line 4**: DELETE operation - delete folder with ID=20
5. **Line 5**: DEFRAG operation - defragment memory
6. **Line 6**: GET operation - query folder with ID=10 again (to see new position after defrag)

## Output Format

### Unidimensional Output

```
10: (0, 12)
20: (13, 37)
30: (38, 56)

(0, 12)

10: (0, 12)
30: (13, 31)

10: (0, 12)
30: (13, 31)

(0, 12)
```

### Bidimensional Output

```
10: ((0, 0), (0, 12))
20: ((0, 13), (0, 37))
30: ((0, 38), (0, 56))

((0, 0), (0, 12))

10: ((0, 0), (0, 12))
30: ((0, 13), (0, 31))

10: ((0, 0), (0, 12))
30: ((0, 13), (0, 31))

((0, 0), (0, 12))
```

## Examples

### Example 1: Basic Operations

**Input:**
```
3
1 2 1 16 2 32
2 1
2 2
```

**Output (Unidimensional):**
```
1: (0, 1)
2: (2, 5)

(0, 1)

(2, 5)
```

### Example 2: Memory Full

**Input:**
```
2
1 1 1 10000
1 2 2 100
```

**Output (Unidimensional):**
```
1: (0, 1249)

2: (0, 0)
```

### Example 3: Defragmentation

**Input:**
```
4
1 3 1 100 2 100 3 100
3 2
4
2 3
```

**Output (Unidimensional):**
```
1: (0, 12)
2: (13, 25)
3: (26, 38)

1: (0, 12)
3: (13, 25)

1: (0, 12)
3: (13, 25)

(13, 25)
```

## Implementation Details

### Memory Allocation Strategy

- **Algorithm**: First-fit
- **Allocation Unit**: 8 bytes (sizes rounded up to multiples of 8)
- **Free Space Marker**: Byte value `0`
- **Occupied Space Marker**: Folder ID (1-255)

### Defragmentation Algorithm

The defragmentation process uses a bubble-sort-like approach:

1. Scan memory for gaps (zeros between non-zero blocks)
2. Swap adjacent bytes to move zeros toward the end
3. Repeat until no more gaps exist
4. Update folder positions

### Data Structures

- **`memory`**: Main storage space (1024 or 1048576 bytes)
- **`current_folders_array`**: Tracks active folders (ID and size pairs)
- **`current_folders`**: Count of active folders

### Key Assembly Routines

- `find_space`: Locates free contiguous memory
- `fill_loop`: Writes folder ID to allocated space
- `find_sequence`: Searches for a specific folder by ID
- `defrag_loop`: Performs memory compaction
- `modify_current_folders`: Updates folder tracking array

## Requirements

- **Architecture**: x86 (32-bit)
- **OS**: Linux
- **Assembler**: GAS (GNU Assembler)
- **Compiler**: GCC with `-m32` flag
- **Standard Library**: C standard library for I/O functions

## Academic Context

This project was developed as part of the ASC (Computer System Architecture) course lab assignment, demonstrating low-level memory management concepts and x86 assembly programming skills.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

Stefan Peiculeasa

## Contributing

This is an academic project, but suggestions and improvements are welcome! Feel free to:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

**Note**: This is an educational project designed to demonstrate assembly programming and memory management concepts. It is not intended for production use.
