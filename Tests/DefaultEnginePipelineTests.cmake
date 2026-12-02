# Run from a scratch directory: cmake -P <BOSS>/Tests/DefaultEnginePipelineTests.cmake
set(module "${CMAKE_CURRENT_LIST_DIR}/../DefaultEnginePipeline.cmake")
include("${module}")
set(scratch_directory "${CMAKE_CURRENT_BINARY_DIR}/DefaultEnginePipelineTests")

function(expect_engine_names engines expected_names)
  boss_write_default_engine_pipeline_header("${engines}" EngineNamesTestCase
    "${scratch_directory}/EngineNamesTestCase.hpp" engine_names)
  if(NOT engine_names STREQUAL expected_names)
    message(SEND_ERROR "'${engines}' gave the engine names '${engine_names}', not '${expected_names}'.")
  endif()
endfunction()

function(expect_header_contains engines expected_text)
  boss_write_default_engine_pipeline_header("${engines}" HeaderTextTestCase
    "${scratch_directory}/HeaderTextTestCase.hpp" engine_names)
  file(READ "${scratch_directory}/HeaderTextTestCase.hpp" header)
  string(FIND "${header}" "${expected_text}" position)
  if(position EQUAL -1)
    message(SEND_ERROR "The header for '${engines}' lacks '${expected_text}':\n${header}")
  endif()
endfunction()

# A separate cmake process runs each case, because FATAL_ERROR would end this script.
function(expect_configuration_failure engines)
  file(WRITE "${scratch_directory}/MalformedCase.cmake"
    "include(\"${module}\")\n"
    "boss_write_default_engine_pipeline_header([==[${engines}]==] MalformedCase "
    "\"${scratch_directory}/MalformedCase.hpp\" engine_names)\n")
  execute_process(COMMAND "${CMAKE_COMMAND}" -P "${scratch_directory}/MalformedCase.cmake"
    RESULT_VARIABLE result OUTPUT_QUIET ERROR_QUIET)
  if(result EQUAL 0)
    message(SEND_ERROR "'${engines}' did not stop CMake.")
  endif()
endfunction()

expect_engine_names("" "")
expect_engine_names("FITSDK;MailApp" "FITSDK;MailApp")
expect_engine_names(
  "[RefinableSynopsis;RecordQuery];FITSDK;MailApp;ArrowCompute;RefinableSynopsis;Monitoring"
  "RefinableSynopsis;FITSDK;MailApp;ArrowCompute;Monitoring")
expect_engine_names("[Head;[Inner;x;1]];Other" "Head;Other")

expect_header_contains("[Head;007]" "std::int64_t(7)")

expect_configuration_failure("[Head;x")
expect_configuration_failure("Head;x]")
expect_configuration_failure("[Head;[Inner;x]")
expect_configuration_failure("[Head;x]]")
expect_configuration_failure("[]")
expect_configuration_failure("[Head;[]]")
expect_configuration_failure("FITSDK;;MailApp")
expect_configuration_failure("symbol-store/FITSDK")
expect_configuration_failure("FIT SDK")
expect_configuration_failure([==["FITSDK"]==])
expect_configuration_failure([==[["Head";x]]==])
expect_configuration_failure("[[Head;x];y]")
expect_configuration_failure("[Head;x/y]")
expect_configuration_failure([==[[Head;"quote"inside"]]==])
expect_configuration_failure([==[[Head;"back\slash"]]==])
expect_configuration_failure([==[[Head;"unterminated]]==])
