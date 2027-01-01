find_package(Qt6 6.12 REQUIRED COMPONENTS Quick LabsStyleKit Test)
qt_add_executable(qavsi-navigation-range-check checks.cpp)
qt_add_qml_module(qavsi-navigation-range-check
    URI Qavsi.Material3.NavigationRangeTest
    IMPORTS Qavsi.Icons.Material
    QML_FILES Scene.qml
    IMPORT_PATH "${QavsiMaterial3_QML_IMPORT_DIR}" "${QavsiIcons_QML_IMPORT_DIR}")
target_link_libraries(qavsi-navigation-range-check PRIVATE Qt6::Quick Qt6::Test QavsiMaterial3::Style QavsiIcons::Material)
get_target_property(material_plugin_type QavsiIconsMaterialPlugin TYPE)
if(material_plugin_type STREQUAL "STATIC_LIBRARY")
    target_link_libraries(qavsi-navigation-range-check PRIVATE QavsiIconsMaterialPlugin)
endif()
qavsi_icons_add_material_fonts(qavsi-navigation-range-check ALL VARIABLE)
target_compile_definitions(qavsi-navigation-range-check PRIVATE
    QAVSI_IMPORT_PATH="${QavsiMaterial3_QML_IMPORT_DIR}")
add_test(NAME navigation-range COMMAND qavsi-navigation-range-check)
set_tests_properties(navigation-range PROPERTIES
    LABELS "controls;software"
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
