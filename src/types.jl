
using StaticArrays: MVector, MMatrix, MArray, SVector, SMatrix, SArray



mutable struct MapPosition
    mpos::MVector{4,Int16}

    function MapPosition()
        new(MVector(0,0,0,0))
    end

    function MapPosition(x::MVector{4,Int16})
        new(x)
    end

    function MapPosition(x::AbstractVector{<:Integer})
        @assert length(x) == 4 "Map position vector needs 4 entries."

        new(MVector(x...))
    end

    function MapPosition(x1,x2,x3,x4)
        new(MVector{4,Int16}(x1,x2,x3,x4))
    end
end

const MPos = MapPosition

Base.propertynames(::MPos) = (:x,:y,:cx,:cy)

function Base.getproperty(p::MPos,name::Symbol)::Int
    if name == :cx
        return getfield(p,1)[3]
    elseif name == :cy
        return getfield(p,1)[4]
    end

    return Base.getproperty(getfield(p,1),name)
end

function Base.setproperty!(p::MPos,name::Symbol,x::Int)::Nothing
    if name == :cx
        p.mpos[3] = x; return
    elseif name == :cy
        p.mpos[4] = x; return
    end

    Base.setproperty!(getfield(p,1),name,x); return
end

# Base.ndims(::Type{MPos}) = 1
# Base.size(::MPos) = (4,)
# Base.length(::MPos) = 4
# Base.iterate(p::MPos) = Base.iterate(getfield(p,1))
# Base.iterate(p::MPos,i::Integer) = Base.iterate(getfield(p,1),i)
Base.copyto!(dest::MPos,src) = Base.copyto!(getfield(dest,1),src)
Base.copyto!(dest::MPos,src::MPos) = Base.copyto!(getfield(dest,1),getfield(src,1))
Base.copy(p::MPos) = MPos(copy(getfield(p,1)))

Base.getindex(p::MPos,inds...) = Base.getindex(getfield(p,1),inds...)
Base.setindex!(p::MPos,X,inds...) = Base.setindex!(getfield(p,1),X,inds...)

Base.dotview(p::MPos,inds) = Base.dotview(getfield(p,1),inds)
Base.broadcast!(f,p::MPos,x...) = Base.broadcast!(f,getfield(p,1),x...)

Base.:(==)(p1::MPos,p2::MPos) = ==(getfield(p1,1),getfield(p2,1))
Base.isequal(p1::MPos,p2::MPos) = Base.isequal(getfield(p1,1),getfield(p2,1))

Base.sum(p::MPos) = Base.sum(getfield(p,1))

Base.println(p::MPos) = Base.println("MP($(p[1]),$(p[2]),$(p[3]),$(p[4]))")

add!(p1::MPos,p2::MPos) = getfield(p1,1) .+= getfield(p2,1)
add!(p1::MPos,p2::MPos,n::Int) = getfield(p1,1) .+= n.*getfield(p2,1)

sub!(p1::MPos,p2::MPos) = getfield(p1,1) .-= getfield(p2,1)
sub!(p1::MPos,p2::MPos,n::Int) = getfield(p1,1) .-= n.*getfield(p2,1)

function modc!(p::MPos)
    p_ = getfield(p,1)
    p_[3] += div(p_[1]-1+4096,16)-256
    p_[4] += div(p_[2]-1+4096,16)-256

    p_[1] = (p_[1]-1+4096)%16+1
    p_[2] = (p_[2]-1+4096)%16+1

    return p
end




const Pos = MVector{2,Int}

# Base.getindex(A::AbstractMatrix,p::Pos) = Base.getindex(A,p[1],p[2])
# Base.getindex(A::AbstractMatrix,p::Pos,l::Int) = Base.getindex(A,p[1],p[2],l)
Base.getindex(A::MMatrix, p::Pos) = Base.getindex(A,p[1],p[2])

Base.println(p::Pos) = Base.println("P($(p[1]),$(p[2]))")



const Mat2{T} = MMatrix{2,2,T}
const Vec2{T} = MVector{2,T}
const Mat3{T} = MMatrix{3,3,T}
const Vec3{T} = MVector{3,T}
const Mat4{T} = MMatrix{4,4,T}
const Vec4{T} = MVector{4,T}

function Matn(diag::Number...)
    l = length(diag)
    m = MMatrix{l,l}(zeros(eltype(diag),l,l))

    for d in eachindex(diag)
        m[d,d] = diag[d]
    end

    return m
end

function Matn(T::Type,diag::Number...)
    l = length(diag)
    m = MMatrix{l,l}(zeros(T,l,l))

    for d in eachindex(diag)
        m[d,d] = diag[d]
    end

    return m
end

const SMat2{T} = SMatrix{2,2,T}
const SVec2{T} = SVector{2,T}
const SMat3{T} = SMatrix{3,3,T}
const SVec3{T} = SVector{3,T}
const SMat4{T} = SMatrix{4,4,T}
const SVec4{T} = SVector{4,T}

function trans(x::Real,y::Real,z::Real)
    m = zeros(typeof(x),4,4)

    m[1:5:16] .= 1
    m[13] = x; m[14] = y; m[15] = z

    return Mat4(m)
end

function trans(T::Type,x::Real,y::Real,z::Real)
    m = zeros(T,4,4)

    m[1:5:16] .= T(1)
    m[13] = T(x); m[14] = T(y); m[15] = T(z)

    return Mat4{T}(m)
end

function scale(sx::Real,sy::Real,sz::Real)
    m = zeros(typeof(sx),4,4)

    m[1] = sx; m[6] = sy; m[11] = sz; m[16] = 1

    return Mat4(m)
end

function scale(T::Type,sx::Real,sy::Real,sz::Real)
    return Mat4{T}([sx 0 0 0
                 0 sy 0 0
                 0 0 sz 0
                 0 0 0 1])
end

scale(s::Real) = scale(s,s,s)

function rotx(ϕ::Real)
    return Mat4([1      0       0 0
                 0 cos(ϕ) -sin(ϕ) 0
                 0 sin(ϕ)  cos(ϕ) 0
                 0      0       0 1])
end

function rotx(T::Type,ϕ::Real)
    return Mat4{T}([1      0       0 0
                    0 cos(ϕ) -sin(ϕ) 0
                    0 sin(ϕ)  cos(ϕ) 0
                    0      0       0 1])
end

function roty(θ::Real)
    return Mat4([cos(θ)  0 sin(θ) 0
                 0       1      0 0
                 -sin(θ) 0 cos(θ) 0
                 0       0      0 1])
end

function roty(T::Type,θ::Real)
    return Mat4{T}([cos(θ)  0 sin(θ) 0
                 0       1      0 0
                 -sin(θ) 0 cos(θ) 0
                 0       0      0 1])
end

function rotz(ψ::Real)
    return Mat4([cos(ψ) -sin(ψ) 0 0
                 sin(ψ)  cos(ψ) 0 0
                 0            0 1 0
                 0            0 0 1])
end

function rotz(T::Type,ψ::Real)
    return Mat4{T}([cos(ψ) -sin(ψ) 0 0
                 sin(ψ)  cos(ψ) 0 0
                 0            0 1 0
                 0            0 0 1])
end

function rot(ϕ::Real,θ::Real,ψ::Real)
    return rotx(ψ)*roty(θ)*rotx(ϕ)
end

function rot(T::Type,ϕ::Real,θ::Real,ψ::Real)
    return rotx(T,ψ)*roty(T,θ)*rotx(T,ϕ)
end

function rot!(m::Mat4,ϕ::Real,θ::Real,ψ::Real)
    T = eltype(m)
    m *= rotx(T,ψ)
    m *= roty(T,θ)
    m *= rotx(T,ϕ)

    return 
end



mutable struct Callback
    id::Symbol

    active::Bool

    func::Function
    args::Tuple

    function Callback()
        new(Symbol(),false,emptyCallback,())
    end

    function Callback(func)
        new(Symbol(),false,func,())
    end

    function Callback(func,args)
        new(Symbol(),false,func,args)
    end

    function Callback(id,func,args)
        new(id,true,func,args)
    end

    function Callback(id,active,func,args)
        new(id,active,func,args)
    end
end

const F = Callback



mutable struct Counter
    id::Symbol
    c::Int

    function Counter(id::Symbol)
        new(id,0)
    end

    function Counter(id::Symbol,n::Int)
        new(id,n)
    end

    function Counter()
        new(Symbol(),0)
    end
end




mutable struct ArrayList{T}
    data::Vector{T}
    idx::Int

    function ArrayList(T::Type,n::Int)
        new{T}(Vector{T}(undef,n),0)
    end
end

function Base.getindex(a::ArrayList, inds...)
    return getindex(a.data, inds...)
end

function Base.setindex!(a::ArrayList, x, inds...)
    return setindex!(a.data,x,inds...)
end

function Base.getindex(a::ArrayList,id::Symbol)
    return getindex(a.data, findfirst(x -> x.id==id, a.data))
end

function Base.setindex!(a::ArrayList, x, id::Symbol)
    return setindex!(a.data,x,findfirst(x -> x.id==id, a.data))
end

function Base.eachindex(a::ArrayList)
    # return eachindex(a.data[1:a.idx])
    return Base.OneTo(a.idx)
end

function Base.push!(a::ArrayList, x)
    if a.idx >= length(a.data)           
        error("ArrayList is full, can't push new element."); return
    end

    a.idx += 1
    a.data[a.idx] = x

    return
end

function Base.pushfirst!(a::ArrayList,x)
    if a.idx >= length(a.data)
        error("ArrayList is full, can't push new element."); return
    end

    a.idx += 1
    a.data[2:a.idx] = a.data[1:a.idx-1]
    a.data[1] = x

    return
end

function pushat!(a::ArrayList,x,idx::Int)
    if a.idx >= length(a.data)
        error("ArrayList is full, can't push new element."); return
    end

    a.idx += 1
    a.data[idx+1:a.idx] = a.data[idx:a.idx-1]
    a.data[idx] = x

    return
end

function Base.pop!(a::ArrayList)
    a.idx = max(1,a.idx-1); return
end

function Base.popat!(a::ArrayList,id::Symbol)
    if a.idx == 0; return; end

    i = findfirst(x -> x.id==id, a.data[1:a.idx])
    if isnothing(i); @warn "ID not found, can't pop element."; return; end

    a.data[i:a.idx-1] = a.data[i+1:a.idx]
    a.idx -= 1

    return
end

function Base.popat!(a::ArrayList,ids::Symbol...)
    for id in ids; popat!(a,id); end; return
end

function Base.popat!(a::ArrayList,i::Int)
    if !(0 < i <= a.idx); @warn "Invalid index, can't pop element."; return; end

    a.data[i:a.idx-1] = a.data[i+1:a.idx]
    a.idx -= 1

    return
end

function Base.empty!(a::ArrayList)
    a.idx = 0; return
end

function Base.popfirst!(a::ArrayList)
    if a.idx == 0; @warn "ArrayList is empty, can't pop element."; return; end

    a.data[1:a.idx-1] .= a.data[2:a.idx]
    a.idx -= 1

    return
end

function swap!(a::ArrayList,idx1::Int,idx2::Int)
    a[idx1], a[idx2] = a[idx2], a[idx1]; return
end

function swap!(a::ArrayList,id1::Symbol,id2::Symbol)
    a[id1], a[id2] = a[id2], a[id1]

    return
end

function swapfields!(struct1,struct2,fieldname::Symbol)
    x = getfield(struct1,fieldname); y = getfield(struct2,fieldname)
    setfield!(struct1,fieldname,y); setfield!(struct2,fieldname,x)

    return
end

function swapfields!(a::ArrayList,fieldname::Symbol,id1::Symbol,id2::Symbol)
    swapfields!(a[id1],a[id2],fieldname)

    return
end

function Base.permute!(a::ArrayList,p::AbstractVector)
    @views permute!(a.data[1:a.idx],p)
end

function Base.findfirst(a::ArrayList,id::Symbol)
    return findfirst(x->x.id==id,a[1:a.idx])
end

function Base.in(item,a::ArrayList)
    return in(item,a.data[1:a.idx])
end

function Base.iterate(a::ArrayList)
    return @views iterate(a.data[1:a.idx])
end

function Base.iterate(a::ArrayList,t::Tuple{Any,Any})
    return @views iterate(a.data[1:a.idx],t)
end

Base.iterate(a::ArrayList,idx::Int) = @views iterate(a.data[1:a.idx],idx)

function Base.length(a::ArrayList)
    return a.idx
end

function Base.print(a::ArrayList)
    println("")
    println("Type: ",eltype(a.data))
    println("Len:  ",a.idx)
    println("Max:  ",length(a.data))

    for i in 1:a.idx
        println(a.data[i])
    end

    return
end

Base.println(a::ArrayList) = begin print(a); println("") end




