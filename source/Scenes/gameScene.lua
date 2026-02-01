import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/object"
import "CoreLibs/ui"
import "CoreLibs/nineslice"
import "CoreLibs/math"
import "./Entities/Entity"
import "./Entities/MaskPart"

-- Localizing commonly used globals
local pd <const> = playdate
local gfx <const> = playdate.graphics
local vector2D <const> = playdate.geometry.vector2D
class('GameScene').extends()

-- Defining player variables
local centerX, centerY = 200, 120

local pieceTime = 6
local elapsedTime = 0
local isGameRunning;
local logo = gfx.image.new("./Images/Entities/KAYFABE")
local defaultFont = gfx.font.new('./Fonts/Asheville-Sans-14-Light-table-20-20')
local pedallicaFont = gfx.font.new('./Fonts/font-pedallica-fun-16')
local numbersFont = gfx.font.new('./Fonts/Mikodacs-Clock')

pedallicaFont:setTracking(1)
defaultFont:setTracking(1)
numbersFont:setTracking(1)

local parts = json.decodeFile("./Data/Parts.json")
local maskPart = "left eye";
local maskParts = {}
local maskIndex = 1
-- Drawing player image
gfx.setBackgroundColor(playdate.graphics.kColorWhite);

local backgroundImage = gfx.image.new("./Images/Background")
local logoSprite = gfx.sprite.new(logo)
logoSprite:moveBy(200, 120)

assert( backgroundImage )
function createBackground()
    gfx.sprite.setBackgroundDrawingCallback(
        function( x, y, width, height )
            backgroundImage:draw(0, 0)
        end
    )
    logoSprite:add()
end
local currentMaskPart;
local panel = gfx.nineSlice.new("./Images/UI/panel-001", 16, 16, 16, 16)

local gameState = {
    waiting,
    intro,
    gamePlay,
    results
}

local state

function PiecePlaced()
    elapsedTime = 0
    CreateNextPiece()
end

function CreateNextPiece()
    if(maskIndex > #parts) then
        state = gameState.results
        return
    end
    local currentPart = parts[maskIndex]
    maskPart = currentPart.pieceName
    currentMaskPart = MaskPart(50 + math.random() * 350, 50 + math.random() * 100, currentPart)
    table.insert(maskParts, currentMaskPart)
    currentMaskPart:setCallback(PiecePlaced)
    maskIndex += 1
end

local introTime = 0;
function Intro()
    isGameRunning = true
    DrawText("Build your luchador mask", 200, 100, kTextAlignment.center, defaultFont)
    DrawInvertedText("B changes axis", 400, 200, kTextAlignment.right, defaultFont)
    DrawInvertedText("A place piece", 400, 220, kTextAlignment.right, defaultFont)
    introTime += pd.getElapsedTime()
    if (introTime >= 5) then
        introTime = 0
        state = gameState.gamePlay
    end
end

function GameplayLoop()
    if(currentMaskPart == nil) then
        CreateNextPiece()
    end
    -- Draw text
    DrawInvertedText(math.floor(pieceTime - elapsedTime), 0, 0, kTextAlignment.left, numbersFont)
    DrawInvertedText("<<".. maskPart ..">>", 0, 220, kTextAlignment.left, defaultFont)
    DrawInvertedText("B changes axis", 400, 200, kTextAlignment.right, defaultFont)
    DrawInvertedText("A place piece", 400, 220, kTextAlignment.right, defaultFont)
    -- Draw player
    if (isGameRunning) then
        elapsedTime += pd.getElapsedTime()
        if (elapsedTime >= pieceTime) then
            elapsedTime = 0
            if (currentMaskPart) then
                currentMaskPart:placePiece()
            end
        end
    end
end

local showIntroText = true
local timer = 0
function WaitLoop()
    if (showIntroText) then
        DrawInvertedText("Press B to start", (pd.display.getWidth() / 2), 220, kTextAlignment.center, pedallicaFont)
    end
    timer += 1
    if(timer > 20) then
        timer = 0
        showIntroText = not showIntroText
    end
    if (playdate.buttonJustReleased('b')) then
        state = gameState.intro
        logoSprite:remove()
        local face = gfx.sprite.new(gfx.image.new('./Images/Entities/Rostro_sprite_1'))
        face:moveTo(centerX, centerY)
        face:add()
    end
end

local resultsTime = 0
local timeInState = 3
function Results()
    DrawInvertedText("Alright that's good", (pd.display.getWidth() / 2), 0, kTextAlignment.center, pedallicaFont)
    resultsTime += pd.getElapsedTime()
    if (resultsTime >= timeInState) then
        resultsTime = 0
        state = Calculating
    end
end

local maskAccuracy = 0
function CalculateScore()
    local score = 0
    for k, v in pairs(maskParts) do
        score += v:getScore()
    end
    score = (score / (#maskParts)) * 100
    maskAccuracy = score
    maskParts = {}
end

function Calculating()
    DrawInvertedText("Checking your mask...", (pd.display.getWidth() / 2), 0, kTextAlignment.center, pedallicaFont)
    resultsTime += pd.getElapsedTime()
    if (resultsTime >= timeInState) then
        resultsTime = 0
        CalculateScore()
        state = FinalScore
    end
end

function FinalScore()
    DrawInvertedText("Your accuracy is : " .. maskAccuracy .. "%", (pd.display.getWidth() / 2), 0, kTextAlignment.center, pedallicaFont)

    DrawInvertedText("Press B to start again.", pd.display.getWidth() / 2, 220, kTextAlignment.center, pedallicaFont)
    
    if (playdate.buttonJustReleased('b')) then
        playdate.graphics.sprite.removeAll()
        playdate.graphics.clear()
        state = gameState.waiting
        currentMaskPart = nil
        maskIndex = 1
        createBackground()
    end
end

function DrawText(string, positionX, positionY, kTextAlignment, font)
    gfx.setFont(font)
    gfx.drawTextAligned(string, positionX, positionY, kTextAlignment)
end

function DrawInvertedText(string, positionX, positionY, kTextAlignment, font)
    gfx.setFont(font)
    local original_draw_mode = gfx.getImageDrawMode()
    gfx.setImageDrawMode(playdate.graphics.kDrawModeInverted)
    gfx.drawTextAligned(string, positionX, positionY, kTextAlignment)
    gfx.setImageDrawMode(original_draw_mode)
end

gameState.waiting = WaitLoop
gameState.intro = Intro
gameState.gamePlay = GameplayLoop
gameState.results = Results
state = gameState.waiting

function CalculateNextXPLevel(currentLevel)
    return math.ceil((currentLevel / 0.8) ^ 2)
end

-- playdate.update function is required in every project!
function GameScene:update()
    gfx.sprite.update()
    state()
    pd.resetElapsedTime()
end

createBackground()