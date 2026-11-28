

mutable struct Object
    id::UInt32
    
    type::UInt8
    pos::MPos
    # height::Int
    fg::Bool

    c::Int

    sprite::Symbol

    function Object()
        new(0,0,MPos(0,0,0,0),false,Symbol())
    end

    function Object(id,type,pos,fg,c,sprite)
        new(id,type,pos,fg,c,sprite)
    end
end