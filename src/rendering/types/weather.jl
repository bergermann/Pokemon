
mutable struct WeatherEffects
    vao::UInt32
    vbo::UInt32

    tex::UInt32

    weather::Weather

    frame0::UInt32
    speed::Float32
    noise::Vector{Float64}

    ulocframe::Int32
    ulocframe0::Int32
    ulocspeed::Int32
    ulocoffset::Int32
    ulocnoise::Int32

    function WeatherEffects()
        vao = UInt32[0]; glGenVertexArrays(1,pointer(vao))
        vbo = UInt32[0]; glGenBuffers(1,pointer(vbo))
        tex = UInt32[0]; glGenTextures(1,pointer(tex))
       
        new(
            vao[1],vbo[1],tex[1],
            W_NORMAL,
            0,1.,Float64[],
            0,0,0,0,0
        )
    end
end