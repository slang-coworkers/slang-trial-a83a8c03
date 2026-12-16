//TEST:SIMPLE(filecheck=CHECK):-target spirv -entry main -stage fragment -g2 -O0 -emit-spirv-directly

// A DebugFunction's parent scope must be the DebugCompilationUnit of the module that defines the
// function, not the entry-point file's compilation unit.
//
// - `calculateDistanceFromCenterModule` and `createRadialFadeModule` are defined in the imported
//   module shader-utils-module.slang, so they belong to that module's compilation unit.
// - `getIncludedValue` is defined in debug-source-import-include-sidecar.slang, which the imported
//   module debug-source-import-include-module.slang `#include`s. An included file has no
//   compilation unit of its own, so the function belongs to the including module's unit.
// - `main` is defined here and keeps this file's compilation unit.

import shader_utils_module;
import debug_source_import_include_module;

[shader("fragment")]
float4 main(float2 uv : TEXCOORD0) : SV_Target
{
    float distanceFromCenter = calculateDistanceFromCenterModule(uv);
    float radialFade = createRadialFadeModule(uv, 0.7);
    return float4(distanceFromCenter, radialFade, getIncludedValue(), 1.0);
}

// CHECK-DAG: [[MAIN_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-import.slang"
// CHECK-DAG: [[UTILS_FILE:%[0-9]+]] = OpString "{{.*}}shader-utils-module.slang"
// CHECK-DAG: [[INC_MODULE_FILE:%[0-9]+]] = OpString "{{.*}}debug-source-import-include-module.slang"
// CHECK-DAG: [[SIDECAR_FILE:%[0-9]+]] = OpString "{{.*}}debug-source-import-include-sidecar.slang"

// CHECK-DAG: [[MAIN_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MAIN_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[UTILS_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[UTILS_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[INC_MODULE_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[INC_MODULE_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[SIDECAR_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[SIDECAR_FILE]] %{{[0-9]+}}

// CHECK-DAG: [[MAIN_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}}
// CHECK-DAG: [[UTILS_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[UTILS_SRC]] %uint_{{[0-9]+}}
// CHECK-DAG: [[INC_MODULE_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[INC_MODULE_SRC]] %uint_{{[0-9]+}}

// CHECK-DAG: [[MAIN_NAME:%[0-9]+]] = OpString "main"
// CHECK-DAG: [[DIST_NAME:%[0-9]+]] = OpString "calculateDistanceFromCenterModule"
// CHECK-DAG: [[FADE_NAME:%[0-9]+]] = OpString "createRadialFadeModule"
// CHECK-DAG: [[INC_NAME:%[0-9]+]] = OpString "getIncludedValue"

// DebugFunction operands: Name, Type, Source, Line, Column, Parent, ...
// CHECK-DAG: DebugFunction [[MAIN_NAME]] %{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_CU]] [[MAIN_NAME]]
// CHECK-DAG: DebugFunction [[DIST_NAME]] %{{[0-9]+}} [[UTILS_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[UTILS_CU]] [[DIST_NAME]]
// CHECK-DAG: DebugFunction [[FADE_NAME]] %{{[0-9]+}} [[UTILS_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[UTILS_CU]] [[FADE_NAME]]
// CHECK-DAG: DebugFunction [[INC_NAME]] %{{[0-9]+}} [[SIDECAR_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[INC_MODULE_CU]] [[INC_NAME]]
