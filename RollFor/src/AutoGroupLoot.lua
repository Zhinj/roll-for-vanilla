RollFor = RollFor or {}
local m = RollFor

if m.AutoGroupLoot then return end

local M = {}

local getn = m.getn

local ignore_zones = {
  "Blackwing Lair"
}

---@class AutoGroupLoot
---@field on_loot_opened fun()
---@field on_loot_slot_cleared fun()

---@param loot_list LootList
---@param config Config
---@param boss_list BossList
---@param player_info PlayerInfo
function M.new( loot_list, config, boss_list, player_info )
  local m_target_name
  local m_item_count

  local function on_loot_opened()
    m_target_name = m.target_name()
    m_item_count = getn( loot_list.get_items() )
  end

  local function on_loot_slot_cleared()
    if m_item_count == nil then
      -- In case this is called before on_loot_opened
      return
    end

    m_item_count = m_item_count - 1
    if m_item_count > 0 then return end
    if not m_item_count or m_item_count > 0 then return end

    local zone_name = m.api.GetRealZoneText()
    if m.table_contains_value( ignore_zones, zone_name ) then return end
    local bosses = boss_list[ zone_name ] or {}
    local is_a_boss = m.table_contains_value( bosses, m_target_name )

    if is_a_boss and config.auto_group_loot() and m.is_master_loot() and player_info.is_leader() then
      local quality = (config.auto_group_loot_quality and config.auto_group_loot_quality()) or "Uncommon"
      local qn = m.quality_value( quality )
      m.api.SetLootMethod( "group", qn )
    end
  end

  local function on_chat_msg_whisper( msg, sender )
    if not msg or not sender then return end
    local trimmed = string.gsub( msg, "^%s*(.-)%s*$", "%1" )
    if string.lower( trimmed ) == "group loot" then
      local sender_name = m.decolorize( sender ) or sender
      sender_name = string.match( sender_name, "([^%-]+)" ) or sender_name
      local configured_ml = (config.auto_master_looter_name and config.auto_master_looter_name()) or ""
      if configured_ml ~= "" and string.lower( configured_ml ) == string.lower( sender_name ) then
        local quality = (config.auto_group_loot_quality and config.auto_group_loot_quality()) or "Uncommon"
        local qn = m.quality_value( quality )
        m.api.SetLootMethod( "group", qn )
      end
    end
  end

  ---@type AutoGroupLoot
  return {
    on_loot_opened = on_loot_opened,
    on_loot_slot_cleared = on_loot_slot_cleared,
    on_chat_msg_whisper = on_chat_msg_whisper
  }
end

m.AutoGroupLoot = M
return M
