

mutable struct Sign
    id::UInt32
    
    pos::MPos
    # height::Int
    fg::Bool

    str::Vector{String}

    function Sign()
        new(0,MPos(0,0,0,0),false,[])
    end

    function Sign(id,pos,fg,str)
        new(id,pos,fg,str)
    end
end