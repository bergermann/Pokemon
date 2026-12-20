
include("flags.jl")
include("battle/battle.jl")
include("statetransitions/general.jl")
include("inventory/inventory.jl")
include("pokemons/pokemons.jl")
include("npcs/npcs.jl")
include("objects.jl")
include("teleports.jl")
include("events/events.jl")
include("animations/animations.jl")




function setupGame(pos::MPos,dir::Direction,renderdistance::Int=2,windowscale::Int=4;
        maxtextures::Int=64)

    game = GameState(
        0,
        PlayerData("Void",2),
        Im(windowscale,renderdistance,maxtextures),
        Controls(pos,1,false,dir),
        MapData(renderdistance),
        [],
        PkmnData(),

        ArrayList(Counter,128),
        ArrayList(Callback,128),

        true,
        Battle(),
        false,

        Flags(),
        Events(),

        Options()
    )

    setupBackgrounds(game)
    setupChunks(game)
    setupWeather(game)
    setupFrames(game)
    setupFonts(game)
    setupSprites(game)

    game.im.l.uloccolorw = glGetUniformLocation(game.im.programs[:post],pointer("colorw"))
    game.im.l.uloccolors = glGetUniformLocation(game.im.programs[:post],pointer("colors"))
    game.im.l.ulocslider = glGetUniformLocation(game.im.programs[:post],pointer("slider"))

    loadSpriteSheet!(game,"cursors.png",:cursors,6,10,3; maxsprites=8)

    stateInitMap!(game)
    stateInitMapCtrls!(game,())

    return game
end

function updateGame!(game::GameState,inputs::Inputs)
    # println(inputs.down)
    inputManager!(game,inputs)

    if game.events.active; playEventQueue!(game); end

    if game.overworld
        # arrange sprites here FIX
        if game.ctrl.movea; moveMain!(game); end
        if !game.ctrl.input.npclock; manageNPCs!(game); end
    end

    for i in 1:game.callbacks.idx
        if game.callbacks[i].active
            evalCallback(game,game.callbacks[i])
        end
    end

    return
end