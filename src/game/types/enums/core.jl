
@enum Direction::UInt8 begin
    DIR_NULL = 0x00
    DIR_UP
    DIR_RIGHT
    DIR_DOWN
    DIR_LEFT
end

const Dir = Direction

@enum Language::UInt8 begin
    LANG_GER = 0x01
    LANG_ENG
end

@enum Weather::UInt8 begin
    W_NORMAL = 0x00
    W_SUNNY
    W_HSUN
    W_RAIN
    W_HRAIN
    W_SAND
    W_HAIL
    W_SNOW
    W_FOG
end