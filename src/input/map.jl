

function getChunk(game::GameState,pos::MPos)
    cx = pos.cx-game.ctrl.pos1.cx+game.im.c.r1+1
    cy = pos.cy-game.ctrl.pos1.cy+game.im.c.r1+1

    return game.m.chunkdata[game.m.idxs[cx,cy]]
end

function getCollision(game::GameState,pos::MPos,fg::Bool)::UInt8
    chunk = getChunk(game,pos)

    return chunk.collision[pos.x,pos.y,1+fg]
end

function checkWalkable(game::GameState,pos::MPos,fg::Bool,col::UInt8)::Bool
    if !(1 <= pos.cx <= game.im.c.r2) || !(1 <= pos.cy <= game.im.c.r2)
        return false
    end

    chunk = getChunk(game,pos)

    for npc in chunk.npcs
        return !(fg == npc[].fg && (pos == npc[].pos1 || pos == npc[].pos2))
    end

    for object in chunk.objects
        return !(fg == object[].fg && pos == object[].pos)
    end

    for item in chunk.items
        return !(fg == item[].fg && pos == item[].pos)
    end

    return col in game.ctrl.walkable
end

checkWalkable(game::GameState,pos::MPos,fg::Bool) = 
    checkWalkable(game,l,getCollision(game,pos,fg))

function checkEncounter!(game::GameState)
    if !(getCollision(game,game.ctrl.pos_,game.ctrl.fg)==0x06) || rand(UInt8) < 0x80
        return
    end

    game.ctrl.movea = true; game.ctrl.movet = -1

    initBattleWild!(game)

    return
end

function moveMain!(game::GameState)
    type = game.ctrl.movet

    if type == -1
        moveStop!(game)
    elseif type == 0
        moveTurn!(game)
    elseif type == 1
        moveWalk!(game)
    elseif type == 2
        moveRun!(game)
    elseif type == 3
        moveWalkWall!(game)
    end

    return
end

function setMovement!(game::GameState,type::Int,length::Int,active::Bool)
    game.ctrl.movea = active
    game.ctrl.movet = type
    game.ctrl.movel = length

    return
end

function setMovement!(game::GameState,type::Int,length::Int)
    game.ctrl.movet = type
    game.ctrl.movel = length

    return
end


function inputMap!(game::GameState,inputs::Inputs)
    if game.ctrl.input.move
        if !(inputs.up.hold || inputs.down.hold || inputs.left.hold || inputs.right.hold)
            if game.ctrl.movec != 1
                setSpriteIdx!(game,:mc,1)
                game.ctrl.movea = true; game.ctrl.movet = -1
            end
        else
            inputMove!(game,inputs)

            return
        end

        if inputs.start.press
            stateMenuMainOpen!(game,())
        elseif inputs.A.press
            mapAction!(game)
        end
    end

    return
end

function inputMove!(game::GameState,inputs::Inputs)
    dir = getDirection(inputs)
    copyto!(game.ctrl.pos_,game.ctrl.pos1)
    add!(game.ctrl.pos_,dirs[dir]); modc!(game.ctrl.pos_)

    col = getCollision(game,game.ctrl.pos_,game.ctrl.fg)

    println(col)

    if !checkWalkable(game,game.ctrl.pos_,game.ctrl.fg,col)
        setSpriteIdx!(game,:mc,1)

        if game.ctrl.dir != dir
            game.ctrl.dir = dir
            
            reverseSpriteW!(game,:mc,dir==4)

            setSpriteFrame!(game,:mc,1+3*(dir-1-2*(dir==4))+1)

            game.ctrl.movet = 3
        end

        if game.ctrl.movec <= 1
            game.ctrl.movec = 1
            game.ctrl.movea = true; game.ctrl.movet = 3
        end

        return
    end

    if col == 0x14
        checkTeleport!(game)
    end
    
    reverseSpriteW!(game,:mc,dir==4)

    game.ctrl.movec = 1

    game.ctrl.movea = true
    game.ctrl.input.move = false

    if !inputs.B.hold
        if game.ctrl.dir == dir
            game.ctrl.movet = 1
        else
            game.ctrl.dir = dir
            game.ctrl.movet = 0
        end
    else
        setSpriteIdx!(game,:mc,2)
        game.ctrl.dir = dir
        game.ctrl.movet = 2
    end

    return
end

function getDirection(inputs::Inputs)
    if inputs.up.hold
        return 1
    elseif inputs.down.hold
        return 3
    elseif inputs.right.hold
        return 2
    elseif inputs.left.hold
        return 4
    end

    return 0
end

function turn!(game::GameState,dir::Int)
    game.ctrl.dir = dir

    return
end