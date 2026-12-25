
const pcslots = Base.ImmutableDict([i => Symbol(:slot,i) for i in 1:65]...)



# function getItemsStr(game::GameState,m::MenuBags)
#     if length(game.p.inventory[m.bag]) > 0
#         return *([game.str[1+m.bag][item.id] for item in game.p.inventory[m.bag]].*"\\"...)*
#             game.str[1][6]
#     else
#         return game.str[1][6]
#     end
# end

function statePCOpen!(game::GameState,args::Tuple{})
    game.ctrl.input.move = false
    game.ctrl.input.map = false

    game.ctrl.input.menu.menupc.slot = 0
    game.ctrl.input.menu.menupc.selected = 0
    game.ctrl.input.menu.menupc.team = false
    game.ctrl.input.menu.menupc.item = false
    
    stateCloseMap!(game)

    loadStrings!(game,
        "system_bag",

        "items/items",
        "items/balls",
        "items/machines",
        "items/berries",
        "items/keys",
    )

    loadSpriteSheets!(game,:pcbgs,:pclabels,:pchand,:pcshadow,:pcarrow,:pcslot)
    loadSpriteSheet!(game,joinpath("menupkmn","icons"),"",:icons,32,32,2; maxsprites=6)


    createBackground!(game,:bg,   "backgrounds/pc/background.png",-120,-80,1; active=true)
    createBackground!(game,:data, "backgrounds/pc/data.png",      -120,-78,3; active=true)
    createBackground!(game,:team, "backgrounds/pc/team.png",      -38,-80-160,4; active=true)
    createBackground!(game,:teaml,"backgrounds/pc/team_label.png",-38,-80,2; active=true)

    # s = getSelectedItem(game,m)

    createSprite!(game,:bg1,:pcbgs,1,1,40,20,0,1; active=true)
    createSprite!(game,:bg2,:pcbgs,1,1,40,20,0,1; active=false)

    createSprite!(game,:label1,:pclabels,1,1,40,-52,0,1; active=true)
    createSprite!(game,:label2,:pclabels,1,1,40,-52,0,1; active=true)

    createSprite!(game,:hand,:pchand,    1,1,40,-68,0,3; active=true)
    createSprite!(game,:shadow,:pcshadow,1,1,40,-48,0,2; active=false)

    createSprite!(game,:arrow1,:pcarrow,1,1,-32,-52,0,1; active=true)
    createSprite!(game,:arrow2,:pcarrow,1,1,112,-52,0,1; active=true,wreverse=true)

    createSprite!(game,:slot1,:pcslot,1,1,0,0,0,1; active=false)

    for i in 2:1
        createSprite!(game,pcslots[i],:pcslot,1,1,0,0,0,1; active=true)
    end

    createText!(game,:box1,2,26,-60,2, "Box $(game.ctrl.input.menu.menupc.box)",
        [0xff,0xff,0xff,0xff],[0x39,0x39,0x39,0xff]; active=true,maxchar=8)
    createText!(game,:box2,2,26,-60,2, "",
        [0xff,0xff,0xff,0xff],[0x39,0x39,0x39,0xff]; active=false,maxchar=8)

    createText!(game,:name,2,0,0,2,
        "",[0x00,0x00,0x00,0xff],[0xd6,0xd6,0xce,0xff];
        active=true,hpad=1,maxchar=24)
    createText!(game,:lv,2,0,0,2,
        "",[0x00,0x00,0x00,0xff],[0xd6,0xd6,0xce,0xff];
        active=true,hpad=1,maxchar=24)

    createCC!(game,:boxswitch,animBoxSwitch!,(); n=1)
    createCC!(game,:dropoff,  animDropOff!,  (); n=1)
    createCC!(game,:pickup,   animPickUp!,   (); n=1)
    createCC!(game,:teamdown, animTeamDown!, (); n=1)
    createCC!(game,:teamup,   animTeamUp!,   (); n=1)

    createCallback!(game,:bg,true,animBackgroundPC!,(game.frame,))

    return
end

function statePCCtrls!(game::GameState,args::Tuple{})
    unlockInput!(game)
    game.ctrl.input.menu.pc = true

    return
end

function statePCClose!(game::GameState,args::Tuple{})
    lockInput!(game)
    game.ctrl.input.menu.pc = false

    killCC!(game,:boxswitch)
    killCC!(game,:dropoff)
    killCC!(game,:pickup)
    killCC!(game,:teamdown)
    killCC!(game,:teamup)

    killCallback!(game,:bg)
    
    deleteSpriteSheets!(game,:pcbgs,:pclabels,:pchand,:pcshadow,:pcarrow,:pcslot)
    deleteBackgrounds!(game,:bg,:data,:team,:teaml)

    deleteTextsAll!(game)
    deleteFramesAll!(game)
    
    killSpritesAll!(game)

    stateOpenMap!(game)

    return
end
