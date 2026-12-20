vcpkg_check_linkage(ONLY_STATIC_LIBRARY)

vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO alandtse/CommonLibSSE-NG
    REF "v${VERSION}"
    SHA512 fc2c5d2b2df013eac89ffd66b66aa3fa916fc9483b0f2872f0df8470015c575a59fd535c3fe03e23bfad8eb7b485848b385c4512fc5520967334fa750f7b2ace
    HEAD_REF ng
)

# CommonLib's patch-safety option compiles MinHook's three-file hde64 decoder.
vcpkg_from_github(
    OUT_SOURCE_PATH HDE64_SOURCE_PATH
    REPO TsudaKageyu/minhook
    REF v1.3.4
    SHA512 8a33233598b56ad9da44d22d470c2432f68364dac31bc719fcd6b085e681fa10ddd41865fbde056ee7f4e7a075cc135344b6bf444eadbd7e7314ee1bedfd89b5
    HEAD_REF master
)

if("vr" IN_LIST FEATURES)
    vcpkg_from_github(
        OUT_SOURCE_PATH OPENVR_SOURCE_PATH
        REPO ValveSoftware/openvr
        REF 60eb187801956ad277f1cae6680e3a410ee0873b
        SHA512 bb85b4705e7095ac65df9969112b2df8930cee7917cc5f14231c5a0ffeed7a73ffa60727fd32f8786a403656f95a3ec0f80bf3ceabc5b8ede964aefb920bc718
        HEAD_REF master
    )

    # CommonLib's VR build includes extern/openvr/headers and links extern/openvr/lib/win64.
    # Stage the pinned openvr checkout there so the build can find openvr.h and openvr_api.lib.
    file(COPY "${OPENVR_SOURCE_PATH}/headers" DESTINATION "${SOURCE_PATH}/extern/openvr")
    file(COPY "${OPENVR_SOURCE_PATH}/lib" DESTINATION "${SOURCE_PATH}/extern/openvr")
endif()

vcpkg_check_features(OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    FEATURES
        ae     ENABLE_SKYRIM_AE
        se     ENABLE_SKYRIM_SE
        vr     ENABLE_SKYRIM_VR
        ini    COMMONLIB_INI
        json   COMMONLIB_JSON
        toml   COMMONLIB_TOML
        random COMMONLIB_RANDOM
        xbyak  SKSE_SUPPORT_XBYAK
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DBUILD_TESTS=OFF
        -DCOMMONLIB_ENABLE_IPO=ON
        -DSKSE_SUPPORT_PATCH_SAFETY=ON
        "-DFETCHCONTENT_SOURCE_DIR_HDE64=${HDE64_SOURCE_PATH}"
        ${FEATURE_OPTIONS}
)

vcpkg_cmake_install()

# Move cmake/CommonLibSSE.cmake (add_commonlibsse_plugin etc.) next to the config.
vcpkg_cmake_config_fixup(PACKAGE_NAME CommonLibSSE CONFIG_PATH lib/cmake/CommonLibSSE)

file(INSTALL "${SOURCE_PATH}/cmake/CommonLibSSE.cmake" DESTINATION "${CURRENT_PACKAGES_DIR}/share/CommonLibSSE")

if("vr" IN_LIST FEATURES)
    # Install openvr_api.lib so its path in the exported targets file is relocatable.
    file(INSTALL "${OPENVR_SOURCE_PATH}/headers/openvr.h" DESTINATION "${CURRENT_PACKAGES_DIR}/include")
    file(INSTALL "${OPENVR_SOURCE_PATH}/lib/win64/openvr_api.lib" DESTINATION "${CURRENT_PACKAGES_DIR}/lib")

    # Patch the absolute buildtrees path to openvr_api.lib that CMake bakes into the exported targets.
    set(_openvr_repl [[:${_IMPORT_PREFIX}/lib/openvr_api.lib]])
    file(READ "${CURRENT_PACKAGES_DIR}/share/CommonLibSSE/CommonLibSSE-targets.cmake" _targets)
    string(REGEX REPLACE
        ":[A-Za-z]:[^;\"<>]*/openvr_api\\.lib"
        "${_openvr_repl}"
        _targets "${_targets}")
    file(WRITE "${CURRENT_PACKAGES_DIR}/share/CommonLibSSE/CommonLibSSE-targets.cmake" "${_targets}")
endif()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(
    FILE_LIST
        "${SOURCE_PATH}/COPYING.txt"
        "${SOURCE_PATH}/EXCEPTIONS.md"
        "${HDE64_SOURCE_PATH}/LICENSE.txt"
)
