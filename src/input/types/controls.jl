
const walkable::Vector{UInt16}  = UInt8[0,5,6,7,20,22,23]
const bikeable::Vector{UInt16}  = UInt8[0,5,6,  20,22,23]
const swimmable::Vector{UInt16} = UInt8[  2,3,  20,22,23]

mutable struct Input
    press::Bool
    hold::Bool
end

mutable struct Inputs
    A::Input
    B::Input

    L::Input
    R::Input

    up::Input
    right::Input
    down::Input
    left::Input

    start::Input
    select::Input

    pause::Input
    next::Input

    function Inputs()
        new([Input(false,false) for _ in fieldnames(Inputs)]...)
    end
end

const km = Base.ImmutableDict(
    GLFW.KEY_SPACE          => :A,
    GLFW.KEY_ENTER          => :A,

    GLFW.KEY_LEFT_CONTROL   => :B,
    GLFW.KEY_LEFT_SHIFT     => :B,
    GLFW.KEY_BACKSPACE      => :B,

    GLFW.KEY_Q              => :L,

    GLFW.KEY_E              => :R,

    GLFW.KEY_W              => :up,
    GLFW.KEY_UP             => :up,

    GLFW.KEY_S              => :down,
    GLFW.KEY_DOWN           => :down,

    GLFW.KEY_A              => :left,
    GLFW.KEY_LEFT           => :left,

    GLFW.KEY_D              => :right,
    GLFW.KEY_RIGHT          => :right,

    GLFW.KEY_X              => :start,

    GLFW.KEY_Y              => :select,

    GLFW.KEY_P              => :pause,
    GLFW.KEY_N              => :next
)

function setupInputs(km)
    inputs = Inputs()

    d = Base.ImmutableDict(
        [key => getfield(inputs,input) for (key,input) in km]...
    )

    return inputs, d
end



mutable struct Dialogue
    str::Vector{String}
    n::UInt8
    l::UInt8
    callback::Callback

    function Dialogue()
        new([""],0x01,0x01,Callback())
    end
end



mutable struct MenuDex
    select::Int
    info::Bool
    page::Int
    speed::Int

    function MenuDex()
        new(1,false,0,0)
    end
end

mutable struct MenuPkmn
    select::Int

    swapping::Bool
    swap::Int
    # choice::Int

    sub::Bool
    # subslot::Int
    # submode::Int

    function MenuPkmn()
        new(1,false,0,false)
    end
end

mutable struct MenuNav
    select::Int

    function MenuNav()
        new(1)
    end
end

mutable struct MenuBags
    bag::Int
    select::Vector{Int}
    cursor::Vector{Int}

    function MenuBags()
        new(1,ones(5),ones(5))
    end
end

mutable struct MenuSelf
    select::Int

    function MenuSelf()
        new(1)
    end
end

mutable struct MenuSave
    select::Int

    function MenuSave()
        new(1)
    end
end

mutable struct MenuOpt
    select::Int

    function MenuOpt()
        new(1)
    end
end

mutable struct MenuBattle
    m1::Bool
    s1::Integer
    m2::Bool
    s2::Integer
    # bag::Bool
    pkmn::Bool
    pkmns::MenuPkmn

    function MenuBattle()
        new(false,0,false,0,false,MenuPkmn())
    end
end

mutable struct Menu
    main::Bool
    select::Int

    dex::Bool
    menudex::MenuDex
    pkmn::Bool
    menupkmn::MenuPkmn
    bags::Bool
    menubags::MenuBags
    battlebags::MenuBags
    pnav::Bool
    menupnav::MenuNav
    self::Bool
    menuself::MenuSelf
    save::Bool
    menusave::MenuSave
    optn::Bool
    menuoptn::MenuOpt

    function Menu()
        new(
            false,
            1,

            false,
            MenuDex(),
            false,
            MenuPkmn(),
            false,
            MenuBags(),
            MenuBags(),
            false,
            MenuNav(),
            false,
            MenuSelf(),
            false,
            MenuSave(),
            false,
            MenuOpt()
        )
    end
end

mutable struct Choice
    active::Bool
    exit::Int
    sel::Int
    max::Int

    layer::Integer

    func::Callback

    function Choice()
        new(false,0,0,0,6,Callback())
    end
end

mutable struct InputState
    inputlock::Bool
    textlock::Bool
    npclock::Bool

    map::Bool
    move::Bool

    menu::Menu

    choice::Choice

    dialogue::Bool

    battle::MenuBattle

    pause::Bool

    function InputState()
        new(
            false,
            false,
            false,

            false,
            false,

            Menu(),

            Choice(),

            false,

            MenuBattle(),

            false,
        )
    end
end


const dirs = Base.ImmutableDict(
    0 => MPos( 0, 0, 0, 0),
    1 => MPos(-1, 0, 0, 0),
    2 => MPos( 0, 1, 0, 0),
    3 => MPos( 1, 0, 0, 0),
    4 => MPos( 0,-1, 0, 0),
)

function invdir(dir::Int)
    return (dir!=0)*((dir+1)%4+1)
end

function getdir(input::Input)::Int
    if input.up
        return 1
    elseif input.right
        return 2
    elseif input.down
        return 3
    else
        return 4
    end
end



mutable struct Controls
    pos1::MapPosition   # current position
    pos2::MapPosition   # next position
    pos_::MapPosition   # planned position

    height::Int
    fg::Bool
    dir::Int            # 1,2,3,4 = N,E,S,W

    walkable::Vector{UInt8} # currently walkable tiles

    movea::Bool
    movec::Int
    movet::Int
    movel::Int

    dialogue::Dialogue

    input::InputState

    function Controls(x::Int,y::Int,cx::Int,cy::Int,h::Int,fg::Bool,dir::Int)
        new(
            MPos(x,y,cx,cy),
            MPos(x,y,cx,cy),
            MPos(x,y,cx,cy),
            h,fg,dir,
            walkable,
            false,1,-1,1,
            Dialogue(),
            InputState()
        )
    end
end