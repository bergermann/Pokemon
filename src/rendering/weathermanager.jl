
colors = [
    [0.,0.063,0.3,0.6],    # night
    []
]



colors = [
    [0x00,0x10,0x4b,0x99],  # night
    [0xbc,0xa3,0x80,0x40],  # evening
    [0x00,0x10,0x4b,0x40],  # rain
]

function setupWeather(game::GameState)
    game.im.w.frame0 = UInt32(0)
    game.im.w.speed = 1.0
    # game.im.w.noise = rand(Float32,128)

    game.im.w.ulocframe = glGetUniformLocation(game.im.programs[6],"frame")
    game.im.w.ulocframe0 = glGetUniformLocation(game.im.programs[6],"frame0")
    game.im.w.ulocspeed = glGetUniformLocation(game.im.programs[6],"speed")
    game.im.w.ulocoffset = glGetUniformLocation(game.im.programs[6],"screenoffset")
    # game.im.w.ulocnoise = glGetUniformLocation(game.im.programs[6],"noise")
    
    loadArrayTexture!(game,"weather",["rain1.png","rain2.png","rain3.png","rain4.png"],:rain,16,32)
    
    w, h = 16, 32
    
    buffer = Float32[
        0,0,0,0,
        w,0,1,0,
        0,h,0,1,
        w,h,1,1,
    ]

    glBindVertexArray(game.im.w.vao)
    glBindBuffer(GL_ARRAY_BUFFER,game.im.w.vbo)
    checkError("create w 1")

    glVertexAttribPointer(0,2,GL_FLOAT,false,16,ptr(0))
    glVertexAttribPointer(1,2,GL_FLOAT,false,16,ptr(8))

    glEnableVertexAttribArray(0)
    glEnableVertexAttribArray(1)

    glBufferData(GL_ARRAY_BUFFER,sizeof(buffer),buffer,GL_STATIC_DRAW)
    checkError("create w 2")

    glBindVertexArray(0)
    glBindBuffer(GL_ARRAY_BUFFER,0)

    checkError("weather setup")

    return
end

