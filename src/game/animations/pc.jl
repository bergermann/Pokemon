
function animBoxSwitch!(game::GameState,args::Tuple{})
    return
end

function animDropOff!(game::GameState,args::Tuple{})
    return
end

function animPickUp!(game::GameState,args::Tuple{})
    return
end

function animTeamDown!(game::GameState,args::Tuple{})
    return
end

function animTeamUp!(game::GameState,args::Tuple{})
    return
end

function animBackgroundPC!(game::GameState,(f0)::Tuple{UInt32})
    game.im.b.backgrounds[:bg].pos.x = -Float32((game.frame+0x01 >> 1)%0x10)
    game.im.b.backgrounds[:bg].pos.y = -Float32((game.frame      >> 1)%0x10)

    moveSpriteY!

    return
end