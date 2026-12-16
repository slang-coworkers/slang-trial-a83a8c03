//TEST:SIMPLE(filecheck=CHECK): -target spirv -g2 -emit-spirv-directly -stage compute -entry computeMain

// A DebugFunction's parent scope must be the DebugCompilationUnit of the module that defines the
// function. `simple_module` defines `TestFunctionB` in simple-module.slang and `TestFunctionA` in
// simple-module-impl.slang, which it pulls in with `__include`. An `__include`d file has no
// compilation unit of its own; its code belongs to the unit of the file that names it, so both
// functions take the unit of simple-module.slang while `computeMain` keeps this file's unit.

import simple_module;

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
[shader("compute")]
void computeMain(uint3 tid : SV_DispatchThreadID)
{
    outputBuffer[0] = TestFunctionA(3);
    outputBuffer[1] = TestFunctionB(4);
}

// CHECK-DAG: [[MAIN_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-include.slang"
// CHECK-DAG: [[MODULE_FILE:%[0-9]+]] = OpString "{{.*}}simple-module.slang"
// CHECK-DAG: [[IMPL_FILE:%[0-9]+]] = OpString "{{.*}}simple-module-impl.slang"

// CHECK-DAG: [[MAIN_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MAIN_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[MODULE_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MODULE_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[IMPL_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[IMPL_FILE]] %{{[0-9]+}}

// CHECK-DAG: [[MAIN_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}}
// CHECK-DAG: [[MODULE_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MODULE_SRC]] %uint_{{[0-9]+}}

// CHECK-DAG: [[MAIN_NAME:%[0-9]+]] = OpString "computeMain"
// CHECK-DAG: [[FUNC_A_NAME:%[0-9]+]] = OpString "TestFunctionA"
// CHECK-DAG: [[FUNC_B_NAME:%[0-9]+]] = OpString "TestFunctionB"

// DebugFunction operands: Name, Type, Source, Line, Column, Parent, LinkageName, ...
// CHECK-DAG: DebugFunction [[MAIN_NAME]] %{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_CU]] [[MAIN_NAME]]
// CHECK-DAG: DebugFunction [[FUNC_A_NAME]] %{{[0-9]+}} [[IMPL_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MODULE_CU]] [[FUNC_A_NAME]]
// CHECK-DAG: DebugFunction [[FUNC_B_NAME]] %{{[0-9]+}} [[MODULE_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MODULE_CU]] [[FUNC_B_NAME]]
