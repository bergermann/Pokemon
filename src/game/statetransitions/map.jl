


function stateInitMapCtrls!(game::GameState,args::Tuple)
    unlockInput!(game)

    game.ctrl.input.map = true; game.ctrl.input.move = true

    return
end

function stateInitMap!(game::GameState)
    setProjection!(game)
    loadChunksAll!(game)

    stateOpenMap!(game)

    return
end

function stateOpenMap!(game::GameState)
    game.overworld = true

    createCallback!(game,:hit,manageTrainerHit1!,())
    createCC!(game,:hit,manageTrainerHit1!,())

    loadStringsMap!(game; reset=true)
    
    createBackground!(game,:textbox,"textboxes/green.png",-120,32,6; active=false)

    loadArrayTexture!(game,"tilesets",tilesets,:tiles,16,16)
    loadSpriteSheets!(game,:mc1,:npcs_all,:objects)

    createFrame!(game,:menu,7,18,48,-80,6; active=false)

    createText!(game,:menu,4,63,-64,6,game.str[2][1],
        [0x63,0x63,0x63,0xff],[0xd6,0xd6,0xce,0xff]; active=false,hpad=3)
    createText!(game,:dialogue,2,-106,40,6,"",
        [0x63,0x63,0x63,0xff],[0xd6,0xd6,0xce,0xff]; maxchar=128,active=false)

    createSprite!(game,:cursor,:cursors,1,3,59,-56+game.ctrl.input.menu.select*16,0,6;
        active=false)
    createSprite!(game,:mc,:mc1,
        1,1+3*(Int(game.ctrl.dir)-1-2*(game.ctrl.dir==DIR_LEFT)),0,-8,10,3;
        wreverse=game.ctrl.dir==4,active=true)

    createMapSprites!(game)

    return
end



function createNPCSprites!(game::GameState)
    for npc in game.m.npcs
        createNPCSprite!(game,npc)
    end

    return
end

function createNPCSprite!(game::GameState,npc::NPC)
    x = 16*(16*(npc.pos1.cx-game.ctrl.pos1.cx)+(npc.pos1.x-game.ctrl.pos1.x))+
        dirs[npc.dir].x*npc.c2
    y = 16*(16*(npc.pos1.cy-game.ctrl.pos1.cy)+(npc.pos1.y-game.ctrl.pos1.y))+
        dirs[npc.dir].y*npc.c2-8

    f = 1+3*(Int(npc.dir)-1-2*(npc.dir==DIR_LEFT))+(1+sum(npc.pos1)%2)*(0<npc.c2<=8)
    
    createSprite!(game,npc.sprite,:npcs_all,npc.spriteid,f,x,y,10,3;
        wreverse=npc.dir==4,active=true)

    return
end



function createObjectSprites!(game::GameState)
    for object in game.m.objects
        createObjectSprite!(game,object)
    end
end

function createObjectSprite!(game::GameState,object::Object)
    createSprite!(game,object.sprite,:objects,1,9+4*(object.type-1),
        16*(16*(object.pos[4]-game.ctrl.pos1[4])+(object.pos[2]-game.ctrl.pos1[2])),
        16*(16*(object.pos[3]-game.ctrl.pos1[3])+(object.pos[1]-game.ctrl.pos1[1])),
        10,3; active=true)

    return
end



function createItemSprites!(game::GameState)
    for item in game.m.items
        createItemSprite!(game,item)
    end
end

function createItemSprite!(game::GameState,item::MapItem)
    createSprite!(game,item.sprite,:objects,1,1,
        16*(16*(item.pos[4]-game.ctrl.pos[4])+(item.pos[2]-game.ctrl.pos1[2])),
        16*(16*(item.pos[3]-game.ctrl.pos[3])+(item.pos[1]-game.ctrl.pos1[1])),
        10,3; active=true)

    return
end



function createMapSprites!(game::GameState)
    createNPCSprites!(game)
    createObjectSprites!(game)
    createItemSprites!(game)

    return
end

function createChunkSprites!(game::GameState,target::Int8)
    for npc in game.m.chunkdata[target].npcs
        createNPCSprite!(game,npc[])
    end
    
    for object in game.m.chunkdata[target].objects
        createObjectSprite!(game,object[])
    end

    for item in game.m.chunkdata[target].items
        createItemSprite!(game,item[])
    end

    return
end



function stateCloseMap!(game::GameState)
    killCallback!(game,:hit)

    deleteArrayTexture!(game,:tiles)
    deleteSpriteSheets!(game,:mc1,:npcs_all,:objects)
    deleteBackground!(game,:textbox)
    deleteFrame!(game,:menu)
    deleteText!(game,:menu)

    killSprites!(game,:cursors)
    
    game.overworld = false

    return
end
