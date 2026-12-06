
function findTeleport(game::GameState)
    p = game.ctrl.pos_

    for (i,tp) in enumerate(game.m.teleports[1:game.m.teleports.idx])
        if game.ctrl.fg==tp.fg && 0 <= 16*p.cx+p.x - 16*tp.pos.cx-tp.pos.x <= tp.dx &&
                                  0 <= 16*p.cy+p.y - 16*tp.pos.cy-tp.pos.y <= tp.dy

            @info "At teleport $(ID(tp.id))."

            return i
        end
    end

    @warn "No teleport found."

    return 0
end

function checkTeleport!(game::GameState)
    idx = findTeleport(game)
    if idx == 0; return; end

    tp = game.m.teleports[idx]

    lockInput!(game)

    createCC!(game,:scenet,sceneTransition!,(16,8,F(teleport!,(tp,)),F(stateInitMapCtrls!));
        active=true,n=1)

    return
end

function teleport!(game::GameState,tpos::MPos,dir::Direction)
    copyto!(game.ctrl.pos1,tpos)
    copyto!(game.ctrl.pos2,tpos)
    copyto!(game.ctrl.pos_,tpos)
    
    if dir != DIR_NULL
        turn!(game,dir); setSpriteFrame!(game,:mc,1+3*(Int(dir)-1-2*(dir==DIR_LEFT)))
    end
    
    setProjection!(game)
    loadChunksAll!(game); createMapSprites!(game)

    game.flags.general[SF_HEALED] = false
    
    return
end

teleport!(game::GameState,tpos::MPos) = teleport!(game,tpos,DIR_NULL)
teleport!(game::GameState,(tp,)::Tuple{Teleport}) = teleport!(game,tp.tpos,tp.dir)
