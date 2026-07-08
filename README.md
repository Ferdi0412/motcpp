<h1 align="center">motcpp</h1>

<p align="center">
  <a href="https://github.com/Geekgineer/motcpp/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-AGPL--3.0-blue.svg" alt="License">
  </a>
</p>

<p align="center">
  <a href="https://github.com/Geekgineer/motcpp">Original by Geekgineer</a>
</p>

---

This fork of [**motcpp**](https://github.com/Geekgineer/motcpp) keeps only the "main" library files. I did this because I needed to download it to a couple devices with terribly slow internet connection, and were very slow when building.

### Minimum requirements:
- C++ 17
- CMake 3.20
- Eigen3 3.3
- [optional] ONNX Runtime 1.16

### CMake
For ONNX Runtime to work, it's easiest to add it as a subdirectory:
```cmake
cmake_add_subdirectory(motcpp)

add_executable(main main.cpp)
target_link_libraries(main PRIVATE motcpp::motcpp)
```