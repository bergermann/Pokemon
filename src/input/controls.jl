
function findNPC(chunk::ChunkData,pos::MPos,fg::Bool)::Tuple{Bool,Ref{NPC}}
    for npc in chunk.npcs
        if npc[].fg == fg && npc[].pos2 == pos
            return true, npc
        end
    end

    return false, Ref{NPC}()
end

function findSign(chunk::ChunkData,pos::MPos,fg::Bool)::Vector{String}
    for sign in chunk.signs
        if sign[].fg == fg && sign[].pos == pos
            return sign[].str
        end
    end

    return ["No sign found."]
end

function findEvent(game::GameState)::Event
    p = game.ctrl.pos_

    for ev in game.m.events[1:game.m.events.idx]
        if ev.fg==game.ctrl.fg && 0 <= 16*p.cx+p.x - 16*ev.pos.cx-ev.pos.px <= ev.dx &&
                                  0 <= 16*p.cy+p.y - 16*ev.pos.cy-ev.pos.py <= ev.dy

            @info "At event $(ev.id)."

            return ev
        end
    end

    @info "No event found."

    return E0
end

function mapAction!(game::GameState)
    copyto!(game.ctrl.pos_,game.ctrl.pos1); adddir!(game.ctrl.pos_,game.ctrl.dir)

    chunk = getChunk(game,game.ctrl.pos_)

    b, npc = findNPC(chunk,game.ctrl.pos_,game.ctrl.fg)

    if b
        # FIX properly handle npc direction update and interaction while moving?
        dir = invdir(game.ctrl.dir)
        setSpriteFrame!(game,npc[].sprite,1+3*(Int(dir)-1-2*(dir==DIR_LEFT)))            
        reverseSpriteW!(game,npc[].sprite,dir==DIR_LEFT)

        if npc[].event != Symbol() && evalFlagSet(game,events[npc[].event][1])
            setupEvent!(game,npc[].event)
        else
            stateSetDialogue!(game,npc[].str)
        end

        return
    end

    col = getCollision(chunk,game.ctrl.pos_,game.ctrl.fg)

    if col == 0x15
        stateSetDialogue!(game,findSign(chunk,game.ctrl.pos_,game.ctrl.fg))

        return
    end

    evalEvent(game,findEvent(game))

    return
end




