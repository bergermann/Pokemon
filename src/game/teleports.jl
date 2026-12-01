
function findTeleport(game::GameState)
    p = game.ctrl.pos_

    for (i,tp) in enumerate(game.m.teleports[1:game.m.teleports.idx])
        tp_ = tp.tpos

        if game.ctrl.fg==tp.fg &&
                16*tp_.cx+tp_.x <= 16*p.cx+p.x <= 16*tp_.cx+tp_.x+tp.dx &&
                16*tp_.cy+tp_.y <= 16*p.cy+p.y <= 16*tp_.cy+tp_.y+tp.dy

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

    display(tp)

    lockInput!(game)

    createCC!(game,:scenet,sceneTransition!,(16,8,
        F(teleport!,(tp,)),F(stateInitMapCtrls!)); active=true,n=1)

    return
end

function teleport!(game::GameState,tpos::MPos,dir::Int)
    copyto!(game.ctrl.pos1,tpos)
    copyto!(game.ctrl.pos2,game.ctrl.pos1)
    
    turn!(game,dir)
    
    setProjection!(game)
    loadChunksAll!(game); createMapSprites!(game)
    setSpriteFrame!(game,:mc,1+3*(dir-1-2*(dir == 4)))

    game.flags.general[0xc8] = false
    
    return
end

teleport!(game::GameState,tpos::MPos) = teleport!(game,tpos,game.ctrl.dir)

teleport!(game::GameState,(tp,)::Tuple{Teleport}) = teleport!(game,tp.pos)