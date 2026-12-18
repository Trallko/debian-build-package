cmake_minimum_required(VERSION 3.18)
project(debians-hello VERSION 0.1 LANGUAGES C)

add_executable(debians-hello main.c)
install(TARGETS debians-hello RUNTIME DESTINATION bin)
