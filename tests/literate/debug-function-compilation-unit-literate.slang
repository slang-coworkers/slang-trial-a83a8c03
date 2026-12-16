//TEST:SIMPLE(filecheck=CHECK):-target spirv -entry computeMain -stage compute -g2 -emit-spirv-directly

// A function imported from a literate module keeps that module's DebugCompilationUnit as its
// DebugFunction parent scope. The module's code is parsed from synthetic source files, one per
// code block, that share the path of literate-helper.slang.md.

import literate_helper;

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
[shader("compute")]
void computeMain()
{
    outputBuffer[0] = literateAdd(40, 2);
}

// CHECK-DAG: [[MAIN_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-literate.slang"
// CHECK-DAG: [[MAIN_SRC:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MAIN_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[MAIN_CU:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}}

// CHECK-DAG: [[MAIN_NAME:%[0-9]+]] = OpString "computeMain"
// CHECK-DAG: [[ADD_NAME:%[0-9]+]] = OpString "literateAdd"

// DebugFunction operands: Name, Type, Source, Line, Column, Parent, LinkageName, ...
// CHECK-DAG: DebugFunction [[MAIN_NAME]] %{{[0-9]+}} [[MAIN_SRC]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[MAIN_CU]] [[MAIN_NAME]]

// Capture `literateAdd`'s source and parent, then require the parent to be the compilation unit of
// that same source, which must be the literate module's file.
// CHECK-DAG: DebugFunction [[ADD_NAME]] %{{[0-9]+}} [[ADD_SRC:%[0-9]+]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[ADD_CU:%[0-9]+]] [[ADD_NAME]]
// CHECK-DAG: [[ADD_CU]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[ADD_SRC]] %uint_{{[0-9]+}}
// CHECK-DAG: [[ADD_SRC]] = OpExtInst %void %{{[0-9]+}} DebugSource [[ADD_FILE:%[0-9]+]] %{{[0-9]+}}
// CHECK-DAG: [[ADD_FILE]] = OpString "{{.*}}literate-helper.slang.md"
