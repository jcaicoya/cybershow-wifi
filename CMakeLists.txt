cmake_minimum_required(VERSION 3.16)
project(ControlRoom LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.3 REQUIRED COMPONENTS Quick)

qt_standard_project_setup()

qt_add_executable(ControlRoom
    src/main.cpp
    src/ControlRoomBackend.cpp
    src/ControlRoomBackend.h
    src/LiveDnsUdpReceiver.cpp
    src/LiveDnsUdpReceiver.h
)

qt_add_qml_module(ControlRoom
    URI ControlRoom
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/MapView.qml
        qml/Node.qml
        qml/LinkLine.qml
        qml/PulseLayer.qml
        qml/Pulse.qml
        qml/Timeline.qml
)

target_link_libraries(ControlRoom
    PRIVATE Qt6::Quick
)
