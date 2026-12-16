// This is a non-test helper for debug-function-compilation-unit-multi-root.slang (no //TEST:
// directive). It is the second root file of that test's translation unit.

__include "debug-function-compilation-unit-multi-root-c";

public int rootBFunc(int x)
{
    return x + 1;
}
