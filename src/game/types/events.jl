



struct Event
    id::UInt32

    pos::MPos               # event area
    dx::Int; dy::Int
    fg::Bool

    onpress::Bool
    dir::Direction
    flags::FlagSet
    callback::Callback

    function Event(); new(0,MPos(),0,0,false,false,DIR_NULL,FlagSet(),F0); end
    function Event(id,pos,dx,dy,fg,onpress,dir,flags,callback);
        new(id,pos,dx,dy,fg,onpress,dir,flags,callback); end
end

struct EventQueue
    sheets::Vector{Symbol}
    npcs::Vector{Symbol}
    sprites::Vector{Symbol}

    flags::Pokemon.FlagSet

    l::Int
    queue::Matrix{Int}

    function EventQueue()
        new([],[],[],FlagSet(),0,zeros(Int,10,0))
    end

    function EventQueue(sheets,npcs,sprites,flags,queue)
        new(sheets,npcs,sprites,flags,size(queue,2),queue)
    end
end

mutable struct Events
    active::Bool
    c::Int
    idx::Int
    branch::Int
    queue::EventQueue

    function Events()
        new(false,0,1,0,EventQueue())
    end

    function Events(active,c,idx,branch,queue)
        new(active,c,idx,branch,queue)
    end
end