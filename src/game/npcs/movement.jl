
function manageStaticNPC!(game::GameState,npc::NPC)
    if npc.pattern <= 1         # none/return
        return
    elseif npc.pattern == 2     # line
        if npc.c1 == npc.parg1
            npc.dir = invdir(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 3     # angle
        if npc.c1 == npc.parg1
            npc.dir = turnright(npc.dir)
        elseif npc.c1 == 2*npc.parg1
            npc.dir = turnleft(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 4     # T
        if npc.c1 == npc.parg1
            npc.dir = turnright(npc.dir)
        elseif npc.c1 == 2*npc.parg1
            npc.dir = turnright(npc.dir)
        elseif npc.c1 == 3*npc.parg1
            npc.dir = turnleft(npc.dir)
        elseif npc.c1 == 4*npc.parg1
            npc.dir = turnleft(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 5     # T cw
        if npc.c1 == npc.parg1
            npc.dir = turnright(npc.dir)
        elseif npc.c1 == 2*npc.parg1
            npc.dir = turnright(npc.dir)
        elseif npc.c1 == 3*npc.parg1
            npc.dir = invdir(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 6     # T ccw
        if npc.c1 == npc.parg1
            npc.dir = turnleft(npc.dir)
        elseif npc.c1 == 2*npc.parg1
            npc.dir = turnleft(npc.dir)
        elseif npc.c1 == 3*npc.parg1
            npc.dir = invdir(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 7    # cw
        if npc.c1 >= npc.parg1
            npc.dir = turnright(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 8    # ccw
        if npc.c1 >= npc.parg1
            npc.dir = turnleft(npc.dir)
            npc.c1 = 0
        end
    elseif npc.pattern == 9    # random
        if npc.c1 >= 30 && rand(UInt8) < npc.parg1
            npc.dir = Direction(rand(1:4))
            npc.c1 = 0
        end
    end
    
    setSpriteFrame!(game,npc.sprite,1+3*(Int(npc.dir)-1-2*(npc.dir==DIR_LEFT)))            
    reverseSpriteW!(game,npc.sprite,npc.dir==DIR_LEFT)

    npc.c1 += 1

    return
end

function manageDynamicNPC!(game::GameState,npc::NPC)
    if npc.c2 == 0
        if npc.pattern == 0     # rand
            m = moveRandomNPC!(npc)
        elseif npc.pattern == 1 # linear
            m = moveLinearNPC!(npc)
        elseif npc.pattern == 2 # angle
            m = moveAngleNPC!(npc)
        elseif npc.pattern == 3 # cw
            m = moveRectangleNPC!(npc,false)
        elseif npc.pattern == 4 # ccw
            m = moveRectangleNPC!(npc,true)
        end

        copyto!(npc.pos_,npc.pos1); adddir!(npc.pos_,npc.dir)

        w = npc.fg==game.ctrl.fg && (npc.pos_==game.ctrl.pos1 || npc.pos_==game.ctrl.pos2)

        if m && !w && checkWalkable(game,npc.pos_,npc.fg)
            copyto!(npc.pos2,npc.pos_)

            # checkChunks!(game,npc) # FIX

            setSpriteFrame!(game,npc.sprite,
                1+3*(Int(npc.dir)-1-2*(npc.dir==DIR_LEFT))+1+sum(npc.pos1[1:2])%2)
            reverseSpriteW!(game,npc.sprite,npc.dir==DIR_LEFT)

            moveSprite!(game,npc.sprite,dirs[npc.dir].x,dirs[npc.dir].y)
        else
            npc.c2 = -1

            setSpriteFrame!(game,npc.sprite,1+3*(Int(npc.dir)-1-2*(npc.dir==DIR_LEFT)))
            reverseSpriteW!(game,npc.sprite,npc.dir==DIR_LEFT)
        end
    else
        moveSprite!(game,npc.sprite,dirs[npc.dir].x,dirs[npc.dir].y)

        if npc.c2 == 8
            copyto!(npc.pos1,npc.pos2); 
    
            setSpriteFrame!(game,npc.sprite,1+3*(Int(npc.dir)-1-2*(npc.dir==DIR_LEFT)))
        end
    end

    npc.c2 += 1
    npc.c2 %= 16

    return
end

function checkChunks!(game::GameState,npc::NPC)
    mchunk = game.ctrl.chunk-npc.chunk .+ (game.im.c.r1+1)

    if !isequal(mchunk,npc.mchunk)
        @. npc.chunk += modc(npc.mpos)
        @. npc.pos2 = npc.mpos

        println("moving npc ",npc.id," from chunk ",mchunk," to ",npc.mchunk)

        idx = findfirst(x->x[].id==npc.id,game.m.chunkdata[game.m.idxs[mchunk]].npcs)
        push!(game.m.chunkdata[game.m.idxs[npc.mchunk]].npcs,
            popat!(game.m.chunkdata[game.m.idxs[mchunk]].npcs,idx))
    end

    return
end

function moveRandomNPC!(npc::NPC)
    if npc.c1 < 32
        npc.c1 += 1; return false
    end

    if rand(UInt8) <= npc.parg1
        npc.dir = Direction(rand(1:4))
    else
        return false
    end

    if rand(Bool); npc.c1 = 0; return false; end

    dx = abs((npc.pos1.x-npc.posh.x)+16*(npc.pos1.cx-npc.posh.cx)+dirs[npc.dir].x)
    dy = abs((npc.pos1.y-npc.posh.y)+16*(npc.pos1.cy-npc.posh.cy)+dirs[npc.dir].y)

    if dx <= npc.parg2 && dy <= npc.parg2
        npc.c1 = 16; return true
    else
        return false
    end
end


function moveLinearNPC!(npc::NPC)
    if npc.dir == DIR_LEFT || npc.dir == DIR_RIGHT
        dr = (npc.pos1.x-npc.posh.x)+16*(npc.pos1.cx-npc.posh.cx)   
    else
        dr = (npc.pos1.y-npc.posh.y)+16*(npc.pos1.cy-npc.posh.cy)
    end

    if dr >= npc.parg1 && (npc.dir == DIR_UP || npc.dir == DIR_RIGHT)
        npc.dir = invdir(npc.dir)
    elseif dr <= -npc.parg2 && (npc.dir == DIR_DOWN || npc.dir == DIR_LEFT)
        npc.dir = invdir(npc.dir)
    end

    return true
end

function moveAngleNPC!(npc::NPC)
    dx = abs((npc.pos1.x-npc.posh.x)+16*(npc.pos1.cx-npc.posh.cx))
    dy = abs((npc.pos1.y-npc.posh.y)+16*(npc.pos1.cy-npc.posh.cy))

    if dx == 0 && dy == 0 && npc.c1 == 3
        npc.dir = turnright(npc.dir)
        npc.c1 = 0
    elseif (dx >= npc.parg1 || dy >= npc.parg2) && iseven(npc.c1)
        npc.dir = invdir(npc.dir)
        npc.c1 += 1
    elseif dx == 0 && dy == 0 && npc.c1 == 1
        npc.dir = turnleft(npc.dir)
        npc.c1 += 1
    end

    return true
end

function moveRectangleNPC!(npc::NPC,ccw::Bool)
    dx = abs((npc.pos1.x-npc.posh.x)+16*(npc.pos1.cx-npc.posh.cx))
    dy = abs((npc.pos1.y-npc.posh.y)+16*(npc.pos1.cy-npc.posh.cy))

    if (dx == 0 && dy == 0 && npc.c1 == 3) ||
            (((dy==npc.parg1 && dx==0) || (dy==0 && dx==npc.parg2)) && iseven(npc.c1)) ||
              (dy==npc.parg1 && dx==npc.parg2) && npc.c1 == 1

        npc.dir = ccw ? turnleft(npc.dir) : turnright(npc.dir)
        npc.c1 += 1; npc.c1 %= 4 
    end
    
    return true
end
