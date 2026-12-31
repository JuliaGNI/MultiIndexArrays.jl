# MultiIndexArrays

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://JuliaGNI.github.io/MultiIndexArrays.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://JuliaGNI.github.io/MultiIndexArrays.jl/dev/)
[![Build Status](https://github.com/JuliaGNI/MultiIndexArrays.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/JuliaGNI/MultiIndexArrays.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/JuliaGNI/MultiIndexArrays.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/JuliaGNI/MultiIndexArrays.jl)

`MultiIndexArrays.jl` provides array abstractions whose dimensions map between multi-dimensional
Cartesian indices and linear indices. Each dimension carries a `MultiIndexAxis`, so an array can be
indexed by linear integers, `CartesianIndex` values, or index tuples without flattening the
underlying multi-index structure by hand.

Alongside eager `MultiIndexArray` wrappers, the package provides `MultiIndexLazyArray` for
on-demand entry evaluation, `GridTensor` for rank-$N$ lazy tensors over a single shared grid with a
periodic stencil width, and `stencil_indices` for zero-allocation iteration over periodic
$(2w + 1)^D$ stencil neighbours. See the
[stable documentation](https://JuliaGNI.github.io/MultiIndexArrays.jl/stable/) or the
[development documentation](https://JuliaGNI.github.io/MultiIndexArrays.jl/dev/) for the full manual.

## Installation

`MultiIndexArrays.jl` requires Julia 1.12 or later. Install it from the Julia package manager:

```julia
using Pkg
Pkg.add("MultiIndexArrays")
```

## Quick Start

### Multi-index axes and arrays

A `MultiIndexAxis` maps between linear indices and `CartesianIndex` values for a multi-dimensional
index range. A `MultiIndexArray` pairs a parent array with one `MultiIndexAxis` per dimension:

```julia
using MultiIndexArrays

ax = MultiIndexAxis(1:3, 1:4)
ax[5]                     # CartesianIndex(2, 2)
ax[2, 2]                  # 5
ax[CartesianIndex(2, 2)]  # 5

data = collect(1.0:12.0)
mia = MultiIndexArray(data, ax)
mia[5]                    # 5.0
mia[(2, 2)]               # 5.0
mia[CartesianIndex(2, 2)] # 5.0
```

### Lazy multi-index arrays

`MultiIndexLazyArray` evaluates entries on demand from a callable taking `CartesianIndex` arguments,
and `Base.materialize` converts it to an eager `MultiIndexArray`:

```julia
mila = MultiIndexLazyArray(Float64, (I, J) -> Float64(I[1] + J[2]), (2, 3), (2, 3))
size(mila)                # (6, 6)
mila[(2, 1), (1, 3)]      # 5.0
mila[2, 5]                # 5.0

mat = Base.materialize(mila)
```

### Grid tensors and periodic stencils

`GridTensor` wraps a `MultiIndexLazyArray` whose axes all share the same grid together with a
non-negative stencil width $w$, preserving `Base.OneTo` axes and converting indexed entries to the
tensor element type. `stencil_indices` returns a lazy iterator over the periodic $(2w + 1)^D$
neighbour linear indices around a grid node:

```julia
lazy = MultiIndexLazyArray(Float64, (I, J, K) -> 1.0, (2, 3), (2, 3), (2, 3))
gt = GridTensor(lazy, 1)
size(gt)                        # (6, 6, 6)
gt[1, 2, 3]                     # 1.0

collect(stencil_indices(gt, 1)) # [6, 2, 4, 5, 1, 3, 6, 2, 4]
```

## API Summary

Exported types and functions:

- `MultiIndexAxis`: bijective map between `CartesianIndex` values and linear indices, constructed
  with `MultiIndexAxis(ci::CartesianIndices)`, `MultiIndexAxis(ranges::AbstractUnitRange...)`, or
  `MultiIndexAxis(sizes::Integer...)`.
- `AbstractMultiIndexArray` and `MultiIndexArray`: abstract supertype and eager wrapper pairing an
  `AbstractArray` with one `MultiIndexAxis` per dimension, constructed with
  `MultiIndexArray(parent, axs::NTuple{N, MultiIndexAxis})` or `MultiIndexArray(parent, axs...)`
  using `N` `MultiIndexAxis`, `NTuple{M, Int}`, or `NTuple{M, AbstractUnitRange}` arguments.
- `MultiIndexLazyArray`: lazy array evaluated from a callable over `MultiIndexAxis` axes, with
  `checkbounds` support and `Base.materialize` conversion to `MultiIndexArray`, constructed with
  `MultiIndexLazyArray(T, f, axs::NTuple{N, MultiIndexAxis})` or
  `MultiIndexLazyArray(T, f, axs...)` using the same `axs` forms as `MultiIndexArray`.
- `GridTensor`: rank-$N$ lazy array over one shared grid and a non-negative stencil width $w$, with
  `Array(gt)` materialisation and `parent(gt)` access to the underlying `MultiIndexLazyArray`.
- `stencil_indices`: zero-allocation lazy iterator over the periodic $(2w + 1)^D$ stencil
  neighbours of a linear index on a grid or `GridTensor`.

Public (non-exported) index helpers:

- `MultiIndexArrays.multiindex`: convert a linear index to a `CartesianIndex` on a grid tuple,
  `MultiIndexAxis`, or `nx × nv` grid.
- `MultiIndexArrays.linearindex`: convert a `CartesianIndex` to a linear index on a grid tuple,
  `MultiIndexAxis`, or `nx × nv` grid.

See the [library reference](https://JuliaGNI.github.io/MultiIndexArrays.jl/stable/library/) for
docstrings and method signatures of `GridTensor`, `stencil_indices`, `multiindex`, and
`linearindex`.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup and git
hooks.
