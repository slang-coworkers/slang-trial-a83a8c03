//TEST:SIMPLE(filecheck=CHECK):-target spirv -entry computeMain -stage compute -g2 -emit-spirv-directly tests/spirv/debug-function-compilation-unit-multi-root-b.slang

// Two root files form one translation unit, so each gets its own DebugCompilationUnit. The second
// root, debug-function-compilation-unit-multi-root-b.slang, defines `rootBFunc` and `__include`s
// debug-function-compilation-unit-multi-root-c.slang, which defines `includedFunc`. An `__include`d
// file has no compilation unit of its own; its code belongs to the unit of the root that names it,
// so both functions take the second root's unit while `computeMain` keeps this file's unit.

module debug_function_compilation_unit_multi_root;

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
[shader("compute")]
void computeMain()
{
    outputBuffer[0] = rootBFunc(1) + includedFunc(2);
}

// CHECK-DAG: [[A_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-multi-root.slang"
// CHECK-DAG: [[B_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-multi-root-b.slang"
// CHECK-DAG: [[C_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-multi-root-c.slang"

// CHECK-DAG: [[A_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[A_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[B_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[B_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[C_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[C_FILE]] %{{[0-9]+}}

// CHECK-DAG: [[A_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[A_SRC]] %uint_{{[0-9]+}}
// CHECK-DAG: [[B_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[B_SRC]] %uint_{{[0-9]+}}

// CHECK-DAG: [[MAIN_NAME:%[0-9]+]] = OpString "computeMain"
// CHECK-DAG: [[B_NAME:%[0-9]+]] = OpString "rootBFunc"
// CHECK-DAG: [[C_NAME:%[0-9]+]] = OpString "includedFunc"

// DebugFunction operands: Name, Type, Source, Line, Column, Parent, LinkageName, ...
// CHECK-DAG: DebugFunction [[MAIN_NAME]] %{{[0-9]+}} [[A_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[A_CU]] [[MAIN_NAME]]
// CHECK-DAG: DebugFunction [[B_NAME]] %{{[0-9]+}} [[B_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[B_CU]] [[B_NAME]]
// CHECK-DAG: DebugFunction [[C_NAME]] %{{[0-9]+}} [[C_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[B_CU]] [[C_NAME]]
