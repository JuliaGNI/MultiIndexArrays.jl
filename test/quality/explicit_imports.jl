using ExplicitImports
using MultiIndexArrays

const NON_PUBLIC_QUALIFIED = (
    :Callable,     # Base
    :materialize  # Base
)

test_explicit_imports(MultiIndexArrays;
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED))
