#
# Copyright (C) 2018-2026 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOCAL_PATH := device/samsung/j2lte

# Device overlay (static). TODO(fase 3+): migrar overlays compatibles a
# rro_overlays/ siguiendo el patrón de los portes Exynos legacy en LOS 20.
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Audio
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_0.xml \
    $(LOCAL_PATH)/configs/audio/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml

# Stack HIDL audio estilo LOS20 (referencia: universal7420-common).
# TODO(fase 4): audio.primary.universal3475 debe compilar contra la HAL 7.x
# de hardware/samsung/audio; audio_policy_configuration.xml requiere regen a
# version 7.0 (actualmente sigue siendo 1.0/3.0 del árbol 17.1).
PRODUCT_PACKAGES += \
    audio.primary.universal3475 \
    audio.r_submix.default \
    audio.usb.default \
    tinymix \
    android.hardware.audio.service \
    android.hardware.audio@7.1-impl:32 \
    android.hardware.audio.effect@7.0-impl:32

# Boot animation
TARGET_BOOTANIMATION_PRELOAD := true
TARGET_BOOTANIMATION_TEXTURE_CACHE := true
TARGET_SCREEN_HEIGHT := 960
TARGET_SCREEN_WIDTH := 540

# Bluetooth
# bt_vendor.conf lo lee el HAL de Bluetooth del vendor.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/bluetooth/bt_vendor.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/bluetooth/bt_vendor.conf

# HAL BT HIDL 1.0 custom (impl vive en universal3475-common/hardware/bluetooth).
# Enfoque validado por el porte Exynos7420 en LOS 20/21 (HIDL 1.0 sigue vivo).
PRODUCT_PACKAGES += \
    android.hardware.bluetooth@1.0-service

# Camera
# Wrapper legacy (CameraWrapper.cpp en common) contra camera.provider HIDL.
# TODO(fase 3): evaluar subida de provider 2.4 -> 2.5 (instancia legacy/0,
PRODUCT_PACKAGES += \
    camera.universal3475

# Graphics
# Device uses high-density artwork where available
PRODUCT_AAPT_CONFIG := large
PRODUCT_AAPT_PREF_CONFIG := hdpi
# A list of dpis to select prebuilt apk, in precedence order.
PRODUCT_AAPT_PREBUILT_DPI := hdpi xhdpi mdpi

# Keylayouts
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/gpio_keys.kl:system/usr/keylayout/gpio_keys.kl \
    $(LOCAL_PATH)/keylayout/sec_touchkey.kl:system/usr/keylayout/sec_touchkey.kl

# Touch features: HAL vendor.lineage.touch (IKeyDisabler). Lo usa el
# mecanismo nativo de LineageOS: LineageParts > Buttons > "Disable hardware
# navigation keys" escribe FORCE_SHOW_NAVBAR y el HAL deshabilita el
# touchkey (/sys/class/sec/sec_touchkey/input/enabled). Requiere registrar
# hardware/samsung en PRODUCT_SOONG_NAMESPACES (ver BoardConfigCommon.mk,
# FIX-026/N2): sin eso Soong analiza el bp pero no emite el modulo.
PRODUCT_PACKAGES += \
    vendor.lineage.touch@1.0-service.samsung

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.software.midi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.midi.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.ethernet.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.ethernet.xml

# Ramdisk
PRODUCT_PACKAGES += \
    init.target.rc

# Radio
# TODO(fase 5): bloque RIL completo pendiente de re-trabajo. En T desapareció
# TARGET_PROCESS_SDK_VERSION_OVERRIDE; el modelo objetivo es el del porte
# Exynos7420: radio@1.2-1.4 + config + TARGET_USES_VND_SECRIL contra el blob
# libsec-ril.so (tss310).
# C-1 (22/08): bloque Q neutralizado para el primer build.
# android.hardware.radio.deprecated@1.0 fue eliminado de AOSP en R y puede no
# existir como modulo en LOS 20 -> riesgo "missing module".
PRODUCT_PACKAGES += \
    libprotobuf-cpp-full \
    modemloader \
    libxml2

# PRODUCT_COPY_FILES rild.rc se restaura en fase 5 junto al nuevo bloque RIL.

# Vendor security patch level (vendor blobs from G550FYXXU1CRF1)
# Declarado via VENDOR_SECURITY_PATCH en BoardConfig.mk.

# Wi-Fi
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/wifi/cred.conf:system/etc/wifi/cred.conf \
    $(LOCAL_PATH)/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf \
    $(LOCAL_PATH)/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf \
    $(LOCAL_PATH)/configs/wifi/filter_ie:system/etc/wifi/filter_ie

# Inherit from universal3475-common
$(call inherit-product, device/samsung/universal3475-common/device-common.mk)

# Call the proprietary setup
$(call inherit-product, vendor/samsung/j2lte/j2lte-vendor.mk)


# Lights (device/samsung/j2lte/light): HAL propio de android.hardware.light@2.0.
#
# En lineage-20 no existe android.hardware.light@2.0-service.samsung (hardware/samsung
# no tiene el directorio lights), y android.hardware.light quedo fuera del manifest
# VINTF para que LightsService no se colgara esperando un servicio inexistente.
# En A13 el brillo de la pantalla lo aplica DisplayPowerController a traves de un
# BacklightAdapter que envuelve LightsService$LightImpl, asi que sin HAL el valor
# se guarda pero no llega al panel:
#
#   dumpsys display -> mDisplayDeviceConfig=DisplayDeviceConfig{... mBacklight=null ...}
#   dumpsys lights  -> Light id=0 ordinal=1 color=ff3e3e3e
#   lshal | grep light -> nada
#
# El servicio propio escribe en /sys/class/backlight/panel/brightness, que el driver
# del panel ya expone whose rango es 0..max_brightness (355 en este equipo).
PRODUCT_PACKAGES += \
    android.hardware.light@2.0-service.samsung

# Utilidad USB (app de sistema) + overlay de gestos.
#
# El panel de "Optimizaciones" ya NO esta aqui: vive dentro de la propia app de
# Ajustes (Ajustes -> Sistema -> Optimizaciones), implementado con un parche
# sobre packages/apps/Settings. Esta app solo deja cambiar la funcion USB
# (MTP / PTP / ADB / solo carga) y avisa con una notificacion al conectar el
# cable, algo que A13 ya no ofrece.
#
# Navegacion: por defecto quedan solo los botones fisicos/capacitivos
# (FORCE_SHOW_NAVBAR sin definir = 0). Para usar botones en pantalla o
# gestos, el usuario lo activa en LineageParts > Buttons (disable_nav_keys)
# y despues elige el modo en Ajustes > Gestos > System navigation, que
# LineageOS solo muestra cuando hay barra en pantalla. Nada se fuerza en
# cada boot: la eleccion del usuario persiste.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/privapp-permissions-j2lte-settings.xml:$(TARGET_COPY_OUT_PRODUCT)/privapp-permissions/j2lte-settings.xml

# Tema de negro puro (RRO sobre framework-res y sobre el launcher).
#
# En A13 el fondo del tema oscuro es #121212 y con el color dinamico el tono
# depende del wallpaper. Estos RRO lo pasan a negro puro. No son estaticos:
# se habilitan desde el init (PureBlack/pure-black.rc) y se pueden apagar
# con "cmd overlay disable" sin rehacer la build.
PRODUCT_PACKAGES += \
    j2lte-pure-black-framework \
    j2lte-pure-black-launcher

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/PureBlack/pure-black.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j2lte-pure-black.rc

# zram: swap comprimido en RAM (en vez de solo swap en particion).
#
# Con 814 MB de RAM utiles el unico swap disponible era vnswap0 (particion), y
# llega a 328 MB usados: I/O a flash y desgaste. Con zram el swap vive en RAM
# comprimida con LZ4, que es mucho mas rapido y no toca el flash.
#
# El driver esta en el kernel (drivers/staging/zram, CONFIG_ZRAM) y el init de
# activacion va aqui: 256 MB de zram con prioridad 100, dejando el swap en
# particion como respaldo. Si el kernel no tuviera CONFIG_ZRAM, los writes y el
# swapon fallan con un aviso de init y el boot continua igual.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/zram.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j2lte-zram.rc

# Daemon MTP de Samsung (ya esta en el vendor como /vendor/bin/mtpd).
#
# Es el que habla con el driver f_mtp_samsung (CONFIG_USB_ANDROID_SAMSUNG_MTP
# en el kernel) a traves de /dev/usb_mtp_gadget, y el que sirve el protocolo
# MTP por el socket /dev/socket/mtp. Sin el servicio, la funcion mtp del
# gadget no sirve nada.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/usb-mtp.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j2lte-mtpd.rc

# Ajuste termico de la CPU: techo de 897 MHz y governor interactive con
# valores conservadores.
#
# El Exynos 3475 con cooling pasivo se recalienta mucho (mas de 70 grados) y
# el PMIC acaba reiniciando el equipo por proteccion termica. Con el techo a
# 897 MHz la temperatura se queda entre 55 y 62 grados.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/Thermal/j2lte-thermal-tune.sh:$(TARGET_COPY_OUT_VENDOR)/bin/j2lte-thermal-tune \
    $(LOCAL_PATH)/Thermal/j2lte-thermal.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j2lte-thermal.rc

# Ajustes de ART: el heap por app va en system.prop y los limites del
# compilador de dex se ajustan en runtime (init/j2lte-art.rc).
#
# Las props del compilador de dex (dalvik.vm.dex2oat-Xmx y las demas) NO se
# pueden tocar en A13 en tiempo de build: la plataforma ya las define y
# ponerlas en system.prop o como PRODUCT_PROPERTY_OVERRIDES hace fallar el
# build al generar build.prop con "found duplicate sysprop assignments".
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/j2lte-art.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j2lte-art.rc

# Dalvik heap (Android 13 defaults: heapgrowthlimit=96m, heapsize=192m).
# Se definen en PRODUCT_SYSTEM_DEFAULT_PROPERTIES para que no sean
# sobrescritos por los defaults del build system (a diferencia de
# TARGET_SYSTEM_PROP/system_go.prop).
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    dalvik.vm.heapgrowthlimit=128m \
    dalvik.vm.heapsize=256m
