# Убираем VLOG с содержимым запросов без изменения настроек процесса.
set_property(SOURCE "${CMAKE_CURRENT_SOURCE_DIR}/td/telegram/SynchronousRequests.cpp"
             APPEND PROPERTY COMPILE_DEFINITIONS STRIP_LOG=1)
