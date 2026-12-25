
function inputPC!(game::GameState,inputs::Inputs)
    m = game.ctrl.input.menu.menupc

    if inputs.A.press
        if m.team
            return
        end

        if m.slot == -1
            lockInput!(game); activateCallback!(game,:teamdown); return
        elseif m.slot == 0
            return
        end

        s = getSelectedPkmn(game)

        if isnothing(s)
            return
        end

        # setSpriteFrame!(game,:hand,2)

        activateCallback!(game,:pickup)
        
        return
    elseif inputs.B.press
        if m.team && m.selected == 0
            lockInput!(game); activateCallback!(game,:teamup); return
        end

        if m.selected == 0
            lockInput!(game)
            game.ctrl.input.menu.pc = false

            createCC!(game,:scenet,sceneTransition!,(16,8,F(statePCClose!),F0);
                active=true,n=1)

            return
        end

        activateCallback!(game,:dropoff)

        return
    elseif inputs.down.press
        if m.team
            m.slot = m.slot%6+1
        else
            if m.slot == -1
                m.slot = 0; reverseSpriteY!(game,:hand,false)
            elseif m.slot == 0
                m.slot = 3
            elseif m.slot > 24
                m.slot -= 24
            else
                m.slot += 6
            end
        end
    elseif inputs.up.press
        if m.team
            m.slot = (m.slot+4)%6+1
        else
            if m.slot == -1
                m.slot = 25; reverseSpriteY!(game,:hand,false)
            elseif m.slot == 0
                m.slot = -1; reverseSpriteY!(game,:hand,true)
            elseif m.slot < 7
                m.slot = 0
            else
                m.slot -= 6
            end
        end
    elseif inputs.left.press
        if m.team
            m.slot = m.slot == 1 ? 2 : 1
        else
            if m.slot == -1
                return
            elseif m.slot == 0
                lockInput!(game)
                activateCallback!(game,:boxswitch)
                game.callbacks[:boxswitch].args = (-1,)

                return
            elseif m.slot%6 == 1
                m.slot += 5
            else
                m.slot -= 1
            end
        end 
    elseif inputs.right.press
        if m.team
            m.slot = m.slot == 1 ? 2 : 1
        else
            if m.slot == -1
                return
            elseif m.slot == 0
                lockInput!(game)
                activateCallback!(game,:boxswitch)
                game.callbacks[:boxswitch].args = (+1,)

                return
            elseif m.slot%6 == 0
                m.slot -= 5
            else
                m.slot += 1
            end
        end
    end
    
    # p = 0

    # setText!(game,:name,)
    # setSpriteIdx!(game,:pkmn,)
    
    activateSprite!(game,:shadow,m.slot>0 && !m.team)

    if m.team
        if m.slot == 1
            moveSprite!(game,:hand,-16,-28,true)
        else
            moveSprite!(game,:hand,32,-122+24*m.slot,true)
        end
    else
        if m.slot == -1
            moveSprite!(game,:hand,-20,-64,true)
        elseif m.slot == 0
            moveSprite!(game,:hand,40,-68,true)
        else
            x = -20+24*((m.slot-1)%6)
            y = -48+24*div(m.slot-1,6)
            moveSprite!(game,:hand,  x,y,   true)
            moveSprite!(game,:shadow,x,y+20,true)
        end
    end

    return
end

function pokemonAction!(game::GameState)

    return
end
