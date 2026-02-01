import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

import "Scenes/gameScene"

local pd <const> = playdate
local gfx <const> = playdate.graphics

local currentScene = GameScene()

function pd.update()
	pd.timer.updateTimers()
    currentScene:update()
end
