{
  "$GMExtension": "",
  "%Name": "GMLua",
  "androidactivityinject": null,
  "androidclassname": "GMLua",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMLua",
  "copyToTargets": 3035426161732616398,
  "description": "Lua 5.4 scripting: states, sandboxing, GML callbacks, coroutines",
  "exportToGame": true,
  "extensionVersion": "0.1.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMLua.ext",
      "final": "lua_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__lua_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_state_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_state_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_state_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_state_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_state_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_state_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_state_create",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} libs\n@param {Real} max_instructions\n@param {Real} max_memory\n@param {Real} max_time_ms\n@param {Real} console\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_state_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_state_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_take_console",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {String}",
          "externalName": "__EXT_NATIVE____lua_take_console",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_take_console",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_state_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_state_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_state_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_set_instruction_limit",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} instructions\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_set_instruction_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_set_instruction_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_set_memory_limit",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} bytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_set_memory_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_set_memory_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_set_time_limit",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_set_time_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_set_time_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_memory_used",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_get_memory_used",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_memory_used",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_instruction_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_get_instruction_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_instruction_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_collect_garbage",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_collect_garbage",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_collect_garbage",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_error",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_get_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_error_message",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {String}",
          "externalName": "__EXT_NATIVE__lua_get_error_message",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_error_message",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_traceback",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {String}",
          "externalName": "__EXT_NATIVE__lua_get_traceback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_traceback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_get_output",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} clear\n@returns {String}",
          "externalName": "__EXT_NATIVE__lua_get_output",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_get_output",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_set_global",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_set_global",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__lua_set_global",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_global_exists",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} state\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_global_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_global_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_add_module",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} state\n@param {String} name\n@param {String} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_add_module",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_add_module",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_coroutine_create",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} state\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_coroutine_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_coroutine_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_coroutine_status",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} coroutine\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_coroutine_status",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_coroutine_status",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "lua_coroutine_destroy",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} state\n@param {Real} coroutine\n@returns {Real}",
          "externalName": "__EXT_NATIVE__lua_coroutine_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "lua_coroutine_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_register",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} state\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_register",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_register",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____lua_begin_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_begin_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____lua_begin_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____lua_begin_call",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_begin_call",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____lua_begin_call",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____lua_begin_resume",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_begin_resume",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____lua_begin_resume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_begin_get_global",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} state\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_begin_get_global",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_begin_get_global",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____lua_continue",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_continue",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____lua_continue",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____lua_payload",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_payload",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____lua_payload",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__lua_fail",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} state\n@param {Real} code\n@param {String} message\n@returns {Real}",
          "externalName": "__EXT_NATIVE____lua_fail",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__lua_fail",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMLua_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMLua_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMLua_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMLua.dll",
          "name": "GMLua.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMLua.dylib",
          "name": "libGMLua.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMLua.so",
          "name": "libGMLua.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMLua.xcframework",
      "embed": 0,
      "name": "GMLua.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMLua",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMLua",
    "path": "folders/GMLua.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}