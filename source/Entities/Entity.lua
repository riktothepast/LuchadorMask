local gfx <const> = playdate.graphics

class("Entity").extends(gfx.sprite)
local pd <const> = playdate

function Entity:init()
	Entity.super.init(self)
	self.bounceDiminishingFactor = 2
	self.scoreValue = 1
	self.rebound = false
	self.weight = 1
	self.timeSpawned = playdate.getSecondsSinceEpoch()
	self:add()
end

function Entity:setLife(value)
	self.currentLife = value
end

function Entity:setWeight(value)
	self.weight = value
end

function Entity:getWeight()
	return self.weight
end

function Entity:setDestroyCallback(func)
	self.destroyCallback = func
end

function Entity:move()

end

function Entity:destroy()
	if (self.destroyCallback ~= nil) then
		self:destroyCallback(self.scoreValue, self.weight)
	end
	self:remove()
end

function Entity:hit(value, direction)
	self:setThrowBack(direction, value)
	self.currentLife -= value
	if (self.currentLife <= 0) then
		self:setGroups(COLLISION_TYPES.none)
	end
end

function Entity:setThrowBack(direction, force)
	self.thowbackDirection = direction
	self.rebound = true
	self.bounceFactor = force
end

function Entity:throwBack()
	if (not self.rebound) then
		return
	end

	self.bounceFactor -= self.bounceDiminishingFactor * pd.getElapsedTime()
	if self.bounceFactor <= 0 then
		self.rebound = false
		if(self.currentLife <=0) then
			self:destroy()
		end
	end

	return self.rebound
end