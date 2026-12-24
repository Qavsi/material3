cmake_minimum_required(VERSION 3.30)
project(QavsiComboBoxTeardownCheck LANGUAGES CXX)
find_package(Qt6 6.12 REQUIRED COMPONENTS Quick LabsStyleKit Test)
qt_standard_project_setup(REQUIRES 6.12)
if(NOT TARGET QavsiMaterial3::Style)
    find_package(QavsiMaterial3 0.1 CONFIG REQUIRED)
endif()

qt_add_executable(qavsi-combobox-teardown-check checks.cpp)
target_compile_features(qavsi-combobox-teardown-check PRIVATE cxx_std_20)
target_link_libraries(qavsi-combobox-teardown-check PRIVATE Qt6::Quick Qt6::Test QavsiMaterial3::Style)
target_compile_definitions(qavsi-combobox-teardown-check PRIVATE
    QAVSI_IMPORT_PATH="${QavsiMaterial3_QML_IMPORT_DIR}")
enable_testing()
add_test(NAME combobox-teardown COMMAND qavsi-combobox-teardown-check)
set_tests_properties(combobox-teardown PROPERTIES
    LABELS "controls;software"
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
