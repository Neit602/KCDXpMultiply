
Trainers = {}

-- =================================================================================

-- Note: All prices in [G/10]

-- =================================================================================

Trainers.__data__ = 
{
	tiers = 4,

	skillLevelThresholds = 
	{
		-- "X" means: As soon as dude has level X-1, he/she can 
		-- purchase the exact XP amount needed to advance to level X
		1, 6, 11, 16
	},
	
	skills = 
	{
		['alchemy'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['defense'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['herbalism'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['horse_riding'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['houndmaster'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['hunter'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['lockpicking'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['pickpocketing'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['repairing'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['stealth'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_axe'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_bow'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_large'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_mace'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_sword'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		},
		
		['weapon_unarmed'] = 
		{
			price = { 600, 1800, 5400, 16200 }
		}
	}
}

-- =================================================================================

function Trainers.setContextSkill (skill)

	Trainers.skill = skill

end

-- =================================================================================

function Trainers.setContextTrainer (trainer)

	Trainers.trainer = trainer

end

-- =================================================================================

function Trainers.getContextSkill()

	return assert(Trainers.skill, "Trainers: Invalid context skill")

end

-- =================================================================================

function Trainers.getContextTrainer()

	return assert(Trainers.trainer, "Trainers: Invalid context trainer")

end

-- =================================================================================

function Trainers.buildGlobalVarName (skill, tier)

	return strFormat('trainers_lessonLearned_%s_%d', skill, tier)

end

-- =================================================================================

function Trainers.exp_hasLessonStillAvailable (tier)

	tier = tonumber(tier)
	
	local skill = Trainers.getContextSkill()
	local varName = Trainers.buildGlobalVarName(skill, tier)
	
	local var = Variables.GetGlobal(varName)
	return pick(var == 0, 1, 0)

end

-- =================================================================================

function Trainers.exp_hasAnyLessonAvailableForSkill (skill)

	for tier = 1, Trainers.__data__.tiers do
	
		local varName = Trainers.buildGlobalVarName(skill, tier)
		local var = Variables.GetGlobal(varName)
		
		if var == 0 then 
			return 1
		end
	
	end
	
	return 0

end

-- =================================================================================

function Trainers.exp_meetsLevelRequirementToTrainLesson (tier)

	tier = tonumber(tier)
	
	-- Because of the way the dialog is written, the first 
	-- tier has to be available regardless of dude's skill
	if tier == 1 then
		return 1
	end
	
	local skill = Trainers.getContextSkill()
	local level = player.soul:GetSkillLevel(Trainers.skill)
	local requiredLevel = Trainers.__data__.skillLevelThresholds[tier] - 1
	
	return pick(level < requiredLevel, 0, 1)

end

-- =================================================================================

function Trainers.exp_maximumSkillReached()

	local skill = Trainers.getContextSkill()
	local level = player.soul:GetSkillLevel(skill)
	local maxLevel = RPG.SkillCap
	
	return pick(level >= maxLevel, 1, 0)

end

-- =================================================================================

function Trainers.calcLessonPrice (tier)

	local skill = Trainers.getContextSkill()
	
	local skillData = assert(Trainers.__data__.skills[skill], strFormat("No trainer data for skill '%s'", skill))
	return assert(skillData.price[tier], strFormat("No trainer price for skill '%s' and lesson tier %d", skill, tier))

end

-- =================================================================================

function Trainers.showLessonPrice (tier)

	local price = Trainers.calcLessonPrice(tier)

	Variables.SetGlobal('dlg_crimeFineAmount', price / 10)
	Variables.SetGlobal('dlg_crimeFineShown', 1)
	
	Utils.SetLocalVar('price', price)

end

-- =================================================================================

function Trainers.clearShownLessonPrice()

	Variables.SetGlobal('dlg_crimeFineAmount', 0)
	Variables.SetGlobal('dlg_crimeFineShown', 0)

end

-- =================================================================================

function Trainers.setupNegotiationForLesson (tier)

	local price = Trainers.calcLessonPrice(tier)
	NegotiationUtils.SetupNegotiation(NegotiationReason.Trainer, price, 0, 0, 0)
	
end

-- =================================================================================

function Trainers.trainLesson (tier, price)

	tier = tonumber(tier)
	
	local skill = Trainers.getContextSkill()
	local trainer = Trainers.getContextTrainer()
	
	assert(price, "Invalid lesson price")
	
	-- Persistence
	local varName = Trainers.buildGlobalVarName(skill, tier)
	Variables.SetGlobal(varName, 1)
	
	-- Add XP
	local level = Trainers.__data__.skillLevelThresholds[tier]
	local dudeStartLevel = player.soul:GetSkillLevel(skill)
	local xp = player.soul:GetNextLevelSkillXP(skill, level - 1)
	player.soul:AddSkillXP(skill, xp * 20) -- fivefold_leveling
	
	-- $$$
	player.inventory:MoveItemOfClass(trainer.inventory:GetId(), Utils.itemIDs.money, price, true)
	
	-- Fader
	XGenAIModule.SendMessageToEntity(player.this.id, 'trainers:faderRequest', '')
	
	-- Notification
	if dudeStartLevel == player.soul:GetSkillLevel(skill) then
	
		RPG.NotifyLevelXpGain(skill)
	
	end

end
