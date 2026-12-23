# __precompile__(true)

module Pokemon

using ModernGL, GLFW

# using TickTock
using StatsBase, Images, Serialization, DelimitedFiles, FileIO



include("types.jl")
include("game/types/types1.jl")
include("rendering/types/types.jl")
include("input/types/controls.jl")
include("game/types/types2.jl")

include("core.jl")
include("rendering/rendering.jl")
include("spritesheets.jl")
# include("audio/audio.jl")
include("input/input.jl")
include("game/game.jl")

# @time foreach(names(@__MODULE__, all=true)) do s
#     @eval export $s
# end

# const PATH = pkgdir(Pokemon)

function init(pos::MPos,dir::Direction,renderdistance::Int,windowscale::Int)
    inputs, keymap = setupInputs(km); global keymap

    @time game = setupGame(pos,dir,renderdistance,windowscale); @time Base.GC.gc()

    GC.enable(false)
    GC.@preserve game sceneTransition!

    return game, inputs
end

function run!(game::GameState,inputs::Inputs)
    render(game)

    t0 = time(); t1 = 0.; pause = false; fps = 60.

    while !GLFW.WindowShouldClose(game.im.window)
        t2 = time()-t0
        
        if 60.0*t2 >= game.frame
            if inputs.pause.press
                pause ? println("unpausing") : println("pausing")
                
                pause = !pause
                inputs.pause.press = false
                resetInputs!(inputs)
            end
            
            if !pause || inputs.next.press# || inputs.next.hold
                game.frame += 0x01
        
                # @time updateGame!(game,inputs)
                updateGame!(game,inputs)
            end
        end

        if t2-t1 >= 1/fps
            t1 = t2
            render(game)
        end
    end

    return
end

function main(; pos::MPos=MPos(5,5,1,1),dir::Direction=DIR_DOWN,
        renderdistance::Int=2,windowscale::Int=4)
    
    global game, inputs = init(pos,dir,renderdistance,windowscale)

    # game.im.l.colorw = colors[3]
    game.im.l.colors = [1.0,1.0,1.0,1.0]

    setInventoryTest!(game.p.inventory)
    
    addPokemon!(game,Pkmn(game,0x0001,0x0f))
    addPokemon!(game,Pkmn(game,0x0002,0x02))
    addPokemon!(game,Pkmn(game,0x0003,0x60))
    addPokemon!(game,Pkmn(game,0x0004,0x08))
    addPokemon!(game,Pkmn(game,0x0005,0x13))

    sort!(game.p.pokemon[1].attacks; by=a->a.id)

    game.p.dex[1:5,2] .= true
    game.p.dex[1:15,1] .= true
    game.p.dex[19,1] = true

    # initBattleTrainer!(game)
    # levelup!(game.battle.state.trainer1.pokemon[1],10,game)

    # game.im.w.weather = W_RAIN

    lockInput!(game)
    
    createCC!(game,:scenet,sceneTransition!,
        (16,8,F(statePCOpen!),F(statePCCtrls!)); active=true,n=1)
    
    try
        render(game)

        run!(game,inputs)
    catch e
        throw(e)
    finally
        GLFW.DestroyWindow(game.im.window)
    end

    return game
end
end



# Pokemon.main()
