class("MaskPart").extends(Entity)
local gfx <const> = playdate.graphics

local pd <const> = playdate
local vector2D <const> = playdate.geometry.vector2D
local point <const> = playdate.geometry.point

function MaskPart:init(x, y, maskPart)
	MaskPart.super.init(self)
	self:setImage(gfx.image.new("./Images/Entities/"..maskPart.spriteName))
	self:moveTo(x, y)
    self.position = vector2D.new(x,y)
    self.axisMovementX = true
    self.shouldUpdate = true
    self.target = vector2D.new(maskPart.posX, maskPart.posY) 
    self:add()
end

function MaskPart:getScore()
    local result =  1 - ((math.abs(self.target.dx - self.position.dx) / 400) + (math.abs(self.target.dy - self.position.dy) / 240))
    if(result < 0)then
        return 0
    end
    if(result > 1) then
        return 1
    end
    return result
end

function ring(a, min, max)
  if min > max then
    min, max = max, min
  end
  return min + (a-min)%(max-min)
end

function MaskPart:update()
    if (not self.shouldUpdate)then
        return
    end
    local change, acceleratedChange = playdate.getCrankChange()

    if(self.axisMovementX) then
		self.position.dx += change
    else
		self.position.dy += acceleratedChange
    end
    if(self.position.dx > 420) then
        self.position.dx = 0
    end
    if(self.position.dx < 0) then
        self.position.dx = 420
    end
        if(self.position.dy > 200) then
        self.position.dy = 0
    end
    if(self.position.dy < 0) then
        self.position.dy = 200
    end
    if (playdate.buttonJustReleased('b')) then
        self:changeAxis()
    end
    if (playdate.buttonJustReleased('a')) then
        self:placePiece()
    end
    
    self:moveTo(self.position.dx, self.position.dy)
end

function MaskPart:changeAxis()
    self.axisMovementX = not self.axisMovementX
end

function MaskPart:placePiece()
    self.shouldUpdate = false
    self:placeCallback()
end

function MaskPart:setCallback(func)
	self.placeCallback = func
end

