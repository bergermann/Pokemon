

function getChunk(game::GameState,pos::MPos)
    cx = pos.cx-game.ctrl.pos1.cx+game.im.c.r1+1
    cy = pos.cy-game.ctrl.pos1.cy+game.im.c.r1+1

    return game.m.chunkdata[game.m.idxs[cy,cx]]
end

function getCollision(game::GameState,pos::MPos,fg::Bool)::UInt8
    chunk = getChunk(game,pos)

    return chunk.collision[pos.y,pos.x,1+fg]
end

function getCollision(chunk::ChunkData,pos::MPos,fg::Bool)::UInt8
    return chunk.collision[pos.y,pos.x,1+fg]
end

function checkWalkable(game::GameState,pos::MPos,fg::Bool)::Bool
    if abs(game.ctrl.pos1.cx-pos.cx) > game.im.c.r1 ||
            abs(game.ctrl.pos1.cy-pos.cy) > game.im.c.r1
        
        return false
    end

    chunk = getChunk(game,pos)

    for npc in chunk.npcs
        if fg == npc[].fg && (pos == npc[].pos1 || pos == npc[].pos2); return false; end
    end

    for object in chunk.objects
        if fg == object[].fg && pos == object[].pos; return false; end
    end

    for item in chunk.items
        if fg == item[].fg && pos == item[].pos; return false; end
    end

    return getCollision(chunk,pos,fg) in game.ctrl.walkable
end

function checkWalkable(game::GameState,pos::MPos,fg::Bool,col::UInt8,chunk::ChunkData)::Bool
    if abs(game.ctrl.pos1.cx-pos.cx) > game.im.c.r1 ||
            abs(game.ctrl.pos1.cy-pos.cy) > game.im.c.r1
        
        return false
    end

    for npc in chunk.npcs
        if fg == npc[].fg && (pos == npc[].pos1 || pos == npc[].pos2); return false; end
    end

    for object in chunk.objects
        if fg == object[].fg && pos == object[].pos; return false; end
    end

    for item in chunk.items
        if fg == item[].fg && pos == item[].pos; return false; end
    end

    return col in game.ctrl.walkable
end

function setEncounter!(game::GameState,col::UInt8)
    if col==0x06; @info "setting encounter"; end

    game.flags.general[SF_ENCOUNTER] = col==0x06 && rand(UInt8) >= 0x80; return
end

function checkEncounter!(game::GameState)
    if game.flags.general[SF_ENCOUNTER]
        @info "encounter start"
        game.flags.general[SF_ENCOUNTER] = false
        game.ctrl.movea = true; game.ctrl.movet = -1

        initBattleWild!(game)
    end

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
            inputMove!(game,inputs); return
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
    copyto!(game.ctrl.pos_,game.ctrl.pos1); adddir!(game.ctrl.pos_,dir)

    chunk = getChunk(game,game.ctrl.pos_)
    col = getCollision(chunk,game.ctrl.pos_,game.ctrl.fg)
    
    # println(game.ctrl.pos1,", ",game.ctrl.pos_)

    if !checkWalkable(game,game.ctrl.pos_,game.ctrl.fg,col,chunk)
        setSpriteIdx!(game,:mc,1)

        if game.ctrl.dir != dir
            game.ctrl.dir = dir
            
            reverseSpriteW!(game,:mc,dir==DIR_LEFT)

            setSpriteFrame!(game,:mc,1+3*(Int(dir)-1-2*(dir==DIR_LEFT))+1)

            game.ctrl.movet = 3
        end

        if game.ctrl.movec <= 1
            game.ctrl.movec = 1
            game.ctrl.movea = true; game.ctrl.movet = 3
        end

        return
    end

    setEncounter!(game,col)
    
    if col == 0x14
        checkTeleport!(game)
    end
    
    reverseSpriteW!(game,:mc,dir==DIR_LEFT)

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

# replace/combine this with getdir? FIX
function getDirection(inputs::Inputs)::Direction
    if inputs.up.hold
        return DIR_UP
    elseif inputs.down.hold
        return DIR_DOWN
    elseif inputs.left.hold
        return DIR_LEFT
    elseif inputs.right.hold
        return DIR_RIGHT
    end

    return 0
end

function turn!(game::GameState,dir::Direction)
    game.ctrl.dir = dir

    return
end