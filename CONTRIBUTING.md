# Contributing to File Management System

Thank you for your interest in contributing to this project! 🎉

## How to Contribute

### Reporting Bugs

If you find a bug, please open an issue with:
- A clear description of the problem
- Steps to reproduce the issue
- Expected vs actual behavior
- Your system information (OS, GCC version)
- Example input that causes the problem

### Suggesting Enhancements

Enhancement suggestions are welcome! Please open an issue describing:
- The enhancement you'd like to see
- Why it would be useful
- How it might be implemented

### Code Contributions

1. **Fork the repository**
   ```bash
   # Click the "Fork" button on GitHub
   ```

2. **Clone your fork**
   ```bash
   git clone https://github.com/stefanpeiculeasa/File-Management-System
   cd file-management-system
   ```

3. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

4. **Make your changes**
   - Write clear, commented code
   - Follow the existing code style
   - Test your changes thoroughly

5. **Commit your changes**
   ```bash
   git add .
   git commit -m "Add feature: brief description"
   ```

6. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**
   - Go to the original repository on GitHub
   - Click "New Pull Request"
   - Select your branch
   - Describe your changes

## Code Style Guidelines

### Assembly Code
- Use meaningful label names
- Add comments explaining complex operations
- Maintain consistent indentation
- Document register usage in complex routines

### Documentation
- Update README.md if adding features
- Add examples for new functionality
- Keep comments clear and concise

## Testing

Before submitting a PR:

1. **Compile both versions**
   ```bash
   make clean
   make all
   ```

2. **Test with example inputs**
   ```bash
   make test
   ```

3. **Test your specific changes**
   - Create test cases that exercise your code
   - Verify output is correct

## Areas for Contribution

### Possible Improvements
- **Performance optimization**: Improve allocation algorithms
- **Additional operations**: Add new file system operations
- **Better error handling**: More robust error messages
- **Memory visualization**: Tools to visualize memory layout
- **Test suite**: Automated testing framework
- **Documentation**: More examples and tutorials
- **64-bit support**: Port to x86-64 architecture
- **Alternative algorithms**: Best-fit, worst-fit allocation

### Known Issues
- Limited to 256 file IDs (byte limitation)
- No file name support (only numeric IDs)
- Defragmentation could be more efficient

## Questions?

Feel free to open an issue for:
- Questions about the code
- Help with setup
- Clarification on how something works
- Discussion of potential improvements

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing! 🙏
