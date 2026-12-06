
mutable struct WeatherEffects
    vao::UInt32
    vbo::UInt32

    tex::UInt32

    weather::Weather
    frame0::UInt32
    speed::Float32
    noise::Vector{Float64}

    active::Bool

    ulocframe::Int32
    ulocframe0::Int32
    ulocspeed::Int32
    ulocscreenoffset::Int32
    ulocnoise::Int32

    function WeatherEffects()
        
    end
end