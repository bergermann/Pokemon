
# const mbslots = Base.ImmutableDict([i => Symbol(:slot,i) for i in 1:5]...)



# function getItemsStr(game::GameState,m::MenuBags)
#     if length(game.p.inventory[m.bag]) > 0
#         return *([game.str[1+m.bag][item.id] for item in game.p.inventory[m.bag]].*"\\"...)*
#             game.str[1][6]
#     else
#         return game.str[1][6]
#     end
# end

function stateBagsOpen!(game::GameState,args::Tuple{})
    stateCloseMap!(game)

    game.ctrl.input.menu.pc = true

    loadStrings!(game,
        "system_bag",

        "items/items",
        "items/balls",
        "items/machines",
        "items/berries",
        "items/keys",
    )

    loadSpriteSheets!(game,:arrows,:bags,:items,:markers)

    createBackground!(game,:bg,   "backgrounds/pc/background.png",0,0,1; active=true)
    createBackground!(game,:data, "backgrounds/pc/data.png",      0,0,2; active=true)
    createBackground!(game,:team, "backgrounds/pc/team.png",      0,0,3; active=true)
    createBackground!(game,:teaml,"backgrounds/pc/team_label.png",0,0,2; active=true)

    s = getSelectedItem(game,m)

    createSprite!(game,:marker,:markers,1,1,-84+8*m.bag,-51,0,3; active=true)
    createSprite!(game,:bag,:bags,1,m.bag,-50,-14,1,5; active=true)
    createSprite!(game,:left,:arrows,1,4,-90,-64,1,4; active=true)
    createSprite!(game,:right,:arrows,1,2,-22,-64,1,4; active=true)
    createSprite!(game,:ball,:arrows,1,5,-104,-64,1,3; active=true)
    createSprite!(game,:up,:arrows,1,1,54,-66,1,3)
    createSprite!(game,:down,:arrows,1,3,54,66,1,3)
    createSprite!(game,:cursor,:cursors,1,1,-4,-71+16*m.cursor[m.bag],0,3; active=true)
    createSprite!(game,:item,:items,itemIdx(s),1,-100,4,1,3; active=true)

    if m.select[m.bag]-m.cursor[m.bag] <= 0
        deactivateSprite!(game,:up)
    else
        activateSprite!(game,:up)
    end

    if (length(game.p.inventory[m.bag])-(m.select[m.bag]-m.cursor[m.bag])) < 8
        deactivateSprite!(game,:down)
    else
        activateSprite!(game,:down)
    end

    drawSlots!(game,m)
    createText!(game,:items,2,0,-63+16*(m.cursor[m.bag]-m.select[m.bag]),2,
        getItemsStr(game,m),[0x00,0x00,0x00,0xff],[0xd6,0xd6,0xce,0xff];
        active=true,hpad=1,maxchar=12*150)
    createText!(game,:amounts,2,90,-63+16*(m.cursor[m.bag]-m.select[m.bag]),2,
        getAmountsStr(game,m),[0x00,0x00,0x00,0xff],[0xd6,0xd6,0xce,0xff];
        active=true,hpad=1,maxchar=4*150)
    createText!(game,:info,2,-117,25,4,
        game.str[1+5+m.bag][isnothing(s) ? lastindex(game.str[1+5+m.bag]) : s],
        [0x00,0x00,0x00,0xff],[0xd6,0xd6,0xce,0xff]; active=true)

    createCC!(game,:bagswitch,animBagSwitch!,(m,0); n=1)
    createCallback!(game,:arrows,true,animArrowsMenu!,())

    return
end

function stateBagsCtrls!(game::GameState,args::Tuple{})
    unlockInput!(game)
    game.ctrl.input.menu.bags = true

    return
end

function stateBagsClose!(game::GameState,args::Tuple{})
    lockInput!(game)
    game.ctrl.input.menu.bags = false

    killCallback!(game,:arrows)
    killCC!(game,:bagswitch)
    
    deleteSpriteSheets!(game,:arrows,:bags,:items,:markers)
    deleteBackgrounds!(game,:bag1,:bag2,:bag3)

    deleteTextsAll!(game)
    deleteFramesAll!(game)
    
    killSpritesAll!(game)

    if game.battle.active
        stateOpenBattle!(game)

        if game.battle.state.pkmn1.command isa CommandChoose
            stateInitBattleChoice!(game,())
        end
    else
        stateOpenMap!(game)
        stateMenuMainOpen!(game,())
    end

    return
end
