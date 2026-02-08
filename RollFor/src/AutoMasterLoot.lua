RollFor = RollFor or {}
local m = RollFor

if m.AutoMasterLoot then return end

local M = {}

---@class AutoMasterLoot
---@field on_player_target_changed fun( arg1: string )

---@param config Config
---@param boss_list BossList
---@param player_info PlayerInfo
---@param group_roster GroupRoster
function M.new( config, boss_list, player_info, group_roster )
  local function on_player_target_changed( arg1 )
    if not config.auto_master_loot() then return end

    local target_name = m.target_name()
    if not target_name or m.target_dead() then return end

    local zone_name = m.api.GetRealZoneText()
    local bosses = boss_list[ zone_name ] or {}
    local is_a_boss = m.table_contains_value( bosses, target_name )

    -- On Turtle, PLAYER_TARGET_CHANGED gets emitted with some float number as an argument automatically.
    -- We don't want to respond to these events.
    local auto_target = tonumber(arg1 ) and tonumber( arg1 ) ~= math.floor( arg1 )

    if is_a_boss and not auto_target and not m.is_master_loot() and player_info.is_leader() then
      local configured_master
      if config and config.auto_master_looter_name then
        configured_master = config.auto_master_looter_name()
      end
      -- validate at switch time: only use configured name if the player is currently in group
      local master_name = player_info.get_name()
      if configured_master and configured_master ~= "" then
        if group_roster and group_roster.is_player_in_my_group and group_roster.is_player_in_my_group( configured_master ) then
          master_name = configured_master
        end
      end
      m.api.SetLootMethod( "master", master_name )
    end
  end

  return {
    on_player_target_changed = on_player_target_changed
  }
end

m.AutoMasterLoot = M
return M
