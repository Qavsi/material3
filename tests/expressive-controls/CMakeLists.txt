find_package(Qt6 6.12 REQUIRED COMPONENTS Quick Test)
qt_add_executable(qavsi-material-expressive-check checks.cpp)
target_link_libraries(qavsi-material-expressive-check PRIVATE Qt6::Quick Qt6::Test QavsiMaterial3::Style QavsiIcons::Material)
get_target_property(material_plugin_type QavsiIconsMaterialPlugin TYPE)
if(material_plugin_type STREQUAL "STATIC_LIBRARY")
    target_link_libraries(qavsi-material-expressive-check PRIVATE QavsiIconsMaterialPlugin)
endif()
qavsi_icons_add_material_fonts(qavsi-material-expressive-check ALL VARIABLE)
target_compile_definitions(qavsi-material-expressive-check PRIVATE
    QAVSI_EXPRESSIVE_IMPORT_PATH="${QavsiMaterial3_QML_IMPORT_DIR}"
    QAVSI_EXPRESSIVE_FIXTURE="${CMAKE_CURRENT_SOURCE_DIR}/Gallery.qml")
add_test(NAME material-expressive-controls COMMAND qavsi-material-expressive-check)
set_tests_properties(material-expressive-controls PROPERTIES
    LABELS "style;software"
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
