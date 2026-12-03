# types for npcs on map stuff

mutable struct NPC
    id::UInt32

    
    pos1::MapPosition   # current position
    pos2::MapPosition   # next position
    pos_::MapPosition   # planned position
    posh::MapPosition   # home position

    height::Int
    fg::Bool
    dir::Direction

    sprite::Symbol
    spriteid::Int
    
    dynamic::Bool
    pattern::Int
    parg1::Int
    parg2::Int
    c1::Int
    c2::Int

    trainerid::UInt16
    range::Int

    str::Vector{String}
    event::Symbol

    function NPC()
        new(
            0,          # id
            MPos(),     # current position
            MPos(),     # next position
            MPos(),     # planned position
            MPos(),     # home position
            0,false,DIR_NULL,
            Symbol(),0,false,
            0,0,0,0,0,
            0,0,
            [],Symbol())
    end

    function NPC(
            id,
            pos1,
            pos2,
            mpos_,
            posh,
            height,fg,dir,
            sprite,spriteid,
            dynamic,pattern,parg1,parg2,c1,c2,
            trainerid,range,
            str,event
        )
        
        new(
            id,
            pos1,
            pos2,
            mpos_,
            posh,
            height,fg,dir,
            sprite,spriteid,
            dynamic,pattern,parg1,parg2,c1,c2,
            trainerid,range,
            str,event
        )
    end
end
