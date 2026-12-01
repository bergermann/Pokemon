
struct Teleport
    id::UInt32

    tpos::MPos              # position to teleport to

    pos::MPos               # teleport area
    dx::Int; dy::Int

    fg::Bool

    transition::UInt8

    function Teleport(); new(0,MPos(),MPos(),0,0,false,0); end
    function Teleport(id,tpos,pos,dx,dy,fg,transition); 
        new(id,tpos,pos,dx,dy,fg,transition); end
end
