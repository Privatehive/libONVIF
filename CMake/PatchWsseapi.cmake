# Patches gSOAP's plugin/wsseapi.c so it compiles without SAML.
# Usage: cmake -DWSSEAPI_FILE=<path to wsseapi.c> -P PatchWsseapi.cmake
#
# libONVIF uses a trimmed src/gsoap/wsse.h without saml1.h/saml2.h (these bind
# xsd__dateTime to struct timeval). wsseapi.c guards its SAML functions with
# SOAP_NAMESPACE_OF_saml1/saml2, but defines saml1_URI/saml2_URI unconditionally.

if (NOT WSSEAPI_FILE)
    message(FATAL_ERROR "WSSEAPI_FILE not set")
endif ()

file(READ "${WSSEAPI_FILE}" content)

foreach (ns saml1 saml2)
    set(unguarded "\nconst char *${ns}_URI = SOAP_NAMESPACE_OF_${ns};\n")
    set(guarded "\n#ifdef SOAP_NAMESPACE_OF_${ns}\nconst char *${ns}_URI = SOAP_NAMESPACE_OF_${ns};\n#endif\n")
    string(FIND "${content}" "${guarded}" already_patched)
    if (already_patched GREATER -1)
        continue()
    endif ()
    string(FIND "${content}" "${unguarded}" pos)
    if (pos EQUAL -1)
        message(FATAL_ERROR "PatchWsseapi: '${ns}_URI' definition not found in ${WSSEAPI_FILE}; check the patch against this gSOAP version")
    endif ()
    string(REPLACE "${unguarded}" "${guarded}" content "${content}")
endforeach ()

file(WRITE "${WSSEAPI_FILE}" "${content}")
