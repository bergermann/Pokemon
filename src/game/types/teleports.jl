
struct Teleport
    id::UInt32

    tpos::MPos              # position to teleport to
    dir::Direction

    pos::MPos               # teleport area
    dx::Int; dy::Int

    fg::Bool

    transition::UInt8

    function Teleport(); new(0,MPos(),DIR_NULL,MPos(),0,0,false,0); end
    function Teleport(id,tpos,dir,pos,dx,dy,fg,transition); 
        new(id,tpos,dir,pos,dx,dy,fg,transition); end
end
