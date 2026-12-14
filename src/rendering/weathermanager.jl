
const colors = [
    [0.00,0.063,0.30,0.60],    # night
    [0.75,0.064,0.50,0.25],    # evening
    [0.00,0.063,0.30,0.30],    # rain
]



# colors = [
#     [0x00,0x10,0x4b,0x99],  # night
#     [0xbc,0xa3,0x80,0x40],  # evening
#     [0x00,0x10,0x4b,0x40],  # rain
# ]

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
        -w/2, -h/2,  0.0, 1.0,
        -w/2,  h/2,  0.0, 0.0,
         w/2,  h/2,  1.0, 0.0,

        -w/2, -h/2,  0.0, 1.0,
         w/2,  h/2,  1.0, 0.0,
         w/2, -h/2,  1.0, 1.0,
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

