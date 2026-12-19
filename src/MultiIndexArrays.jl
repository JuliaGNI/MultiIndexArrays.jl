module MultiIndexArrays

include("multi_index_axis.jl")
include("multi_index_array.jl")
include("multi_index_lazy_array.jl")

export AbstractMultiIndexArray
export MultiIndexAxis
export MultiIndexArray
export MultiIndexLazyArray

include("indices.jl")
include("grid_tensor.jl")

export GridTensor
export stencil_indices

public multiindex, linearindex

end
