
# const trans1 = trans(Float32, 0, 1/240,0)
# const trans2 = trans(Float32, 0,-1/240,0)
# const trans3 = trans(Float32, 1/240,0,0)
# const trans4 = trans(Float32,-1/240,0,0)

function setProjection!(game::GameState)
    game.im.c.projection1[1,4] = -game.ctrl.pos1.x
    game.im.c.projection1[2,4] = -game.ctrl.pos1.y

    return
end

function moveScreen!(game::GameState,dir::Direction,n::Int)
    if dir == DIR_UP
        game.im.c.projection1[2,4] += Float32(n/16)
        moveSprites!(game,:npcs_all,dirs[DIR_DOWN],n)
        moveSprites!(game,:objects,dirs[DIR_DOWN],n)
        game.im.w.offset[2] += n
    elseif dir == DIR_DOWN
        game.im.c.projection1[2,4] -= Float32(n/16)
        moveSprites!(game,:npcs_all,dirs[DIR_UP],n)
        moveSprites!(game,:objects,dirs[DIR_UP],n)
        game.im.w.offset[2] -= n
    elseif dir == DIR_LEFT
        game.im.c.projection1[1,4] += Float32(n/16)
        moveSprites!(game,:npcs_all,dirs[DIR_RIGHT],n)
        moveSprites!(game,:objects,dirs[DIR_RIGHT],n)
        game.im.w.offset[1] += n
    elseif dir == DIR_RIGHT
        game.im.c.projection1[1,4] -= Float32(n/16)
        moveSprites!(game,:npcs_all,dirs[DIR_LEFT],n)
        moveSprites!(game,:objects,dirs[DIR_LEFT],n)
        game.im.w.offset[1] -= n
    end

    @. game.im.w.offset %= Int32(16) 

    return
end

function checkChunks!(game::GameState,dir::Direction)
    r1 = Int(game.im.c.r1)
    r2 = game.im.c.r2
    cx = game.ctrl.pos1.cx
    cy = game.ctrl.pos1.cy

    if dir == DIR_UP && game.ctrl.pos1.y == 16
        game.im.c.projection1[2,4] -= 16

        shifty!(game.m.idxs,false)
        shifty!(game.m.didxs,!false)
        loadChunks!(game,game.m.idxs[1,:],cx-r1:cx+r1,fill(cy-r1,r2))
    elseif dir == DIR_DOWN && game.ctrl.pos1.y == 1
        game.im.c.projection1[2,4] += 16

        shifty!(game.m.idxs,true)
        shifty!(game.m.didxs,!true)
        loadChunks!(game,game.m.idxs[end,:],cx-r1:cx+r1,fill(cy+r1,r2))
    elseif dir == DIR_LEFT && game.ctrl.pos1.x == 16
        game.im.c.projection1[1,4] -= 16

        shiftx!(game.m.idxs,true)
        shiftx!(game.m.didxs,!true)
        loadChunks!(game,game.m.idxs[:,1],fill(cx-r1,r2),cy-r1:cy+r1)
    elseif dir == DIR_RIGHT && game.ctrl.pos1.x == 1
        game.im.c.projection1[1,4] += 16

        shiftx!(game.m.idxs,false)
        shiftx!(game.m.didxs,!false)
        loadChunks!(game,game.m.idxs[:,end],fill(cx+r1,r2),cy-r1:cy+r1)
    end

    return
end

function shiftx!(m::AbstractMatrix,rev::Bool=false)
    if rev
        c = copy(m[:,end])
        @views m[:,2:end] = m[:,1:end-1]
        @views m[:,1] = c
    else
        c = copy(m[:,1])
        @views m[:,1:end-1] = m[:,2:end]
        @views m[:,end] = c
    end

    return
end

function shifty!(m::AbstractMatrix,rev::Bool=false)
    if rev
        c = copy(m[1,:])
        @views m[1:end-1,:] = m[2:end,:]
        @views m[end,:] = c
    else
        c = copy(m[end,:])
        @views m[2:end,:] = m[1:end-1,:]
        @views m[1,:] = c
    end

    return
end