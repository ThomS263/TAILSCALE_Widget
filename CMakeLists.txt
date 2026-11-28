cmake_minimum_required(VERSION 3.16)
project(tailscale-plasma-widget NONE)

find_package(ECM REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)

set(PLUGIN_ID thoms263.tailscale-monitor)
set(PACKAGE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/package)

if(PACKAGE_PLASMOID)
    set(OUTPUT_FILE ${CMAKE_CURRENT_BINARY_DIR}/tailscale-plasma-widget-v1.6.0.plasmoid)
    add_custom_target(plasmoid ALL
        COMMAND ${CMAKE_COMMAND} -E tar cfv ${OUTPUT_FILE} --format=zip
            contents metadata.json icon.svg
        WORKING_DIRECTORY ${PACKAGE_DIR}
        BYPRODUCTS ${OUTPUT_FILE}
        VERBATIM
    )
endif()

install(DIRECTORY ${PACKAGE_DIR}/ DESTINATION ${KDE_INSTALL_DATADIR}/plasma/plasmoids/${PLUGIN_ID})
