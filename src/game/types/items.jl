

mutable struct MapItem
    id::UInt32
    
    type::UInt16
    flag::UInt16
    pos::MPos
    # height::Int
    fg::Bool

    vis::Bool

    sprite::Symbol

    function MapItem()
        new(0,0,0,MPos(0,0,0,0),false,false,Symbol())
    end

    function MapItem(id,type,flag,pos,fg,vis,sprite)
        new(id,type,flag,pos,fg,vis,sprite)
    end
end