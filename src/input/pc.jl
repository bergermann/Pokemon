
function inputPC!(game::GameState,inputs::Inputs)
    m = game.ctrl.input.menu.menupc

    if inputs.A.press
        if m.team
            return
        end

        if m.cursor == -1
            lockInput!(game)
            activateCallback!(game,:dropdown); return
        elseif m.cursor == 0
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
            lockInput!(game)
            
            activateCallback!(game,:dropup); return
        end

        if m.selected == 0
            lockInput!(game)
            game.ctrl.input.menu.pc = false

            createCC!(game,:scenet,sceneTransition!,(16,8,
                F(statePCClose!),F0); active=true,n=1)

            return
        end

        activateCallback!(game,:dropoff)

        return
    elseif inputs.down.press
        if m.team


            return
        end

        if m.cursor == -1
            m.cursor = 0
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor == 0
            m.cursor = 3
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor > 24
            m.cursor -= 24
            moveSprite!(game,:cursor,0,0,true)
        else
            m.cursor += 6
            moveSprite!(game,:cursor,0,0,true)
        end

        p = 0

        setText!(game,:name,)
        setSpriteIdx!(game,:pkmn,)
    elseif inputs.up.press
        if m.team


            return
        end

        if m.cursor == -1
            m.cursor = 25
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor == 0
            m.cursor = -1
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor < 7
            m.cursor = 0
            moveSprite!(game,:cursor,0,0,true)
        else
            m.cursor -= 6
            moveSprite!(game,:cursor,0,0,true)
        end

        p = 0

        setText!(game,:name,)
        setSpriteIdx!(game,:pkmn,)
    elseif inputs.left.press
        if m.team


            return
        end

        if m.cursor == -1
            return
        elseif m.cursor == 0
            lockInput!(game)
            activateCallback!(game,:boxswitch)
            game.callbacks[:boxswitch].args = (-1,)

            return
        elseif m.cursor%6 == 1
            m.cursor += 5
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor%6 == 0
            m.cursor += 5
            moveSprite!(game,:cursor,0,0,true)
        end

        p = 0

        setText!(game,:name,)
        setSpriteIdx!(game,:pkmn,)        
    elseif inputs.right.press
        if m.team


            return
        end

        if m.cursor == -1
            return
        elseif m.cursor == 0
            lockInput!(game)
            activateCallback!(game,:boxswitch)
            game.callbacks[:boxswitch].args = (-1,)

            return
        elseif m.cursor%6 == 1
            m.cursor += 5
            moveSprite!(game,:cursor,0,0,true)
        elseif m.cursor%6 == 0
            m.cursor += 5
            moveSprite!(game,:cursor,0,0,true)
        end

        p = 0

        setText!(game,:name,)
        setSpriteIdx!(game,:pkmn,)
    end

    return
end

function pokemonAction!(game::GameState)

    return
end
