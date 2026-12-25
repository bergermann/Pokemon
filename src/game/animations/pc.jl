
function animBoxSwitch!(game::GameState,(dir,)::Tuple{Int})
    game.callbacks[:bg].args = (game.frame,)

    moveSpritesX!(game,:pcbgs,   -dir*5)
    moveSpritesX!(game,:pclabels,-dir*5)
    moveTextX!(game,:box1,-dir*5); moveTextX!(game,:box2,-dir*5)
    
    if game.n[:boxswitch].c == 1
        game.ctrl.input.menu.menupc.box = (game.ctrl.input.menu.menupc.box+dir+15)%16+1

        deactivateSprite!(game,:arrow1); deactivateSprite!(game,:arrow2)

        activateSprite!(game,:bg2); moveSpriteX!(game,:bg2,dir*160)
        activateSprite!(game,:label2); moveSpriteX!(game,:label2,dir*160)

        setSpriteIdx!(game,:label2,game.ctrl.input.menu.menupc.box)
        setSpriteIdx!(game,:bg2,game.ctrl.input.menu.menupc.box)

        activateText!(game,:box2)
        setText!(game,:box2,"Box $(game.ctrl.input.menu.menupc.box)")
        moveTextX!(game,:box2,dir*160)
    elseif game.n[:boxswitch].c == 32
        activateSprite!(game,:arrow1); activateSprite!(game,:arrow2)
        
        setSpriteIdx!(game,:bg1,game.ctrl.input.menu.menupc.box)
        moveSpriteX!(game,:bg1,40,true)
        deactivateSprite!(game,:bg2); moveSpriteX!(game,:bg2,40,true)
        
        setSpriteIdx!(game,:label1,game.ctrl.input.menu.menupc.box)
        moveSpriteX!(game,:label1,40,true)
        deactivateSprite!(game,:label2); moveSpriteX!(game,:label2,40,true)

        setText!(game,:box1,"Box $(game.ctrl.input.menu.menupc.box)")
        moveTextX!(game,:box1,26,true)
        deactivateText!(game,:box2)

        game.callbacks[:boxswitch].active = false
        game.n[:boxswitch].c = 1

        unlockInput!(game)

        return
    end

    game.n[:boxswitch].c += 1

    return
end

function animDropOff!(game::GameState,args::Tuple{})
    return
end

function animPickUp!(game::GameState,args::Tuple{})
    return
end

function animTeamDown!(game::GameState,args::Tuple{})
    game.im.b.backgrounds[:team].pos.y = -80-160+8*game.n[:teamdown].c
    # moveSpritesX!(game,:pcbgs,   -dir*5)
    # moveSpritesX!(game,:pclabels,-dir*5)
    # moveTextX!(game,:box1,-dir*5); moveTextX!(game,:box2,-dir*5)
    
    if game.n[:teamdown].c == 1

    elseif game.n[:teamdown].c == 20
        game.ctrl.input.menu.menupc.team = true
        game.ctrl.input.menu.menupc.slot = 1

        moveSpriteL!(game,:hand,4)
        reverseSpriteY!(game,:hand,false)

        game.callbacks[:teamdown].active = false
        game.n[:teamdown].c = 1

        unlockInput!(game)

        return
    end

    game.n[:teamdown].c += 1

    return
end

function animTeamUp!(game::GameState,args::Tuple{})
    game.im.b.backgrounds[:team].pos.y = -80-8*game.n[:teamup].c
    # moveSpritesX!(game,:pcbgs,   -dir*5)
    # moveSpritesX!(game,:pclabels,-dir*5)
    # moveTextX!(game,:box1,-dir*5); moveTextX!(game,:box2,-dir*5)
    
    if game.n[:teamup].c == 1

    elseif game.n[:teamup].c == 20
        game.ctrl.input.menu.menupc.team = false
        game.ctrl.input.menu.menupc.slot = -1

        moveSpriteL!(game,:hand,3)
        reverseSpriteY!(game,:hand,true)

        game.callbacks[:teamup].active = false
        game.n[:teamup].c = 1

        unlockInput!(game)

        return
    end

    game.n[:teamup].c += 1

    return
end

function animBackgroundPC!(game::GameState,(f0,)::Tuple{UInt32})
    game.im.b.backgrounds[:bg].pos.x = Float32(-120-(game.frame+0x01 >> 0x01)%0x10)
    game.im.b.backgrounds[:bg].pos.y = Float32( -96+(game.frame      >> 0x01)%0x10)

    a = game.ctrl.input.menu.menupc.slot == 0
    moveSpriteX!(game,:arrow1,-28-a*div(game.frame-f0,0x05)%0x05,true)
    moveSpriteX!(game,:arrow2,108+a*div(game.frame-f0,0x05)%0x05,true)

    b = game.ctrl.input.menu.menupc.selected == 0
    setSpriteFrame!(game,:hand,b*iseven(div(game.frame-f0,0x20))+1)

    return
end
