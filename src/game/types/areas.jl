
struct Area
    id::UInt32

    pos::MPos               # area... area
    dx::Int; dy::Int
    fg::Bool

    data::Matrix{UInt16}

    function Area(); new(0,MPos(),0,0,false,zeros(Int,0,4)); end
    function Area(id,pos,dx,dy,fg,data); new(id,pos,dx,dy,fg,data); end
end
