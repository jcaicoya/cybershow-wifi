cmake_minimum_required(VERSION 3.16)
project(ControlRoom LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(Qt6_DIR "C:/QT/6.7.3/msvc2022_64/lib/cmake/Qt6")
set(CMAKE_PREFIX_PATH "C:/QT/6.7.3/msvc2022_64")

find_package(Qt6 6.7 REQUIRED COMPONENTS Quick)
qt_policy(SET QTP0001 NEW)

set(PCAP_ROOT "${CMAKE_SOURCE_DIR}/3rdparty/npcap")
add_subdirectory(3rdparty/PcapPlusPlus)

qt_standard_project_setup()

qt_add_executable(ControlRoom
    src/main.cpp
    src/ControlRoomBackend.cpp
    src/ControlRoomBackend.h
)

qt_add_qml_module(ControlRoom
    URI ControlRoom
    VERSION 1.0
    QML_FILES
        qml/Main.qml
)

add_custom_command(TARGET ControlRoom POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy
    "${CMAKE_SOURCE_DIR}/qml/qmldir"
    "$<TARGET_FILE_DIR:ControlRoom>/qml/ControlRoom/qmldir"
    COMMENT "Copying qmldir to module path"
)

add_custom_command(TARGET ControlRoom POST_BUILD
    COMMAND "C:/QT/6.7.3/msvc2022_64/bin/windeployqt.exe"
            --qmldir "${CMAKE_SOURCE_DIR}/qml"
            "$<TARGET_FILE:ControlRoom>"
    COMMENT "Running windeployqt to deploy Qt dependencies"
)

target_link_libraries(ControlRoom
    PRIVATE Qt6::Quick
    PRIVATE Common++
    PRIVATE Packet++
    PRIVATE Pcap++
    PRIVATE Ws2_32
)