// This is a non-test helper for debug-function-compilation-unit-multi-root.slang (no //TEST:
// directive). The second root file of that test `__include`s it.

implementing debug_function_compilation_unit_multi_root;

public int includedFunc(int x)
{
    return x + 2;
}
