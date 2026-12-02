-- ============================================================================
-- Deobfuscated readable version of deobfuscated_0_9gpa.lua
-- (original line 1: "-- This file was generated at discord.gg/syncrypt")
--
-- What was done:
--   * The original file was a single ~265 KB line of minified Lua. It has
--     been reformatted with consistent 2-space indentation. The program
--     logic is unchanged.
--   * The giant encrypted string table (original line 3, 10,023 entries)
--     and its decoder (original line 4) were DROPPED. They are dead code:
--     nothing in the program reads that table, and the entries do not
--     decode to readable text with the decoder in the file -- a faithful
--     re-implementation of that decoder yields uniformly random bytes
--     (see SUMMARY.md and decoded_strings.json). The strings the program
--     actually uses are already plain literals in the code below.
--   * A few top-level single-letter locals were renamed where the meaning
--     is unambiguous. The renaming is scope-aware: shadowed inner locals
--     with the same names keep their original names.
--       H -> getService      r -> Players        c -> RunService
--       m -> HttpService     S -> Workspace      U -> getLocalPlayer
--       v -> bannedNames     X -> bannedUserIds  n -> FischMacro
--       D -> Settings        A -> Offsets
--   * Verification: the reformatted code parses as valid Lua, and
--     re-parsing the printed output produces exactly the same syntax tree
--     as the program that was printed, so the formatting step introduced
--     no errors. (No Lua toolchain such as luac/luajit/stylua was
--     available on this machine, so validation used a purpose-built Lua
--     5.1 parser written for this task; the parse of the original line
--     and the parse of this output agree.)
--
-- What this script is (see SUMMARY.md for the full description):
--   A "Fisch Macro" auto-fishing script for the Roblox game Fisch. It
--   fetches and EXECUTES remote code (a UI library from GitHub), reads
--   Roblox process memory through a downloaded offsets file, automates
--   fishing (cast / shake / reel / minigames), draws ESP overlays, and
--   can send session reports to a Discord webhook. Do not run it blindly.
-- ============================================================================

local function getService(H)
  return game:GetService(H) or game[H]
end
local Players = getService("Players")
local RunService = getService("RunService")
local HttpService = getService("HttpService")
local Workspace = getService("Workspace") or workspace
local function getLocalPlayer()
  return Players and Players["LocalPlayer"]
end
local bannedNames = {"WanderingLogic"}
local bannedUserIds = {[9700492341] = true}
do
  local H = {}
  for r, c in ipairs(bannedNames) do
    H[tostring(c):lower()] = true
  end
  local r, c = getLocalPlayer(), 0
  while not r and c < 50 do
    pcall(wait, .1)
    c = c + 1
    r = getLocalPlayer()
  end
  if r then
    local c, m = pcall(
      function()
        return r["Name"]
      end
    )
    local S, U = pcall(
      function()
        return r["UserId"]
      end
    )
    local v = c and (type(m) == "string" and H[m:lower()]) or S and (U ~= nil and bannedUserIds[U])
    if v then
      notify("you are banned from using this script.", "", 8)
      return
    end
  end
end
do
  local H = _G["FischMacro"]
  _G["FischMacro"] = nil
  if H and H["unload"] then
    pcall(H["unload"])
  end
end
do
  local H = _G["FischAppraiser"]
  _G["FischAppraiser"] = nil
  if H and H["unload"] then
    pcall(H["unload"])
  end
end
do
  local H = _G["FSE"]
  _G["FSE"] = nil
  if H and H["destroy"] then
    pcall(H["destroy"])
  end
end
local FischMacro = {["conns"] = {}; ["drawings"] = {}, ["dead"] = false}
FischMacro["autoLegit"] = {["enabled"] = false, ["stop"] = false; ["distance"] = 100, ["active"] = false, ["paused"] = false}
_G["FischMacro"] = FischMacro
function FischMacro.track(H)
  FischMacro["conns"][#FischMacro["conns"] + 1] = H
  return H
end
function FischMacro.draw(H)
  local r = Drawing["new"](H)
  FischMacro["drawings"][#FischMacro["drawings"] + 1] = r
  return r
end
function FischMacro.w2s(H, r)
  if H then
    local c, m, S = pcall(H["WorldToViewportPoint"], H, r)
    if c and m then
      return m["X"], m["Y"], S ~= false and (m["Z"] == nil or m["Z"] > 0)
    end
    c, m, S = pcall(H["WorldToScreenPoint"], H, r)
    if c and m then
      return m["X"], m["Y"], S ~= false and (m["Z"] == nil or m["Z"] > 0)
    end
  end
  if type(WorldToScreen) == "function" then
    local H, c, m = pcall(WorldToScreen, r)
    if H and c then
      return c["X"], c["Y"], m ~= false
    end
  end
  return nil, nil, false
end
function FischMacro.unload()
  FischMacro["dead"] = true
  if FischMacro["treasure"] and FischMacro["treasure"]["unload"] then
    pcall(FischMacro["treasure"]["unload"])
  end
  if FischMacro["instantReelStop"] then
    pcall(FischMacro["instantReelStop"])
  end
  if FischMacro["tranquilityStop"] then
    pcall(FischMacro["tranquilityStop"])
  end
  if FischMacro["djStop"] then
    pcall(FischMacro["djStop"])
  end
  if FischMacro["WP"] and FischMacro["WP"]["hide"] then
    pcall(FischMacro["WP"]["hide"])
  end
  if FischMacro["chestEsp"] and FischMacro["chestEsp"]["hide"] then
    pcall(FischMacro["chestEsp"]["hide"])
  end
  if FischMacro["fishRadar"] then
    pcall(FischMacro["fishRadar"]["setEnabled"], false)
  end
  if FischMacro["starfallEsp"] and FischMacro["starfallEsp"]["destroy"] then
    pcall(FischMacro["starfallEsp"]["destroy"])
  end
  if FischMacro["shellEsp"] and FischMacro["shellEsp"]["setEnabled"] then
    pcall(FischMacro["shellEsp"]["setEnabled"], false)
  end
  if FischMacro["witchKittyEsp"] and FischMacro["witchKittyEsp"]["destroy"] then
    pcall(FischMacro["witchKittyEsp"]["destroy"])
  elseif FischMacro["witchKittyEsp"] and FischMacro["witchKittyEsp"]["setEnabled"] then
    pcall(FischMacro["witchKittyEsp"]["setEnabled"], false)
  end
  if FischMacro["humpbackEsp"] and FischMacro["humpbackEsp"]["destroy"] then
    pcall(FischMacro["humpbackEsp"]["destroy"])
  end
  if FischMacro["doorEsp"] and FischMacro["doorEsp"]["setEnabled"] then
    pcall(FischMacro["doorEsp"]["setEnabled"], false)
  end
  if FischMacro["hauntedDoorEsp"] and FischMacro["hauntedDoorEsp"]["setEnabled"] then
    pcall(FischMacro["hauntedDoorEsp"]["setEnabled"], false)
  end
  local H, r = FischMacro["conns"], FischMacro["drawings"]
  FischMacro["conns"], FischMacro["drawings"] = {}, {}
  for H, r in ipairs(H) do
    pcall(
      function()
        r:Disconnect()
      end
    )
  end
  for H, r in ipairs(r) do
    pcall(
      function()
        r:Remove()
      end
    )
  end
  local c = rawget(_G, "StellarwaveMelodyGUI")
  if c and c["Stop"] then
    pcall(c["Stop"])
  end
  if FischMacro["appraiser"] and FischMacro["appraiser"]["unload"] then
    pcall(FischMacro["appraiser"]["unload"])
  end
  local m = FischMacro["lib"]
  FischMacro["lib"] = nil
  if m then
    pcall(
      function()
        if m["Destroy"] then
          m:Destroy()
        elseif m["Unload"] then
          m:Unload()
        end
      end
    )
  end
  pcall(
    function()
      mouse1release()
    end
  )
  if FischMacro["releaseKeys"] then
    pcall(FischMacro["releaseKeys"])
  end
end
if type(setrobloxinput) == "function" then
  setrobloxinput(true)
end
pcall(
  function()
    mouse1release()
  end
)
pcall(
  function()
    mouse2release()
  end
)
if type(memory_read) ~= "function" then
  notify("enable unsafe luau in matcha settings.", "", 6)
end
local Settings = {
  ["macro_tick_hz"] = 60,
  ["macro_max_catchup"] = 3,
  ["instant_reel_speed"] = 3000,
  ["instant_reel_full_bar"] = true,
  ["instant_reel_non_perfect"] = false,
  ["control_bar_size"] = 50;
  ["webhook_updates"] = true;
  ["webhook_events"] = true;
  ["webhook_disconnect"] = true,
  ["webhook_minutes"] = 10,
  ["webhook_avatar"] = false;
  ["treasure_reveal"] = true,
  ["treasure_max"] = 100;
  ["sunken_auto"] = false;
  ["wp_include_fishing"] = false,
  ["wp_show_on_load"] = false,
  ["wp_square_size"] = 8;
  ["wp_text_size"] = 14;
  ["wp_show_distance"] = true;
  ["wp_max_distance"] = 0;
  ["wp_rescan_ms"] = 15000;
  ["chest_show_on_load"] = false,
  ["sunken_chest_show_on_load"] = false;
  ["sunken_chest_rescan_ms"] = 750;
  ["chest_square_size"] = 10,
  ["chest_text_size"] = 14,
  ["chest_show_distance"] = true;
  ["chest_max_distance"] = 0,
  ["chest_rescan_ms"] = 1500;
  ["starfall_show_on_load"] = false,
  ["starfall_show_distance"] = true,
  ["shell_show_on_load"] = false;
  ["witchkitty_show_on_load"] = false,
  ["humpback_show_on_load"] = false,
  ["fin_whale_show_on_load"] = false;
  ["blue_whale_show_on_load"] = false,
  ["sei_whale_show_on_load"] = false;
  ["humpback_show_starts"] = false,
  ["humpback_show_distance"] = true,
  ["megalodon_show_on_load"] = false,
  ["door_show_on_load"] = false,
  ["haunted_door_show_on_load"] = false,
  ["offsets_auto"] = true,
  ["offsets_url"] = "https://offsets.imtheo.lol/offsets.hpp";
  ["autostart"] = false,
  ["status_overlay"] = false
}
local Offsets = {
  ["Name"] = 152;
  ["ClassDescriptor"] = 24,
  ["ClassDescriptorToClassName"] = 8,
  ["Children"] = 112,
  ["Parent"] = 96;
  ["StringLength"] = 16;
  ["TextLabelVisible"] = 1437,
  ["FrameVisible"] = 1437,
  ["ScreenGuiEnabled"] = 1204;
  ["FramePositionX"] = 1280,
  ["FrameSizeX"] = 1312,
  ["GuiObjectRotation"] = 376,
  ["TextLabelText"] = 3640
}
local function Y(H)
  if type(H) ~= "string" or H == "" then
    return nil
  end
  local r = {
    ["GuiObject.Position"] = {"FramePositionX"},
    ["GuiObject.Size"] = {"FrameSizeX"};
    ["GuiObject.Visible"] = {"FrameVisible", "TextLabelVisible"},
    ["GuiObject.Rotation"] = {"GuiObjectRotation"};
    ["GuiObject.ScreenGui_Enabled"] = {"ScreenGuiEnabled"},
    ["ScreenGui.Enabled"] = {"ScreenGuiEnabled"},
    ["TextLabel.Text"] = {"TextLabelText"},
    ["Instance.Name"] = {"Name"};
    ["Instance.ChildrenStart"] = {"Children"},
    ["Instance.Parent"] = {"Parent"}
  }
  local c, m = nil, 0
  for H in (H .. "\n"):gmatch("([^\n]*)\n") do
    local S = H:match("namespace%s+([%w_]+)%s*{")
    if S then
      c = S
    end
    local U, v = H:match("uintptr_t%s+([%w_]+)%s*=%s*(0x[0-9a-fA-F]+)")
    if U and v then
      local H = r[(c or "") .. "." .. U]
      local S = H and tonumber(v)
      if S then
        for H, r in ipairs(H) do
          Offsets[r] = S
          m = m + 1
        end
      end
    end
  end
  return m
end
--[[ bundled offsets.hpp snapshot; no network ]]
local b = [==[
#pragma once
/* =============================================================
/*                       theo's offsets                         
/*                  https://offsets.imtheo.lol                  
/* -------------------------------------------------------------
/*  Dumped With     : RbxDumperV2                               
/*  Source code     : https://git.imtheo.lol/theo/RbxDumperV2   
/*  Roblox Version  : version-a6be0dc9d0dd480e
/*  Dumper Version  : 2.2.5
/*  Dumped At       : 19:53 01/12/2026 (GMT)
/*  Total Offsets   : 394
/* -------------------------------------------------------------
/*  Join the discord!                                           
/*  https://offsets.imtheo.lol/discord                          
/* =============================================================
*/

#include <cstdint>
#include <string>
namespace Offsets {
    inline std::string ClientVersion = "version-a6be0dc9d0dd480e";

    namespace AirProperties {
         inline constexpr uintptr_t AirDensity = 0x18;
         inline constexpr uintptr_t GlobalWind = 0x3c;
    }

    namespace AnimationTrack {
         inline constexpr uintptr_t Animation = 0xa0;
         inline constexpr uintptr_t Animator = 0xf8;
         inline constexpr uintptr_t IsPlaying = 0xa48;
         inline constexpr uintptr_t Looped = 0xcd;
         inline constexpr uintptr_t Speed = 0xbc;
         inline constexpr uintptr_t TimePosition = 0xc0;
    }

    namespace Animator {
         inline constexpr uintptr_t ActiveAnimations = 0x920;
    }

    namespace Atmosphere {
         inline constexpr uintptr_t Color = 0xa0;
         inline constexpr uintptr_t Decay = 0xac;
         inline constexpr uintptr_t Density = 0xb8;
         inline constexpr uintptr_t Glare = 0xbc;
         inline constexpr uintptr_t Haze = 0xc0;
         inline constexpr uintptr_t Offset = 0xc4;
    }

    namespace Attachment {
         inline constexpr uintptr_t Position = 0xac;
    }

    namespace BasePart {
         inline constexpr uintptr_t CastShadow = 0x120;
         inline constexpr uintptr_t Color3 = 0x11c;
         inline constexpr uintptr_t Locked = 0x121;
         inline constexpr uintptr_t Massless = 0x122;
         inline constexpr uintptr_t Primitive = 0x178;
         inline constexpr uintptr_t Reflectance = 0xf4;
         inline constexpr uintptr_t Shape = 0x1c0;
         inline constexpr uintptr_t Transparency = 0x118;
    }

    namespace Beam {
         inline constexpr uintptr_t Attachment0 = 0x148;
         inline constexpr uintptr_t Attachment1 = 0x158;
         inline constexpr uintptr_t Brightness = 0x168;
         inline constexpr uintptr_t CurveSize0 = 0x16c;
         inline constexpr uintptr_t CurveSize1 = 0x170;
         inline constexpr uintptr_t LightEmission = 0x174;
         inline constexpr uintptr_t LightInfluence = 0x178;
         inline constexpr uintptr_t Texture = 0x128;
         inline constexpr uintptr_t TextureLength = 0x184;
         inline constexpr uintptr_t TextureSpeed = 0x18c;
         inline constexpr uintptr_t Width0 = 0x190;
         inline constexpr uintptr_t Width1 = 0x194;
         inline constexpr uintptr_t ZOffset = 0x198;
    }

    namespace BloomEffect {
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t Intensity = 0xa0;
         inline constexpr uintptr_t Size = 0xa4;
         inline constexpr uintptr_t Threshold = 0xa8;
    }

    namespace BlurEffect {
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t Size = 0xa0;
    }

    namespace ByteCode {
         inline constexpr uintptr_t Pointer = 0x18;
         inline constexpr uintptr_t Size = 0x28;
    }

    namespace CachedItem {
         inline constexpr uintptr_t FileMeshData = 0x28;
    }

    namespace Camera {
         inline constexpr uintptr_t CameraSubject = 0xb0;
         inline constexpr uintptr_t CameraType = 0x120;
         inline constexpr uintptr_t FieldOfView = 0x128;
         inline constexpr uintptr_t ImagePlaneDepth = 0x2d4;
         inline constexpr uintptr_t Position = 0x0;
         inline constexpr uintptr_t Rotation = 0x0;
         inline constexpr uintptr_t Viewport = 0x284;
         inline constexpr uintptr_t ViewportSize = 0x2c4;
    }

    namespace CharacterMesh {
         inline constexpr uintptr_t BaseTextureId = 0xb0;
         inline constexpr uintptr_t BodyPart = 0x130;
         inline constexpr uintptr_t MeshId = 0xe0;
         inline constexpr uintptr_t OverlayTextureId = 0x110;
    }

    namespace ClickDetector {
         inline constexpr uintptr_t MaxActivationDistance = 0xd0;
         inline constexpr uintptr_t MouseIcon = 0xb0;
    }

    namespace Clothing {
         inline constexpr uintptr_t Color3 = 0x108;
         inline constexpr uintptr_t Template = 0xe8;
    }

    namespace ColorCorrectionEffect {
         inline constexpr uintptr_t Brightness = 0xdc;
         inline constexpr uintptr_t Contrast = 0xe4;
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t TintColor = 0xd0;
    }

    namespace ColorGradingEffect {
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t TonemapperPreset = 0xa0;
    }

    namespace DataModel {
         inline constexpr uintptr_t CreatorId = 0x0;
         inline constexpr uintptr_t GameId = 0x0;
         inline constexpr uintptr_t GameLoaded = 0x5b8;
         inline constexpr uintptr_t JobId = 0x108;
         inline constexpr uintptr_t PlaceId = 0x0;
         inline constexpr uintptr_t PlaceVersion = 0x1bc;
         inline constexpr uintptr_t PrimitiveCount = 0x1a5;
         inline constexpr uintptr_t ScriptContext = 0x440;
         inline constexpr uintptr_t ServerIP = 0x5a0;
         inline constexpr uintptr_t ToRenderView1 = 0x1d8;
         inline constexpr uintptr_t ToRenderView2 = 0x8;
         inline constexpr uintptr_t ToRenderView3 = 0x28;
         inline constexpr uintptr_t Workspace = 0x168;
    }

    namespace DepthOfFieldEffect {
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t FarIntensity = 0xa0;
         inline constexpr uintptr_t FocusDistance = 0xa4;
         inline constexpr uintptr_t InFocusRadius = 0xa8;
         inline constexpr uintptr_t NearIntensity = 0xac;
    }

    namespace DragDetector {
         inline constexpr uintptr_t ActivatedCursorIcon = 0x188;
         inline constexpr uintptr_t CursorIcon = 0xb0;
         inline constexpr uintptr_t MaxActivationDistance = 0xd0;
         inline constexpr uintptr_t MaxDragAngle = 0x270;
         inline constexpr uintptr_t MaxDragTranslation = 0x234;
         inline constexpr uintptr_t MaxForce = 0x274;
         inline constexpr uintptr_t MaxTorque = 0x278;
         inline constexpr uintptr_t MinDragAngle = 0x27c;
         inline constexpr uintptr_t MinDragTranslation = 0x240;
         inline constexpr uintptr_t ReferenceInstance = 0x1b8;
         inline constexpr uintptr_t Responsiveness = 0x288;
    }

    namespace FakeDataModel {
         inline constexpr uintptr_t Pointer = 0x8f64f10;
         inline constexpr uintptr_t RealDataModel = 0x1f8;
    }

    namespace FileMeshData {
         inline constexpr uintptr_t AABBMax = 0x18c;
         inline constexpr uintptr_t AABBMin = 0x180;
         inline constexpr uintptr_t Faces = 0x30;
         inline constexpr uintptr_t FacesEnd = 0x38;
         inline constexpr uintptr_t Vertices = 0x0;
         inline constexpr uintptr_t VerticesEnd = 0x8;
    }

    namespace GuiBase2D {
         inline constexpr uintptr_t AbsolutePosition = 0xf4;
         inline constexpr uintptr_t AbsoluteRotation = 0xd0;
         inline constexpr uintptr_t AbsoluteSize = 0x0;
    }

    namespace GuiObject {
         inline constexpr uintptr_t BackgroundColor3 = 0x2d8;
         inline constexpr uintptr_t BackgroundTransparency = 0x2e4;
         inline constexpr uintptr_t BorderColor3 = 0x2e4;
         inline constexpr uintptr_t Image = 0x670;
         inline constexpr uintptr_t LayoutOrder = 0x314;
         inline constexpr uintptr_t Position = 0x2a8;
         inline constexpr uintptr_t RichText = 0x7c8;
         inline constexpr uintptr_t Rotation = 0xd0;
         inline constexpr uintptr_t ScreenGui_Enabled = 0x0;
         inline constexpr uintptr_t Size = 0x2c8;
         inline constexpr uintptr_t Text = 0xa30;
         inline constexpr uintptr_t TextColor3 = 0xae0;
         inline constexpr uintptr_t Visible = 0x72d;
         inline constexpr uintptr_t ZIndex = 0x33c;
    }

    namespace HandleAdornment {
         inline constexpr uintptr_t CFrame = 0x100;
    }

    namespace Humanoid {
         inline constexpr uintptr_t AutoJumpEnabled = 0x1cc;
         inline constexpr uintptr_t AutoRotate = 0x1cd;
         inline constexpr uintptr_t AutomaticScalingEnabled = 0x1ce;
         inline constexpr uintptr_t BreakJointsOnDeath = 0x1d0;
         inline constexpr uintptr_t CameraOffset = 0x110;
         inline constexpr uintptr_t DisplayDistanceType = 0x174;
         inline constexpr uintptr_t DisplayName = 0xa0;
         inline constexpr uintptr_t EvaluateStateMachine = 0x1d1;
         inline constexpr uintptr_t FloorMaterial = 0x178;
         inline constexpr uintptr_t Health = 0x184;
         inline constexpr uintptr_t HealthDisplayDistance = 0x17c;
         inline constexpr uintptr_t HealthDisplayType = 0x180;
         inline constexpr uintptr_t HipHeight = 0x0;
         inline constexpr uintptr_t HumanoidRootPart = 0x460;
         inline constexpr uintptr_t HumanoidState = 0x8a8;
         inline constexpr uintptr_t HumanoidStateID = 0x20;
         inline constexpr uintptr_t IsWalking = 0xa3e;
         inline constexpr uintptr_t Jump = 0x1d4;
         inline constexpr uintptr_t JumpHeight = 0x198;
         inline constexpr uintptr_t JumpPower = 0x19c;
         inline constexpr uintptr_t MaxHealth = 0x1a0;
         inline constexpr uintptr_t MaxSlopeAngle = 0x1a4;
         inline constexpr uintptr_t MoveDirection = 0x134;
         inline constexpr uintptr_t MoveToPart = 0x100;
         inline constexpr uintptr_t MoveToPoint = 0x158;
         inline constexpr uintptr_t NameDisplayDistance = 0x1a8;
         inline constexpr uintptr_t NameOcclusion = 0x1ac;
         inline constexpr uintptr_t PlatformStand = 0x1d5;
         inline constexpr uintptr_t PlatformStatePointer = 0x67beaa55;
         inline constexpr uintptr_t RequiresNeck = 0x1d6;
         inline constexpr uintptr_t RigType = 0x1b8;
         inline constexpr uintptr_t SeatPart = 0xf0;
         inline constexpr uintptr_t Sit = 0x1d6;
         inline constexpr uintptr_t TargetPoint = 0x140;
         inline constexpr uintptr_t UseJumpPower = 0x1d9;
         inline constexpr uintptr_t WalkTimer = 0x0;
         inline constexpr uintptr_t Walkspeed = 0x1c8;
         inline constexpr uintptr_t WalkspeedCheck = 0x39c;
    }

    namespace Instance {
         inline constexpr uintptr_t ChildrenEnd = 0x8;
         inline constexpr uintptr_t ChildrenStart = 0x70;
         inline constexpr uintptr_t ClassBase = 0x1b8;
         inline constexpr uintptr_t ClassDescriptor = 0x18;
         inline constexpr uintptr_t ClassName = 0x8;
         inline constexpr uintptr_t Name = 0x0;
         inline constexpr uintptr_t NameContainer = 0x68;
         inline constexpr uintptr_t Parent = 0x60;
         inline constexpr uintptr_t This = 0x8;
    }

    namespace JointInstance {
         inline constexpr uintptr_t Part0 = 0x100;
         inline constexpr uintptr_t Part1 = 0x110;
    }

    namespace LRUHolder {
         inline constexpr uintptr_t MemEnforcedLRUCache = 0x20;
    }

    namespace LRUNode {
         inline constexpr uintptr_t AssetID = 0x10;
         inline constexpr uintptr_t CachedItem = 0x38;
         inline constexpr uintptr_t Next = 0x0;
    }

    namespace Lighting {
         inline constexpr uintptr_t Ambient = 0xb8;
         inline constexpr uintptr_t Brightness = 0x100;
         inline constexpr uintptr_t ClockTime = 0xb0;
         inline constexpr uintptr_t ColorShift_Bottom = 0xc4;
         inline constexpr uintptr_t ColorShift_Top = 0xd0;
         inline constexpr uintptr_t EnvironmentDiffuseScale = 0x104;
         inline constexpr uintptr_t EnvironmentSpecularScale = 0x108;
         inline constexpr uintptr_t ExposureCompensation = 0x10c;
         inline constexpr uintptr_t FogColor = 0xdc;
         inline constexpr uintptr_t FogEnd = 0x114;
         inline constexpr uintptr_t FogStart = 0x118;
         inline constexpr uintptr_t GeographicLatitude = 0x11c;
         inline constexpr uintptr_t GlobalShadows = 0x132;
         inline constexpr uintptr_t GradientBottom = 0x180;
         inline constexpr uintptr_t GradientTop = 0x140;
         inline constexpr uintptr_t LightColor = 0x14c;
         inline constexpr uintptr_t LightDirection = 0x158;
         inline constexpr uintptr_t MoonPosition = 0x174;
         inline constexpr uintptr_t OutdoorAmbient = 0xe8;
         inline constexpr uintptr_t Sky = 0x1b8;
         inline constexpr uintptr_t Source = 0x164;
         inline constexpr uintptr_t SunPosition = 0x168;
    }

    namespace LocalScript {
         inline constexpr uintptr_t ByteCode = 0x0;
         inline constexpr uintptr_t GUID = 0xb8;
         inline constexpr uintptr_t Hash = 0x188;
    }

    namespace MaterialColors {
         inline constexpr uintptr_t Asphalt = 0x30;
         inline constexpr uintptr_t Basalt = 0x27;
         inline constexpr uintptr_t Brick = 0xf;
         inline constexpr uintptr_t Cobblestone = 0x33;
         inline constexpr uintptr_t Concrete = 0xc;
         inline constexpr uintptr_t CrackedLava = 0x2d;
         inline constexpr uintptr_t Glacier = 0x1b;
         inline constexpr uintptr_t Grass = 0x6;
         inline constexpr uintptr_t Ground = 0x2a;
         inline constexpr uintptr_t Ice = 0x36;
         inline constexpr uintptr_t LeafyGrass = 0x39;
         inline constexpr uintptr_t Limestone = 0x3f;
         inline constexpr uintptr_t Mud = 0x24;
         inline constexpr uintptr_t Pavement = 0x42;
         inline constexpr uintptr_t Rock = 0x18;
         inline constexpr uintptr_t Salt = 0x3c;
         inline constexpr uintptr_t Sand = 0x12;
         inline constexpr uintptr_t Sandstone = 0x21;
         inline constexpr uintptr_t Slate = 0x9;
         inline constexpr uintptr_t Snow = 0x1e;
         inline constexpr uintptr_t WoodPlanks = 0x15;
    }

    namespace MemEnforcedLRUCache {
         inline constexpr uintptr_t Head = 0x8;
    }

    namespace MeshContentProvider {
         inline constexpr uintptr_t LRUHolder = 0xc0;
    }

    namespace MeshPart {
         inline constexpr uintptr_t MeshId = 0x310;
         inline constexpr uintptr_t MeshSize = 0x208;
         inline constexpr uintptr_t Texture = 0x340;
    }

    namespace Misc {
         inline constexpr uintptr_t Adornee = 0xd8;
         inline constexpr uintptr_t AnimationId = 0xa8;
         inline constexpr uintptr_t StringLength = 0x10;
         inline constexpr uintptr_t Value = 0xa0;
    }

    namespace Model {
         inline constexpr uintptr_t PrimaryPart = 0x248;
         inline constexpr uintptr_t Scale = 0x134;
    }

    namespace ModuleScript {
         inline constexpr uintptr_t ByteCode = 0x0;
         inline constexpr uintptr_t GUID = 0xb8;
         inline constexpr uintptr_t Hash = 0x0;
         inline constexpr uintptr_t IsCoreScript = 0x0;
    }

    namespace MouseService {
         inline constexpr uintptr_t InputObject = 0xe8;
         inline constexpr uintptr_t InputObject2 = 0xf8;
         inline constexpr uintptr_t MousePosition = 0xbc;
         inline constexpr uintptr_t SensitivityPointer = 0x0;
    }

    namespace ParticleEmitter {
         inline constexpr uintptr_t Acceleration = 0x4e8;
         inline constexpr uintptr_t Brightness = 0x544;
         inline constexpr uintptr_t Drag = 0x548;
         inline constexpr uintptr_t Lifetime = 0x50c;
         inline constexpr uintptr_t LightEmission = 0x560;
         inline constexpr uintptr_t LightInfluence = 0x564;
         inline constexpr uintptr_t Rate = 0x570;
         inline constexpr uintptr_t RotSpeed = 0x514;
         inline constexpr uintptr_t Rotation = 0x51c;
         inline constexpr uintptr_t Speed = 0x524;
         inline constexpr uintptr_t SpreadAngle = 0x52c;
         inline constexpr uintptr_t Texture = 0x498;
         inline constexpr uintptr_t TimeScale = 0x584;
         inline constexpr uintptr_t VelocityInheritance = 0x588;
         inline constexpr uintptr_t ZOffset = 0x58c;
    }

    namespace Player {
         inline constexpr uintptr_t AccountAge = 0x384;
         inline constexpr uintptr_t CameraMode = 0x398;
         inline constexpr uintptr_t DisplayName = 0x120;
         inline constexpr uintptr_t HealthDisplayDistance = 0x3c0;
         inline constexpr uintptr_t LocalPlayer = 0x118;
         inline constexpr uintptr_t LocaleId = 0x0;
         inline constexpr uintptr_t MaxZoomDistance = 0x390;
         inline constexpr uintptr_t MinZoomDistance = 0x394;
         inline constexpr uintptr_t ModelInstance = 0x2c0;
         inline constexpr uintptr_t Mouse = 0x1330;
         inline constexpr uintptr_t NameDisplayDistance = 0x3d0;
         inline constexpr uintptr_t Team = 0x300;
         inline constexpr uintptr_t TeamColor = 0x3d8;
         inline constexpr uintptr_t UserId = 0xb8;
    }

    namespace PlayerConfigurer {
         inline constexpr uintptr_t Pointer = 0x0;
    }

    namespace PlayerMouse {
         inline constexpr uintptr_t Icon = 0xb0;
         inline constexpr uintptr_t Workspace = 0x138;
    }

    namespace Primitive {
         inline constexpr uintptr_t AssemblyAngularVelocity = 0xec;
         inline constexpr uintptr_t AssemblyLinearVelocity = 0xe0;
         inline constexpr uintptr_t Flags = 0x1be;
         inline constexpr uintptr_t Material = 0x256;
         inline constexpr uintptr_t Owner = 0x220;
         inline constexpr uintptr_t Position = 0xd4;
         inline constexpr uintptr_t Rotation = 0xb0;
         inline constexpr uintptr_t Size = 0x1c4;
         inline constexpr uintptr_t Validate = 0x6;
    }

    namespace PrimitiveFlags {
         inline constexpr uintptr_t Anchored = 0x2;
         inline constexpr uintptr_t CanCollide = 0x8;
         inline constexpr uintptr_t CanQuery = 0x20;
         inline constexpr uintptr_t CanTouch = 0x10;
    }

    namespace ProximityPrompt {
         inline constexpr uintptr_t ActionText = 0x98;
         inline constexpr uintptr_t Enabled = 0x11e;
         inline constexpr uintptr_t GamepadKeyCode = 0x104;
         inline constexpr uintptr_t HoldDuration = 0x108;
         inline constexpr uintptr_t KeyCode = 0x10c;
         inline constexpr uintptr_t MaxActivationDistance = 0x110;
         inline constexpr uintptr_t ObjectText = 0xb8;
         inline constexpr uintptr_t RequiresLineOfSight = 0x11f;
    }

    namespace RenderJob {
         inline constexpr uintptr_t FakeDataModel = 0x38;
         inline constexpr uintptr_t RealDataModel = 0x1f0;
         inline constexpr uintptr_t RenderView = 0x1e0;
    }

    namespace RenderView {
         inline constexpr uintptr_t DeviceD3D11 = 0x0;
         inline constexpr uintptr_t LightingValid = 0x0;
         inline constexpr uintptr_t SkyValid = 0x0;
         inline constexpr uintptr_t VisualEngine = 0x0;
    }

    namespace RunService {
         inline constexpr uintptr_t HeartbeatFPS = 0xdc;
         inline constexpr uintptr_t HeartbeatTask = 0x1f8;
    }

    namespace Script {
         inline constexpr uintptr_t ByteCode = 0x0;
         inline constexpr uintptr_t GUID = 0xb8;
         inline constexpr uintptr_t Hash = 0x188;
    }

    namespace ScriptContext {
         inline constexpr uintptr_t RequireBypass = 0x0;
    }

    namespace Seat {
         inline constexpr uintptr_t Occupant = 0x200;
    }

    namespace Sky {
         inline constexpr uintptr_t MoonAngularSize = 0x22c;
         inline constexpr uintptr_t MoonTextureId = 0xb0;
         inline constexpr uintptr_t SkyboxBk = 0xe0;
         inline constexpr uintptr_t SkyboxDn = 0x110;
         inline constexpr uintptr_t SkyboxFt = 0x140;
         inline constexpr uintptr_t SkyboxLf = 0x170;
         inline constexpr uintptr_t SkyboxOrientation = 0x220;
         inline constexpr uintptr_t SkyboxRt = 0x1a0;
         inline constexpr uintptr_t SkyboxUp = 0x1d0;
         inline constexpr uintptr_t StarCount = 0x230;
         inline constexpr uintptr_t SunAngularSize = 0x224;
         inline constexpr uintptr_t SunTextureId = 0x200;
    }

    namespace Sound {
         inline constexpr uintptr_t IsPlaying = 0x118;
         inline constexpr uintptr_t Looped = 0x115;
         inline constexpr uintptr_t PlaybackSpeed = 0xfc;
         inline constexpr uintptr_t RollOffMaxDistance = 0x100;
         inline constexpr uintptr_t RollOffMinDistance = 0x104;
         inline constexpr uintptr_t SoundGroup = 0xd0;
         inline constexpr uintptr_t SoundId = 0xb0;
         inline constexpr uintptr_t Volume = 0x110;
    }

    namespace SpawnLocation {
         inline constexpr uintptr_t AllowTeamChangeOnTouch = 0x3d;
         inline constexpr uintptr_t Enabled = 0x1d9;
         inline constexpr uintptr_t ForcefieldDuration = 0x1d0;
         inline constexpr uintptr_t Neutral = 0x1da;
         inline constexpr uintptr_t TeamColor = 0x1d4;
    }

    namespace SpecialMesh {
         inline constexpr uintptr_t MeshId = 0xe0;
         inline constexpr uintptr_t Scale = 0xac;
    }

    namespace StatsItem {
         inline constexpr uintptr_t Value = 0x98;
    }

    namespace SunRaysEffect {
         inline constexpr uintptr_t Enabled = 0x98;
         inline constexpr uintptr_t Intensity = 0xa0;
         inline constexpr uintptr_t Spread = 0xa4;
    }

    namespace SurfaceAppearance {
         inline constexpr uintptr_t AlphaMode = 0x1d8;
         inline constexpr uintptr_t Color = 0x1c0;
         inline constexpr uintptr_t ColorMap = 0xb0;
         inline constexpr uintptr_t EmissiveMaskContent = 0xe0;
         inline constexpr uintptr_t EmissiveStrength = 0x1dc;
         inline constexpr uintptr_t EmissiveTint = 0x1cc;
         inline constexpr uintptr_t MetalnessMap = 0x110;
         inline constexpr uintptr_t NormalMap = 0x140;
         inline constexpr uintptr_t RoughnessMap = 0x170;
    }

    namespace TaskScheduler {
         inline constexpr uintptr_t JobEnd = 0xd0;
         inline constexpr uintptr_t JobName = 0x18;
         inline constexpr uintptr_t JobStart = 0xc8;
         inline constexpr uintptr_t MaxFPS = 0x1000;
         inline constexpr uintptr_t Pointer = 0x8f17a58;
    }

    namespace Team {
         inline constexpr uintptr_t BrickColor = 0xa0;
    }

    namespace Terrain {
         inline constexpr uintptr_t GrassLength = 0x1d8;
         inline constexpr uintptr_t MaterialColors = 0x4a8;
         inline constexpr uintptr_t WaterColor = 0x1c8;
         inline constexpr uintptr_t WaterReflectance = 0x1e0;
         inline constexpr uintptr_t WaterTransparency = 0x1e4;
         inline constexpr uintptr_t WaterWaveSize = 0x1e8;
         inline constexpr uintptr_t WaterWaveSpeed = 0x1ec;
    }

    namespace Textures {
         inline constexpr uintptr_t Decal_Texture = 0x1c8;
         inline constexpr uintptr_t Texture_Texture = 0x1c8;
    }

    namespace Tool {
         inline constexpr uintptr_t CanBeDropped = 0x4a8;
         inline constexpr uintptr_t Enabled = 0x4a9;
         inline constexpr uintptr_t Grip = 0x49c;
         inline constexpr uintptr_t ManualActivationOnly = 0x4aa;
         inline constexpr uintptr_t RequiresHandle = 0x95;
         inline constexpr uintptr_t TextureId = 0x350;
         inline constexpr uintptr_t Tooltip = 0x458;
    }

    namespace UnionOperation {
         inline constexpr uintptr_t AssetId = 0x310;
    }

    namespace UserInputService {
         inline constexpr uintptr_t WindowInputState = 0x288;
    }

    namespace VehicleSeat {
         inline constexpr uintptr_t MaxSpeed = 0x210;
         inline constexpr uintptr_t SteerFloat = 0x214;
         inline constexpr uintptr_t ThrottleFloat = 0x218;
         inline constexpr uintptr_t Torque = 0x21c;
         inline constexpr uintptr_t TurnSpeed = 0x220;
    }

    namespace VisualEngine {
         inline constexpr uintptr_t Dimensions = 0xb10;
         inline constexpr uintptr_t FakeDataModel = 0xaf0;
         inline constexpr uintptr_t Pointer = 0x8a07518;
         inline constexpr uintptr_t RenderView = 0xc50;
         inline constexpr uintptr_t ViewMatrix = 0x1b0;
    }

    namespace WeldConstraint {
         inline constexpr uintptr_t Part0 = 0xa0;
         inline constexpr uintptr_t Part1 = 0xb0;
    }

    namespace WindowInputState {
         inline constexpr uintptr_t CapsLock = 0x40;
         inline constexpr uintptr_t CurrentTextBox = 0x48;
    }

    namespace Workspace {
         inline constexpr uintptr_t CurrentCamera = 0x4a8;
         inline constexpr uintptr_t DistributedGameTime = 0x4c8;
         inline constexpr uintptr_t ReadOnlyGravity = 0x9f8;
         inline constexpr uintptr_t World = 0x408;
    }

    namespace World {
         inline constexpr uintptr_t AirProperties = 0x228;
         inline constexpr uintptr_t FallenPartsDestroyHeight = 0x204;
         inline constexpr uintptr_t Gravity = 0x210;
         inline constexpr uintptr_t Primitives = 0x298;
         inline constexpr uintptr_t worldStepsPerSec = 0x870;
    }

}

]==]
pcall(Y, b)
pcall(
  function()
    if isfile("fisch_offsets.json") then
      local H = HttpService:JSONDecode(readfile("fisch_offsets.json"))
      for H, r in pairs(H) do
        if Offsets[H] ~= nil and type(r) == "number" then
          Offsets[H] = r
        end
      end
    end
  end
)
local function a(H)
  if not H or H <= 4096 then
    return nil
  end
  local r, c = pcall(memory_read, "uintptr_t", H)
  c = r and tonumber(c) or nil
  return c and c > 4096 and c or nil
end
local function N(H)
  if not H or H <= 4096 then
    return 0
  end
  local r, c = pcall(memory_read, "float", H)
  return r and tonumber(c) or 0
end
local function V(H)
  if not H or H <= 4096 then
    return 0
  end
  local r, c = pcall(memory_read, "int32", H)
  if not r then
    r, c = pcall(memory_read, "int", H)
  end
  return r and tonumber(c) or 0
end
local function y(H)
  if not H or H <= 4096 then
    return 0
  end
  local r, c = pcall(memory_read, "byte", H)
  return r and tonumber(c) or 0
end
local function P(H)
  if not H then
    return nil
  end
  local r, c = pcall(
    function()
      return H["Address"]
    end
  )
  c = r and c and tonumber(c) or nil
  return c and c > 4096 and c or nil
end
local function B(H)
  if not H then
    return ""
  end
  local r = V(H + Offsets["StringLength"])
  if r <= 0 or r > 1000 then
    return ""
  end
  local c = H
  if r > 15 then
    c = a(H)
  end
  if not c then
    return ""
  end
  local m, S = pcall(memory_read, "string", c)
  return m and type(S) == "string" and S or ""
end
local function w(H)
  if not H then
    return ""
  end
  local r, c = pcall(
    function()
      return H["Text"]
    end
  )
  if r and (type(c) == "string" and (c ~= "" and not c:lower():find("failed to fetch", 1, true))) then
    return c
  end
  local m = P(H)
  local S = m and B(m + Offsets["TextLabelText"]) or ""
  if S ~= "" and not S:lower():find("failed to fetch", 1, true) then
    return S
  end
  return r and type(c) == "string" and c or ""
end
local function q(H, r, c)
  if type(H) ~= "number" then
    return false
  end
  if H ~= H or H == math["huge"] or H == -math["huge"] then
    return false
  end
  if r and H < r then
    return false
  end
  if c and H > c then
    return false
  end
  return true
end
local function J(H, r)
  if not H then
    return nil
  end
  local c, m = pcall(H["FindFirstChild"], H, r)
  return c and m or nil
end
local function Q(H)
  if not H then
    return {}
  end
  local r, c = pcall(H["GetChildren"], H)
  return r and c or ({})
end
local function O()
  local H = getLocalPlayer()
  if not H then
    return nil
  end
  return H:FindFirstChildOfClass("PlayerGui") or J(H, "PlayerGui")
end
local function s()
  local H = getLocalPlayer()
  if not H then
    return {}
  end
  local r, c = {}, {}
  local function m(H)
    if H and not c[H] then
      c[H] = true
      r[#r + 1] = H
    end
  end
  m(H["Character"])
  m(J(Workspace, H["Name"]))
  return r
end
local function g()
  local H = getLocalPlayer()
  local r = H and (H["Character"] or J(Workspace, H["Name"]))
  return r and J(r, "HumanoidRootPart")
end
local function R()
  local H = g()
  local r, c = pcall(
    function()
      return H and H["Position"]
    end
  )
  return r and c or nil
end
local function t()
  if type(isrbxactive) ~= "function" then
    return true
  end
  local H, r = pcall(isrbxactive)
  return not H or r ~= false
end
local function L()
  return Players and Players["LocalPlayer"]
end
local Z = {}
do
  pcall(mouse1release)
  if type(memory_read) ~= "function" then
  end
  local H = {
    ["mode"] = "rod";
    ["castMode"] = "short";
    ["hybridCastStyle"] = "Normal";
    ["hybridCastPower"] = 92,
    ["castShortHoldMs"] = 300,
    ["castPowerCustom"] = 96,
    ["noShakeTimeoutMs"] = 10000;
    ["castTimeoutMs"] = 12000;
    ["postCastDelayMs"] = 150,
    ["postLostDelayMs"] = 10;
    ["castOnTimeout"] = true;
    ["shakeIntervalMs"] = 15,
    ["completionThreshold"] = 99,
    ["equipKey"] = "T";
    ["stabGuiName"] = "stab",
    ["stabIntervalMs"] = 0,
    ["stabHoldMs"] = 0;
    ["stabStartRight"] = false;
    ["stabTimeoutMs"] = 60000,
    ["gunGuiName"] = "harpoonMinigame",
    ["gunDelayMs"] = 0;
    ["gunSettleMs"] = 45,
    ["gunHoldMs"] = 40
  }
  local c = {"rod", "spear"; "gun"}
  local function m(H)
    H = tostring(H or "")
    return H:sub(1, 1):upper() .. H:sub(2)
  end
  local S = {["playerGui"] = 5000; ["stab"] = 200, ["step"] = 8; ["stepAt"] = 0}
  local U = "https://offsets.imtheo.lol/offsets.hpp"
  local v = {["ScreenGuiEnabled"] = 1204; ["FrameVisible"] = 1437}
  local function X(H, r, c)
    local m = H:match("namespace%s+" .. r .. "%s*{(.-)\n%s*}")
    if not m then
      return nil
    end
    local S = m:match(c .. "%s*=%s*(0x%x+)") or m:match(c .. "%s*=%s*(%d+)")
    return S and tonumber(S) or nil
  end
  local function D()
    local H = b
    if type(H) ~= "string" or #H == 0 then
      if type(game["HttpGet"]) ~= "function" then
        return
      end
      local r, c = pcall(
        function()
          return game:HttpGet(U)
        end
      )
      if not r or type(c) ~= "string" or #c == 0 then
        return
      end
      H = c
    end
    local r = {
      ["ScreenGuiEnabled"] = X(H, "GuiObject", "ScreenGui_Enabled"),
      ["FrameVisible"] = X(H, "GuiObject", "Visible")
    }
    for H, r in pairs(r) do
      if r and r >= 64 then
        v[H] = r
      end
    end
  end
  pcall(D)
  local function A(H)
    return type(H) == "number" and (H == H and (H ~= math["huge"] and H ~= -math["huge"]))
  end
  local function Y(H, r)
    return function(c)
      if not c or c <= 4096 then
        return r
      end
      local m, S = pcall(memory_read, H, c)
      return m and tonumber(S) or r
    end
  end
  local a = Y("byte", 0)
  local function N(H, r)
    return H[r]
  end
  local function V(H)
    if not H then
      return nil
    end
    local r, c = pcall(N, H, "Address")
    c = r and c and tonumber(c) or nil
    return c and c > 4096 and c or nil
  end
  local function y(H)
    if not H then
      return false
    end
    local r, c = pcall(N, H, "Parent")
    return r and c ~= nil
  end
  local function P(H, r, c, m)
    if not y(H) then
      return false
    end
    local S, U = pcall(N, H, c)
    if S and type(U) == "boolean" then
      return U
    end
    r = V(H)
    if not r then
      return true
    end
    return a(r + m) ~= 0
  end
  local function B(H, r)
    return P(H, r, "Enabled", v["ScreenGuiEnabled"])
  end
  local function q(H, r)
    return P(H, r, "Visible", v["FrameVisible"])
  end
  local function J(H, r)
    if not H then
      return nil
    end
    local c, m = pcall(H["FindFirstChild"], H, r)
    return c and m or nil
  end
  local function Q(H)
    if not H then
      return {}
    end
    local r, c = pcall(H["GetChildren"], H)
    return r and c or ({})
  end
  local O = {["playerGui"] = nil; ["playerGuiAt"] = 0}
  local function s(H)
    if O["playerGui"] and H - O["playerGuiAt"] < S["playerGui"] then
      return O["playerGui"]
    end
    local r = L()
    local c = nil
    if r then
      local H, m = pcall(r["FindFirstChildOfClass"], r, "PlayerGui")
      c = H and m or J(r, "PlayerGui")
    end
    O["playerGui"] = c
    O["playerGuiAt"] = H
    return c
  end
  local g = {}
  local R = {}
  local t = 20
  local function f(H)
    for r, c in pairs(g) do
      if H >= c then
        g[r] = nil
        keyrelease(r)
      end
    end
  end
  local function F()
    f(math["huge"])
  end
  local function z(H, r, c)
    c = c or tick() * 1000
    if g[H] then
      return false
    end
    local m = R[H]
    if m and c < m then
      return false
    end
    r = r or 25
    keypress(H)
    g[H] = c + r
    R[H] = c + r + t
    return true
  end
  local W = type(iskeypressed) == "function"
  local u = type(isrbxactive) == "function"
  if not W then
    notify("iskeypressed() unavailable - hotkeys cannot work.", "", 6)
  end
  local function p()
    if not u then
      return true
    end
    return isrbxactive() ~= false
  end
  local I = type(mouse2press) == "function" and type(mouse2release) == "function"
  local h = false
  local T = false
  local M = false
  local e = true
  local G = true
  local function C()
    if h and e then
      return true
    end
    h = true
    local H, r = pcall(mouse1press)
    e = H and r ~= false
    return e, not e and tostring(r) or nil
  end
  local function i()
    if not h then
      return
    end
    h = false
    e = true
    pcall(mouse1release)
  end
  local function l()
    if not I or M and G then
      return
    end
    M = true
    G = pcall(mouse2press) and true or false
  end
  local function d()
    if not M then
      return
    end
    M = false
    G = true
    pcall(mouse2release)
  end
  local function o()
    i()
    d()
    if T then
      T = false
      pcall(mouse2release)
    end
  end
  local j = type(mousemoveabs) == "function" or type(setcursorpos) == "function"
  local function K(H, r)
    if not j then
      return false
    end
    local c = type(mousemoveabs) == "function" and mousemoveabs or setcursorpos
    local m, S = pcall(c, math["floor"](H + .5), math["floor"](r + .5))
    return m and S ~= false
  end
  local E = {
    ["phase"] = "OFF",
    ["castStartedAt"] = 0;
    ["castPressAt"] = 0;
    ["castReleasedAt"] = 0,
    ["castBarSeen"] = false,
    ["castArmed"] = false,
    ["castThreshold"] = 90;
    ["castWaitTimeoutMs"] = 15000;
    ["castChargeLastPct"] = nil,
    ["castChargeMotionAt"] = 0,
    ["lastReelCaught"] = false;
    ["lastShakedAt"] = 0,
    ["shakeCount"] = 0,
    ["shakingIntervalMs"] = 25;
    ["shakeSeen"] = false;
    ["maxProgress"] = 0,
    ["reelDoneCount"] = 0;
    ["doneAt"] = 0;
    ["caught"] = 0,
    ["lost"] = 0;
    ["timeouts"] = 0,
    ["stabs"] = 0
  }
  local x = {
    ["gui"] = nil;
    ["guiAddr"] = nil,
    ["guiClass"] = nil;
    ["at"] = 0,
    ["ignoredAddr"] = nil;
    ["running"] = false,
    ["startedAt"] = 0,
    ["pending"] = nil;
    ["releaseAt"] = 0;
    ["nextPressAt"] = 0;
    ["right"] = false,
    ["taps"] = 0
  }
  local function k(r, c)
    if not c and r - x["at"] < S["stab"] then
      return
    end
    x["at"] = r
    local m = s(r)
    local U = m and J(m, H["stabGuiName"]) or nil
    if not U then
      x["gui"], x["guiAddr"], x["guiClass"] = nil, nil, nil
      x["ignoredAddr"] = nil
      return
    end
    local v, X = pcall(N, U, "ClassName")
    x["gui"], x["guiAddr"] = U, V(U)
    x["guiClass"] = v and X or nil
  end
  local function Hn(H)
    k(H)
    if not x["gui"] then
      return false
    end
    if x["ignoredAddr"] and x["guiAddr"] == x["ignoredAddr"] then
      return false
    end
    if x["guiClass"] == "ScreenGui" then
      return B(x["gui"], x["guiAddr"])
    end
    return q(x["gui"], x["guiAddr"])
  end
  local function rn()
    local H = x["pending"]
    x["pending"] = nil
    if H == 2 then
      d()
    elseif H == 1 then
      i()
    end
  end
  local function cn(r)
    local c = x["right"] and I and 2 or 1
    if x["pending"] then
      if r < x["releaseAt"] then
        return
      end
      local H = x["pending"]
      rn()
      if H == c then
        return
      end
    end
    if r < x["nextPressAt"] then
      return
    end
    local m = c == 2
    if m then
      x["pending"] = 2
      l()
    else
      x["pending"] = 1
      C()
    end
    x["taps"] = x["taps"] + 1
    x["right"] = not x["right"]
    x["releaseAt"] = r + H["stabHoldMs"]
    x["nextPressAt"] = r + H["stabIntervalMs"]
  end
  local function mn(r)
    x["running"] = true
    x["startedAt"] = r
    x["taps"] = 0
    x["pending"] = nil
    x["releaseAt"] = 0
    x["nextPressAt"] = 0
    x["right"] = H["stabStartRight"] and true or false
    o()
  end
  local function Sn(H, r)
    x["running"] = false
    x["pending"] = nil
    o()
    if r then
      E["stabs"] = E["stabs"] + 1
    end
  end
  local function Un(r)
    if not p() then
      if x["pending"] then
        rn()
      end
      return
    end
    local c = Hn(r)
    if c then
      if not x["running"] then
        mn(r)
      end
    elseif x["running"] then
      Sn(r, true)
      return
    else
      return
    end
    if r - x["startedAt"] > H["stabTimeoutMs"] then
      x["ignoredAddr"] = x["guiAddr"]
      Sn(r, false)
      return
    end
    cn(r)
  end
  local vn = false
  local function Xn(H)
    H = H and true or false
    if H == vn then
      return
    end
    vn = H
    E["phase"] = "OFF"
    if H and type(setrobloxinput) == "function" then
      pcall(setrobloxinput, true)
    end
    if not H then
      o()
    end
  end
  local function nn(r)
    local m = c[r]
    if not m or m == H["mode"] then
      return false
    end
    if vn then
      Xn(false)
    end
    H["mode"] = m
    return true
  end
  local Dn = {["ImageButton"] = true, ["TextButton"] = true}
  local An = {["pull"] = true, ["darkpull"] = true}
  local Yn = {
    ["stage"] = "SEEK",
    ["actAt"] = 0;
    ["pressedAt"] = 0;
    ["node"] = nil,
    ["root"] = nil,
    ["nodeParent"] = nil;
    ["gui"] = nil,
    ["guiAt"] = -math["huge"];
    ["scanAt"] = -math["huge"];
    ["aimX"] = nil;
    ["aimY"] = nil,
    ["movedAt"] = 0,
    ["completed"] = {};
    ["geometry"] = {};
    ["scanCursors"] = {};
    ["wantAddr"] = nil;
    ["warnedNoMove"] = false,
    ["reason"] = "waiting for PULL"
  }
  local function Nn(H, r)
    if not y(H) then
      return false
    end
    local c, m = pcall(
      function()
        return H[(r or H["ClassName"] == "ScreenGui") and "Enabled" or "Visible"]
      end
    )
    return not (c and m == false)
  end
  local function yn(H)
    if not Dn[H["ClassName"]] then
      return false
    end
    local r = tostring(H["Name"] or ""):lower():gsub("[^%a]", "")
    if not An[r] then
      return false
    end
    local c = J(H, "title")
    if c then
      if not Nn(c) then
        return false
      end
    elseif H["ClassName"] ~= "TextButton" then
      return false
    end
    local m = w(c or H):upper():gsub("[^%a]", "")
    return m:sub(1, 4) == "PULL"
  end
  local function Pn(H, r)
    if H == r then
      return true
    end
    local c, m = V(H), V(r)
    return c ~= nil and c == m
  end
  local function Bn(H, r)
    local function c(H)
      local r, c, m, S, U = pcall(
        function()
          local r, c = H["AbsolutePosition"], H["AbsoluteSize"]
          local m, S = c and c["X"] or 0, c and c["Y"] or 0
          if m <= 4 or S <= 4 then
            local r = H["Size"]
            local c = H["Parent"]["AbsoluteSize"]
            m = r["X"]["Offset"] + r["X"]["Scale"] * c["X"]
            S = r["Y"]["Offset"] + r["Y"]["Scale"] * c["Y"]
          end
          return r["X"], r["Y"], m, S
        end
      )
      if r and (A(c) and (A(m) and (A(S) and (A(U) and (S > 4 and (U > 4 and (S < 8000 and U < 8000))))))) then
        return c, m, S, U
      end
    end
    local m, S, U, v = c(r)
    if m then
      return m, S, U, v
    end
    local X = J(r, "title")
    if X and Nn(X) then
      local H, m, S, U = c(X)
      if H then
        return H, m, S, U
      end
      local v = w(X):upper():gsub("[^%a]", "")
      if v:sub(1, 4) == "PULL" then
        local H, c, m, S, U = pcall(
          function()
            local H, c = X["AbsolutePosition"], r["AbsolutePosition"]
            return H["X"], H["Y"], c["X"], c["Y"]
          end
        )
        if H and (A(c) and (A(m) and (A(S) and A(U)))) then
          local H = math["sqrt"]((c - S) ^ 2 + (m - U) ^ 2)
          local v = V(r) or r
          local X = Yn["geometry"][v]
          if not X then
            X = {["peak"] = H}
            Yn["geometry"][v] = X
          end
          X["peak"] = math["max"](X["peak"], H)
          local n = H < X["peak"] * .8
          if H <= 2 or n then
            return nil
          end
          return c, m, math["min"](32, H * 2), math["min"](16, H)
        end
      end
    end
    return nil
  end
  local function wn(r)
    if r - Yn["guiAt"] < 100 and (Yn["gui"] and y(Yn["gui"])) then
      return Yn["gui"]
    end
    if r - Yn["guiAt"] < 100 and not Yn["gui"] then
      return nil
    end
    Yn["guiAt"] = r
    local c = s(r)
    Yn["gui"] = c and (J(c, H["gunGuiName"]) or J(c, "HarpoonMinigame") or J(c, "HarpoonGunMobile"))
    return Yn["gui"]
  end
  local function qn(H)
    local r = wn(H)
    if not r or not Nn(r, r["ClassName"] == "ScreenGui") then
      Yn["reason"] = r and "harpoon UI is hidden" or "harpoon UI not found"
      Yn["node"], Yn["root"] = nil, nil
      Yn["completed"], Yn["geometry"], Yn["scanCursors"] = {}, {}, {}
      return nil, nil
    end
    local c = J(r, "safezone") or J(r, "container") or r
    if not Nn(c, c["ClassName"] == "ScreenGui") then
      Yn["reason"] = "harpoon container is hidden"
      Yn["node"], Yn["root"], Yn["completed"], Yn["geometry"], Yn["scanCursors"] = nil, nil, {}, {}, {}
      return nil, nil
    end
    if not Pn(c, Yn["root"]) then
      Yn["completed"], Yn["geometry"], Yn["scanCursors"] = {}, {}, {}
    end
    local m = Yn["node"]
    if m and (Pn(c, Yn["root"]) and (Pn(m["Parent"], Yn["nodeParent"]) and (Nn(Yn["nodeParent"]) and (Nn(m) and yn(m))))) then
      local r, c, S, U = Bn(H, m)
      local v = V(m) or m
      if r and not Yn["completed"][v] then
        return v, {["cx"] = r + S * .5, ["cy"] = c + U * .5; ["x"] = r, ["y"] = c, ["w"] = S; ["h"] = U}
      end
    end
    Yn["node"] = nil
    if Pn(c, Yn["root"]) and H - Yn["scanAt"] < 25 then
      return nil, nil
    end
    Yn["root"], Yn["scanAt"] = c, H
    Yn["reason"] = "waiting for a live PULL button"
    local S, U, v = {{["node"] = c; ["depth"] = 0}}, 1, 0
    while U <= #S and (U <= 8 and v < 64) do
      local r = S[U]
      U = U + 1
      local c = Q(r["node"])
      local m = V(r["node"]) or r["node"]
      local X = Yn["scanCursors"][m] or 0
      for U = 1, math["min"](#c, 32, 64 - v), 1 do
        local n = (X + U - 1) % #c + 1
        Yn["scanCursors"][m] = n
        local D = c[n]
        v = v + 1
        local A = V(D) or D
        local Y = tostring(D["Name"] or ""):lower()
        if Y ~= "buttontemplates" and (Y ~= "templates" and (Y ~= "slashcontainer" and Nn(D))) then
          if yn(D) then
            if not Yn["completed"][A] then
              local c, m, S, U = Bn(H, D)
              if c then
                Yn["node"], Yn["nodeParent"] = D, r["node"]
                return A, {["cx"] = c + S * .5; ["cy"] = m + U * .5, ["x"] = c, ["y"] = m, ["w"] = S, ["h"] = U}
              end
              Yn["reason"] = "PULL found, but its size is unreadable"
            end
          end
          if not Dn[D["ClassName"]] and (r["depth"] < 3 and (#S < 8 and (D["ClassName"] == "Frame" or D["ClassName"] == "Folder" or D["ClassName"] == "CanvasGroup" or D["ClassName"] == "ScrollingFrame"))) then
            S[#S + 1] = {["node"] = D; ["depth"] = r["depth"] + 1}
          end
        end
      end
    end
    return nil, nil
  end
  local function Jn(H, r)
    if Yn["aimX"] then
      local r = (H["cx"] - Yn["aimX"]) / math["max"](2, H["w"] * .25)
      local c = (H["cy"] - Yn["aimY"]) / math["max"](2, H["h"] * .25)
      if r * r + c * c <= 1 then
        return true
      end
    end
    if not K(H["cx"], H["cy"]) then
      Yn["reason"] = "cursor move failed"
      return false
    end
    Yn["aimX"], Yn["aimY"], Yn["movedAt"] = H["cx"], H["cy"], r
    return true
  end
  local function Qn()
    local H, r = pcall(
      function()
        return game:GetService("UserInputService"):GetMouseLocation()
      end
    )
    if H and (r and (A(r["X"]) and A(r["Y"]))) then
      return r["X"], r["Y"]
    end
    return nil, nil
  end
  local function On(r)
    if not p() then
      i()
      Yn["stage"], Yn["aimX"], Yn["aimY"] = "SEEK", nil, nil
      return
    end
    if Yn["stage"] == "HOLD" then
      if r >= Yn["actAt"] then
        i()
        Yn["stage"], Yn["node"], Yn["aimX"], Yn["aimY"] = "SEEK", nil, nil, nil
      else
        return
      end
    end
    if not j then
      if not Yn["warnedNoMove"] then
        Yn["warnedNoMove"] = true
        notify("mousemoveabs()/setcursorpos() missing - gun mode cannot aim.", "", 6)
      end
      return
    end
    local c, m = qn(r)
    if not c then
      Yn["stage"], Yn["aimX"], Yn["aimY"] = "SEEK", nil, nil
      return
    end
    if Yn["stage"] ~= "AIM" or c ~= Yn["wantAddr"] then
      Yn["stage"], Yn["wantAddr"] = "AIM", c
      Yn["aimX"], Yn["aimY"] = nil, nil
      Yn["actAt"] = r + math["max"](16, H["gunSettleMs"])
    end
    if not Jn(m, r) then
      return
    end
    if r < Yn["actAt"] or r - Yn["movedAt"] < 16 then
      Yn["reason"] = "aiming at PULL"
      return
    end
    if Yn["pressedAt"] > 0 and r - Yn["pressedAt"] < H["gunDelayMs"] then
      return
    end
    local S, U = Qn()
    if S then
      local H, r = (S - m["cx"]) / (m["w"] * .4), (U - m["cy"]) / (m["h"] * .4)
      if H * H + r * r > 1 then
        Yn["reason"] = string["format"]("cursor off PULL: cursor %.0f,%.0f target %.0f,%.0f", S, U, m["cx"], m["cy"])
        Yn["aimX"], Yn["aimY"] = nil, nil
        return
      end
    end
    local v, X
    if type(mouse1click) == "function" then
      local H, r = pcall(mouse1click)
      v = H and r ~= false
      if not v then
        X = tostring(r)
      end
    else
      v, X = C()
    end
    if not v then
      i()
      Yn["reason"] = "PULL press failed: " .. tostring(X)
      return
    end
    Yn["reason"] = "PULL press sent"
    Yn["completed"][c] = true
    Yn["pressedAt"], Yn["stage"] = r, "HOLD"
    Yn["actAt"] = r + math["max"](16, H["gunHoldMs"])
  end
  local sn = {["spear"] = Un; ["gun"] = On}
  local function gn()
    local r = tick() * 1000
    f(r)
    if not vn then
      return
    end
    if r - S["stepAt"] < S["step"] then
      return
    end
    S["stepAt"] = r
    local c = sn[H["mode"]]
    if not c then
      return
    end
    local m, U = pcall(c, r)
    if not m then
      if tostring(U) ~= Yn["lastErr"] then
        Yn["lastErr"] = tostring(U)
      end
      o()
    end
  end
  local Rn
  local tn = {
    ["CloseThreshold"] = .008;
    ["DerivativeGain"] = .55;
    ["EdgeBoundary"] = .06;
    ["NeutralDutyCycle"] = .5,
    ["PredictionStrength"] = 7.5;
    ["ProportionalGain"] = .45;
    ["Resilience"] = 0;
    ["VelocityDamping"] = 34
  }
  local function Ln()
    if Rn then
      return Rn
    end
    Rn = (function(H, c, m)
      local S = "https://offsets.imtheo.lol/offsets.hpp"
      local U = {
        ["FramePositionX"] = 1296;
        ["FrameSizeX"] = 1328;
        ["ScreenGuiEnabled"] = 1220;
        ["FrameVisible"] = 1453
      }
      local function v(H, r, c)
        local m = H:match("namespace%s+" .. r .. "%s*{(.-)\n%s*}")
        if not m then
          return nil
        end
        local S = m:match(c .. "%s*=%s*(0x%x+)") or m:match(c .. "%s*=%s*(%d+)")
        return S and tonumber(S) or nil
      end
      local function X()
        local H = b
        if type(H) ~= "string" or #H == 0 then
          if type(game["HttpGet"]) ~= "function" then
            return
          end
          local r, c = pcall(
            function()
              return game:HttpGet(S)
            end
          )
          if not r or type(c) ~= "string" or #c == 0 then
            return
          end
          H = c
        end
        local r = {
          ["FramePositionX"] = v(H, "GuiObject", "Position"),
          ["FrameSizeX"] = v(H, "GuiObject", "Size"),
          ["ScreenGuiEnabled"] = v(H, "GuiObject", "ScreenGui_Enabled");
          ["FrameVisible"] = v(H, "GuiObject", "Visible")
        }
        for H, r in pairs(r) do
          if r then
            U[H] = r
          end
        end
      end
      pcall(X)
      local function D()
        return Players["LocalPlayer"]
      end
      local function A(H)
        if not H or H <= 4096 then
          return 0
        end
        local r, c = pcall(memory_read, "float", H)
        return r and tonumber(c) or 0
      end
      local function Y(H)
        if not H or H <= 4096 then
          return 0
        end
        local r, c = pcall(memory_read, "int32", H)
        if not r then
          r, c = pcall(memory_read, "int", H)
        end
        return r and tonumber(c) or 0
      end
      local function a(H)
        if not H or H <= 4096 then
          return 0
        end
        local r, c = pcall(memory_read, "byte", H)
        return r and tonumber(c) or 0
      end
      local function N(H)
        if not H then
          return nil
        end
        local r, c = pcall(
          function()
            return H["Address"]
          end
        )
        c = r and c and tonumber(c) or nil
        return c and c > 4096 and c or nil
      end
      local function V(H)
        local r = N(H)
        if not r then
          return 0, 0, 0, 0
        end
        local c = r + U["FramePositionX"]
        return A(c + 0), Y(c + 4), A(c + 8), Y(c + 12)
      end
      local function y(H)
        local r = N(H)
        if not r then
          return 0, 0, 0, 0
        end
        local c = r + U["FrameSizeX"]
        return A(c + 0), Y(c + 4), A(c + 8), Y(c + 12)
      end
      local function P(H)
        if not H then
          return false
        end
        local r, c = pcall(
          function()
            return H["Enabled"]
          end
        )
        if r and type(c) == "boolean" then
          return c
        end
        local m = N(H)
        if not m then
          return true
        end
        return a(m + U["ScreenGuiEnabled"]) ~= 0
      end
      local function B(H)
        if not H then
          return false
        end
        local r, c = pcall(
          function()
            return H["Visible"]
          end
        )
        if r and type(c) == "boolean" then
          return c
        end
        local m = N(H)
        if not m then
          return true
        end
        return a(m + U["FrameVisible"]) ~= 0
      end
      local function w(H)
        return type(H) == "number" and (H == H and (H ~= math["huge"] and H ~= -math["huge"]))
      end
      local function q(H, r)
        if not H then
          return nil
        end
        local c, m = pcall(H["FindFirstChild"], H, r)
        return c and m or nil
      end
      local function J(H)
        if not H then
          return {}
        end
        local r, c = pcall(H["GetChildren"], H)
        return r and c or ({})
      end
      local function Q()
        local H = D()
        if not H then
          return nil
        end
        return H:FindFirstChildOfClass("PlayerGui") or q(H, "PlayerGui")
      end
      local function O()
        local H = D()
        if not H then
          return nil
        end
        return H["Character"] or workspace and q(workspace, H["Name"])
      end
      local function s(H, r)
        if not H then
          return nil
        end
        local c, m = {H}, 1
        while m <= #c do
          local H = c[m]
          m = m + 1
          for H, m in ipairs(J(H)) do
            if m["Name"] == r and m["ClassName"] == "Frame" then
              return m
            end
            c[#c + 1] = m
          end
          if m > 8192 then
            return nil
          end
        end
        return nil
      end
      local g = {["Enter"] = 13, ["F1"] = 112}
      local function R(H, r)
        keypress(H)
        task["spawn"](
          function()
            wait((r or 25) / 1000)
            keyrelease(H)
          end
        )
      end
      local function t()
        R(g["Enter"], 20)
      end
      local function L(H)
        local r = tostring(H or "")
        local c = tonumber(r)
        if c and (c >= 0 and c <= 9) then
          return 48 + c
        end
        if #r == 1 then
          local H = r:upper():byte()
          if H >= 65 and H <= 90 then
            return H
          end
        end
        return nil
      end
      local function Z(H)
        local r = L(H)
        if not r then
          return
        end
        R(r, 25)
      end
      local function f()
        if type(isrbxactive) ~= "function" then
          return true
        end
        local H, r = pcall(isrbxactive)
        return not H or r ~= false
      end
      local F = false
      local function z()
        if F then
          return
        end
        mouse1press()
        F = true
      end
      local function W()
        if F then
          mouse1release()
          F = false
        end
        if T then
          mouse2release()
          T = false
        end
      end
      local function u(H)
        if H == 1 then
          z()
        elseif I and not T then
          mouse2press()
          T = true
        end
      end
      local function p(H)
        if H == 1 then
          if F then
            mouse1release()
            F = false
          end
        elseif T then
          mouse2release()
          T = false
        end
      end
      local function h()
        local H = O()
        if not H then
          return false
        end
        for H, r in ipairs(J(H)) do
          if r["ClassName"] == "Tool" then
            return true
          end
        end
        return false
      end
      local function M()
        if h() then
          return
        end
        if H["equipKey"] then
          Z(H["equipKey"])
        end
      end
      local function e()
        local H = Q()
        if not H then
          return nil
        end
        return q(H, "reel")
      end
      local function G()
        local H = e()
        if not H or not P(H) then
          return nil
        end
        local r = q(H, "bar")
        if not r then
          return nil
        end
        local c = q(r, "fish")
        local m = q(r, "playerbar")
        if not (c and m) then
          return nil
        end
        return {["bar"] = r; ["fish"] = c; ["playerbar"] = m}
      end
      local function C(H)
        H = H or G()
        if not H then
          c["ignoredReelBar"], c["ignoredReelBarAddr"] = nil, nil
          return false
        end
        if c["ignoredReelBar"] or c["ignoredReelBarAddr"] then
          local r = N(H["bar"])
          if r and r == c["ignoredReelBarAddr"] or H["bar"] == c["ignoredReelBar"] then
            return false
          end
          c["ignoredReelBar"], c["ignoredReelBarAddr"] = nil, nil
        end
        return H and (H["fish"] and (H["playerbar"] and true)) or false
      end
      local function i()
        local H = Q()
        local r = H and q(H, "shakeui")
        if not r or not P(r) then
          return false
        end
        local c = q(r, "safezone")
        local m = c and q(c, "button")
        if not m then
          return false
        end
        return B(c) and B(m)
      end
      local function l(H)
        local r = y(H)
        if not w(r) or r < -0.05 or r > 1.5 then
          return nil
        end
        return math["max"](0, math["min"](100, r * 100))
      end
      local function d(H)
        local r = H and H["bar"]
        if not r then
          local H = e()
          r = H and q(H, "bar")
        end
        if not r then
          return nil
        end
        local c = q(r, "progress")
        if not c then
          return nil
        end
        local m = q(c, "bar")
        if not m then
          return nil
        end
        return l(m)
      end
      local function o()
        local H = O()
        if not H then
          return nil
        end
        local r = q(H, "HumanoidRootPart")
        if not r then
          return nil
        end
        local c = q(r, "power")
        if not c then
          return nil
        end
        return s(c, "bar")
      end
      local function j(H)
        local r = N(H)
        if not r then
          return nil
        end
        local c = A(r + U["FrameSizeX"] + 8)
        if not w(c) or c < -0.05 or c > 1.5 then
          return nil
        end
        return math["max"](0, math["min"](100, c * 100))
      end
      local function K()
        if H["castMode"] == "custom" then
          return math["max"](1, math["min"](100, H["castPowerCustom"]))
        end
        return 90
      end
      local E = {}
      local function x()
        local H = Q()
        local r = workspace["CurrentCamera"]
        local m = r and r["ViewportSize"]["X"] or 1
        local function S(H)
          if not H or m <= 0 then
            return nil
          end
          local r, c = pcall(
            function()
              return H["AbsolutePosition"]["X"]
            end
          )
          if not r or type(c) ~= "number" or c ~= c then
            return nil
          end
          return c / m
        end
        local U = {}
        for H, r in ipairs(J(H)) do
          if r["Name"] == "reel" and P(r) then
            local H = q(r, "bar")
            local c = H and q(H, "fish")
            local m = H and q(H, "playerbar")
            local v = H and S(q(H, "licon"))
            local X = H and S(q(H, "ricon"))
            local n = S(c)
            local D = m and S(q(m, "left"))
            local A = m and S(q(m, "right"))
            local Y = D and A and (D + A) / 2 or m and S(q(m, "xboxcontrol")) or S(m)
            if v and (X and (n and (Y and X - v > .02))) then
              U[#U + 1] = {["left"] = v, ["bar"] = H, ["fishN"] = (n - v) / (X - v); ["barN"] = (Y - v) / (X - v)}
            end
          end
        end
        table["sort"](
          U,
          function(H, r)
            return H["left"] < r["left"]
          end
        )
        local v = {}
        for H, r in ipairs(U) do
          local c = false
          for H, m in ipairs(v) do
            if math["abs"](m["left"] - r["left"]) < .08 then
              c = true
              break
            end
          end
          if not c then
            v[#v + 1] = r
          end
        end
        if #v >= 2 then
          c["dualReelSeen"] = true
          for H = 1, 2, 1 do
            local r = N(v[H]["bar"]) or v[H]["bar"]
            if not E[r] then
              E[r] = H
            end
          end
        end
        for H, r in ipairs(v) do
          local c = N(r["bar"]) or r["bar"]
          r["button"] = E[c] or (H <= 2 and H or nil)
        end
        return v
      end
      local k = {["controls"] = {{}; {}}}
      function k.Reset(H)
        H["controls"] = {{}, {}}
      end
      function k.Update(c, H, r)
        local S = c["controls"][r]
        local U, v = H["fishN"], H["barN"]
        if v < m["EdgeBoundary"] then
          u(r)
          S["lb"] = v
          S["lf"] = U
          return
        end
        if v > 1 - m["EdgeBoundary"] then
          p(r)
          S["lb"] = v
          S["lf"] = U
          return
        end
        S["lb"] = S["lb"] or v
        S["lf"] = S["lf"] or U
        S["pwm"] = S["pwm"] or 0
        local X, n = v - S["lb"], U - S["lf"]
        S["lb"], S["lf"] = v, U
        local D = U - v
        local A = U - (v + X * m["PredictionStrength"] * (1 - m["Resilience"]))
        local Y = math["max"](0, math["abs"](D) - m["CloseThreshold"])
        local b = math["abs"](X) * 8
        local a = D * X > 0 and b >= Y
        if math["abs"](D) > m["CloseThreshold"] and (D * A > 0 and not a) then
          if D > 0 then
            u(r)
          else
            p(r)
          end
          return
        end
        local N, V = m["NeutralDutyCycle"]
        if a and b > 0 then
          local H = 1 - math["min"](1, Y / b)
          V = D > 0 and N * (1 - H) or N + (1 - N) * H
        else
          local H = m["ProportionalGain"] * D + m["DerivativeGain"] * n - m["VelocityDamping"] * X
          V = math["max"](0, math["min"](1, N + H))
        end
        S["pwm"] = S["pwm"] + V
        if S["pwm"] >= 1 then
          S["pwm"] = S["pwm"] - 1
          u(r)
        else
          p(r)
        end
      end
      c["castBarSeen"] = false
      c["completionReached"] = false
      c["reequipTapsLeft"] = 0
      c["reequipLastTapAt"] = 0
      c["powerPercent"] = ""
      c["progressPercent"] = ""
      local Hn
      local rn
      local function cn()
        if Hn then
          Hn["cancel"]()
        end
        E = {}
        c["dualReelSeen"] = false
        W()
        k:Reset()
        M()
        c["equipRetryAt"] = tick() * 1000 + 500
        c["castStartedAt"] = tick() * 1000
        c["castReleasedAt"] = 0
        c["castBarSeen"] = false
        c["castArmed"] = false
        c["castChargeLastPct"] = nil
        c["castChargeMotionAt"] = 0
        c["lastShakedAt"] = 0
        c["shakeCount"] = 0
        c["shakeSeen"] = false
        c["reequipTapsLeft"] = 0
        c["reequipLastTapAt"] = 0
        c["fishingLostAt"] = 0
        c["completionReached"] = false
        c["maxProgress"] = 0
        c["reelDoneCount"] = 0
        c["doneAt"] = 0
        c["powerPercent"] = ""
        c["progressPercent"] = ""
        c["castThreshold"] = K()
        c["castWaitTimeoutMs"] = math["max"](5000, H["castTimeoutMs"])
        c["shakingIntervalMs"] = H["shakeIntervalMs"]
        c["phase"] = C() and "FISHING" or (i() and "SHAKE" or "CASTING")
        c["shakeSeen"] = c["phase"] == "SHAKE"
        c["castPressAt"] = 0
        c["castHoldStart"] = nil
        if c["phase"] == "CASTING" and FischMacro["catchInfo"] then
          FischMacro["catchInfo"]["pending"] = nil
        end
      end
      local function mn(H)
        W()
        k:Reset()
        c["powerPercent"] = ""
        c["progressPercent"] = ""
        c["phase"] = H or "OFF"
      end
      local function Sn()
        c["timeouts"] = c["timeouts"] + 1
        if H["castOnTimeout"] then
          cn()
        else
          mn("OFF")
        end
      end
      Hn = {["available"] = nil; ["nextCheck"] = 0; ["castJob"] = nil; ["generation"] = 0}
      function Hn.refresh()
        if type(ishybridenabled) == "function" then
          local H, r = pcall(ishybridenabled)
          if H and r == false then
            Hn["available"], Hn["nextCheck"] = nil, tick() + 1
            c["hybridStatus"] = "enable Matcha Hybrid Mode for remote casting"
            return nil, c["hybridStatus"]
          end
        end
        if Hn["available"] ~= nil and tick() < Hn["nextCheck"] then
          return Hn["available"], Hn["available"] == false and "cast remote unavailable" or nil
        end
        Hn["nextCheck"] = tick() + 30
        local H, r, m = pcall(Hn["remote"], "RF/FishingRod/Cast")
        if not H or not r then
          Hn["available"] = nil
          Hn["nextCheck"] = tick() + 1
          c["hybridStatus"] = H and m or "remote lookup failed: " .. tostring(r)
          return nil, c["hybridStatus"]
        end
        if r["ClassName"] ~= "RemoteFunction" then
          Hn["available"] = nil
          Hn["nextCheck"] = tick() + 1
          c["hybridStatus"] = "fishing cast remote is " .. tostring(r["ClassName"])
          return nil, c["hybridStatus"]
        end
        Hn["available"] = true
        return true
      end
      function Hn.ready()
        if FischMacro["autoLegit"]["active"] or H["castMode"] ~= "hybrid" then
          return false
        end
        if tick() >= Hn["nextCheck"] then
          Hn["refresh"]()
        end
        return Hn["available"] == true
      end
      function Hn.remote(H)
        local r, c = pcall(
          function()
            return game:GetService("ReplicatedStorage")
          end
        )
        if not r or not c then
          r, c = pcall(
            function()
              return game["ReplicatedStorage"]
            end
          )
        end
        if not r or not c then
          return nil, "ReplicatedStorage unavailable"
        end
        local m = q(c, "packages")
        if not m then
          return nil, "ReplicatedStorage.packages missing"
        end
        local S = q(m, "Net")
        if not S then
          return nil, "ReplicatedStorage.packages.Net missing"
        end
        local U = q(S, H)
        if not U then
          return nil, "Net[" .. H .. "] missing"
        end
        return U
      end
      function Hn.cancel()
        Hn["generation"] = Hn["generation"] + 1
        Hn["castJob"] = nil
        Hn["rodWaitAt"] = nil
      end
      function Hn.rodState()
        for H, r in ipairs(J(O())) do
          if r["ClassName"] == "Tool" then
            local H = q(q(r, "values"), "state")
            if H then
              return tonumber(H["Value"])
            end
          end
        end
      end
      function Hn.cast()
        W()
        if Hn["castJob"] then
          return
        end
        if not Hn["ready"]() then
          c["powerPercent"] = "Hybrid access unavailable"
          c["hybridStatus"] = c["hybridStatus"] or "cast remote unavailable"
          return
        end
        if not h() then
          c["hybridStatus"] = "waiting for equipped rod"
          if f() and tick() * 1000 >= (c["equipRetryAt"] or 0) then
            M()
            c["equipRetryAt"] = tick() * 1000 + 500
          end
          Hn["rodWaitAt"] = nil
          return
        end
        local r = Hn["rodState"]()
        if r and r ~= 3 then
          local m = tick() * 1000
          Hn["rodWaitAt"] = Hn["rodWaitAt"] or m
          c["powerPercent"] = "waiting for rod (state " .. tostring(r) .. ")"
          c["hybridStatus"] = c["powerPercent"]
          if m - Hn["rodWaitAt"] >= c["castWaitTimeoutMs"] then
            Hn["cancel"]()
            if H["castOnTimeout"] then
              rn()
            else
              Sn()
            end
          end
          return
        end
        Hn["rodWaitAt"] = nil
        local m = Hn["remote"]("RF/FishingRod/Cast")
        if not m then
          c["powerPercent"] = "cast remote missing"
          c["hybridStatus"] = c["powerPercent"]
          if tick() * 1000 - c["castStartedAt"] >= c["castWaitTimeoutMs"] then
            Sn()
          end
          return
        end
        local S, U
        if H["hybridCastStyle"] == "Perfect" then
          S, U = 100, true
        elseif H["hybridCastStyle"] == "Short" then
          S, U = 8 + math["random"]() * 7, false
        else
          S = math["max"](1, math["min"](100, (tonumber(H["hybridCastPower"]) or 92) + (math["random"]() * 6 - 3)))
          U = S >= 91
        end
        local v = {["generation"] = Hn["generation"], ["sentAt"] = tick() * 1000}
        Hn["castJob"] = v
        c["hybridStatus"] = "waiting for cast response"
        c["powerPercent"] = string["format"]("%.1f", S)
        task["spawn"](
          function()
            if FischMacro["dead"] or Hn["castJob"] ~= v or Hn["generation"] ~= v["generation"] or (FischMacro["autoLegit"]["active"] or H["castMode"] ~= "hybrid") or c["phase"] ~= "CASTING" then
              return
            end
            local r, X = pcall(
              function()
                return m:InvokeServer(S, U)
              end
            )
            if FischMacro["dead"] or Hn["castJob"] ~= v or Hn["generation"] ~= v["generation"] or (FischMacro["autoLegit"]["active"] or H["castMode"] ~= "hybrid") or c["phase"] ~= "CASTING" then
              return
            end
            Hn["castJob"] = nil
            if r and X == true then
              c["hybridStatus"] = nil
              c["castReleasedAt"] = tick() * 1000
              c["lastShakedAt"] = 0
              c["phase"] = "CASTED"
            else
              c["hybridStatus"] = r and "cast returned " .. tostring(X) or "cast failed: " .. tostring(X)
              Sn()
            end
          end
        )
      end
      local function Un()
        c["progressPercent"] = ""
        c["castThreshold"] = K()
        if C() then
          W()
          c["fishingLostAt"] = 0
          c["phase"] = "FISHING"
          return
        end
        if i() then
          W()
          c["lastShakedAt"] = 0
          c["shakeSeen"] = true
          if c["castReleasedAt"] == 0 then
            c["castReleasedAt"] = tick() * 1000
          end
          c["phase"] = "SHAKE"
          return
        end
        if not FischMacro["autoLegit"]["active"] and H["castMode"] == "hybrid" then
          if Hn["castJob"] and tick() * 1000 - Hn["castJob"]["sentAt"] >= c["castWaitTimeoutMs"] then
            c["hybridStatus"] = "cast response timed out"
            Hn["cancel"]()
            Sn()
          else
            Hn["cast"]()
          end
          return
        end
        local r = tick() * 1000
        if not h() then
          W()
          c["castStartedAt"] = r
          c["castBarSeen"], c["castHoldStart"] = false, nil
          if r >= (c["equipRetryAt"] or 0) then
            M()
            c["equipRetryAt"] = r + 500
          end
          return
        end
        if c["castStartedAt"] == 0 then
          c["castStartedAt"] = r
        end
        if not c["castBarSeen"] then
          if o() then
            c["castBarSeen"] = true
            c["castHoldStart"] = r
            if not F then
              z()
            end
          else
            c["castPressAt"] = c["castPressAt"] or 0
            if F then
              local m = (FischMacro["autoLegit"]["active"] or H["castMode"] == "short") and r - c["castStartedAt"] >= 2000
              local S = FischMacro["autoLegit"]["active"] and 300 or H["castShortHoldMs"]
              if m and r - c["castPressAt"] >= S then
                W()
                c["castReleasedAt"] = r
                c["phase"] = "CASTED"
              elseif not m and r - c["castPressAt"] >= 180 then
                W()
                c["castPressAt"] = r
              end
            elseif r - c["castPressAt"] >= 30 then
              z()
              c["castPressAt"] = r
            end
            if r - c["castStartedAt"] >= c["castWaitTimeoutMs"] then
              Sn()
            end
            return
          end
        end
        if not F then
          z()
        end
        if FischMacro["autoLegit"]["active"] or H["castMode"] == "short" then
          c["powerPercent"] = "---"
          local m = FischMacro["autoLegit"]["active"] and 300 or H["castShortHoldMs"]
          if r - (c["castHoldStart"] or r) >= m then
            W()
            c["castReleasedAt"] = r
            c["phase"] = "CASTED"
          end
          return
        end
        local m = o()
        if not m then
          c["powerPercent"] = "---"
          local H = tick() * 1000 - c["castStartedAt"]
          if not c["castBarSeen"] and H >= 2000 then
            Sn()
            return
          end
          if H >= c["castWaitTimeoutMs"] then
            Sn()
          end
          return
        end
        c["castBarSeen"] = true
        local S = j(m)
        local U = tick() * 1000
        if S then
          c["powerPercent"] = string["format"]("%.1f", S)
          if not c["castArmed"] then
            local H = c["castChargeLastPct"] ~= nil and S > c["castChargeLastPct"] + .5
            if S < c["castThreshold"] or H then
              c["castArmed"] = true
            end
          end
          if c["castArmed"] and (S >= c["castThreshold"] and U - (c["castHoldStart"] or U) >= 150) then
            W()
            c["castReleasedAt"] = U
            c["phase"] = "CASTED"
            return
          end
        else
          c["powerPercent"] = "---"
        end
        local v = S ~= nil and (c["castChargeLastPct"] == nil or math["abs"](S - c["castChargeLastPct"]) >= .5)
        if v then
          c["castChargeMotionAt"] = U
        end
        c["castChargeLastPct"] = S
        if c["castChargeMotionAt"] == 0 then
          c["castChargeMotionAt"] = U
        end
        if c["castBarSeen"] and U - c["castChargeMotionAt"] >= 1200 then
          Sn()
          return
        end
        if U - c["castStartedAt"] >= c["castWaitTimeoutMs"] then
          Sn()
        end
      end
      local function vn()
        c["powerPercent"] = ""
        W()
        if c["castReleasedAt"] == 0 then
          c["castReleasedAt"] = tick() * 1000
        end
        if tick() * 1000 - c["castReleasedAt"] < H["postCastDelayMs"] then
          return
        end
        c["lastShakedAt"] = 0
        c["phase"] = "SHAKE"
      end
      rn = function()
        W()
        k:Reset()
        c["timeouts"] = c["timeouts"] + 1
        c["reequipTapsLeft"] = 2
        c["reequipLastTapAt"] = 0
        c["powerPercent"] = ""
        c["progressPercent"] = ""
        c["phase"] = "REEQUIP"
      end
      local function Xn()
        W()
        local r = tick() * 1000
        if c["reequipTapsLeft"] > 0 then
          if c["reequipLastTapAt"] == 0 or r - c["reequipLastTapAt"] >= 400 then
            Z(H["equipKey"])
            c["reequipTapsLeft"] = c["reequipTapsLeft"] - 1
            c["reequipLastTapAt"] = r
          end
          return
        end
        if r - c["reequipLastTapAt"] >= 600 then
          cn()
        end
      end
      local function nn()
        c["powerPercent"] = ""
        c["progressPercent"] = ""
        W()
        if C() then
          c["fishingLostAt"] = 0
          c["phase"] = "FISHING"
          return
        end
        local r = tick() * 1000
        if i() then
          c["shakeSeen"] = true
        end
        if c["lastShakedAt"] == 0 or r - c["lastShakedAt"] >= c["shakingIntervalMs"] then
          t()
          c["shakeCount"] = c["shakeCount"] + 1
          c["lastShakedAt"] = r
        end
        if not c["shakeSeen"] and (c["castReleasedAt"] > 0 and r - c["castReleasedAt"] >= H["noShakeTimeoutMs"]) then
          rn()
          return
        end
        if c["castReleasedAt"] > 0 and r - c["castReleasedAt"] >= c["castWaitTimeoutMs"] then
          cn()
        end
      end
      local function Dn()
        c["powerPercent"] = ""
        local r = G()
        if r and FischMacro["captureReelFish"] then
          pcall(FischMacro["captureReelFish"], r["bar"])
        end
        local m = d(r)
        local S = x()
        local U = m and m >= H["completionThreshold"]
        if #S >= 2 then
          U = true
          for r, c in ipairs(S) do
            local m = d({["bar"] = c["bar"]})
            if not m or m < H["completionThreshold"] then
              U = false
            end
          end
        end
        c["progressPercent"] = m and string["format"]("%.1f", m) or ""
        if m and m > (c["maxProgress"] or 0) then
          c["maxProgress"] = m
        end
        if U then
          c["completionReached"] = true
        end
        if r and C(r) then
          if c["completionReached"] then
            c["ignoredReelBar"] = r["bar"]
            c["ignoredReelBarAddr"] = N(r["bar"])
            c["caught"] = c["caught"] + 1
            c["lastReelCaught"] = true
            c["reelDoneCount"] = 1
            if FischMacro["recordFishCatch"] then
              pcall(FischMacro["recordFishCatch"], r["bar"])
            end
            W()
            k:Reset()
            mn("DONE")
            return
          end
          c["fishingLostAt"] = 0
          if FischMacro["instantReelEnabled"] and (FischMacro["instantReelEnabled"]() and not c["dualReelSeen"]) then
            W()
            k:Reset()
          elseif f() then
            local H = {}
            for r, c in ipairs(S) do
              local m = c["button"]
              if m and not H[m] then
                H[m] = true
                k:Update(c, m)
              end
            end
            for r = 1, 2, 1 do
              if not H[r] then
                p(r)
                k["controls"][r] = {}
              end
            end
          else
            W()
          end
          return
        end
        W()
        k:Reset()
        if c["completionReached"] or m and m >= H["completionThreshold"] then
          c["caught"] = c["caught"] + 1
          c["lastReelCaught"] = true
          c["reelDoneCount"] = 1
          if FischMacro["recordFishCatch"] then
            pcall(FischMacro["recordFishCatch"], r and r["bar"])
          end
        else
          c["lastReelCaught"] = false
          c["lost"] = c["lost"] + 1
        end
        mn("DONE")
      end
      local function An()
        if C() then
          c["doneAt"] = 0
          c["phase"] = "FISHING"
          return
        end
        local r = tick() * 1000
        if c["doneAt"] == 0 then
          c["doneAt"] = r
        end
        local m = c["lastReelCaught"] and 0 or H["postLostDelayMs"]
        if r - c["doneAt"] < m then
          return
        end
        cn()
      end
      local Yn = {
        ["CASTING"] = Un,
        ["CASTED"] = vn;
        ["SHAKE"] = nn,
        ["REEQUIP"] = Xn;
        ["FISHING"] = Dn;
        ["DONE"] = An
      }
      local Nn = false
      local yn = 0
      local function Pn(H)
        H = H and true or false
        if H == Nn then
          return
        end
        Nn = H
        Hn["cancel"]()
        yn = 0
        c["phase"] = "OFF"
        if H then
          if type(setrobloxinput) == "function" then
            pcall(setrobloxinput, true)
          end
          pcall(mouse1release)
          F = false
          k:Reset()
        else
          W()
          pcall(mouse1release)
          F = false
        end
      end
      local function Bn()
        if not Nn then
          return
        end
        if not FischMacro["autoLegit"]["active"] and H["castMode"] == "hybrid" and c["phase"] ~= "FISHING" then
          local H = tick()
          if H < yn then
            return
          end
          yn = H + .05
        end
        if not f() then
          W()
          if not Hn["ready"]() or not h() then
            return
          end
        end
        if c["phase"] == "OFF" then
          cn()
        end
        local r = Yn[c["phase"]]
        if r then
          local H, c = pcall(r)
          if not H then
            W()
          end
        end
      end
      return {
        ["step"] = Bn;
        ["setEnabled"] = Pn;
        ["isEnabled"] = function()
          return Nn
        end;
        ["isReeling"] = function()
          return C()
        end,
        ["shakeUp"] = function()
          return i()
        end,
        ["release"] = function()
          pcall(W)
        end,
        ["hybridAccess"] = function(H)
          if H then
            Hn["nextCheck"] = 0
          end
          return Hn["refresh"]()
        end;
        ["castModeChanged"] = function()
          Hn["cancel"]()
          yn = 0
          mn("OFF")
        end,
        ["REEL_TUNING"] = m
      }
    end)(H, E, tn)
    return Rn
  end
  Z["CONFIG"] = H
  Z["TUNING"] = tn
  Z["getAF"] = Ln
  Z["afBuilt"] = function()
    return Rn
  end
  Z["STATE"] = E
  Z["probe"] = function()
    return E, h
  end
  Z["MODES"] = c
  Z["REFRESH"] = S
  Z["setEnabled"] = Xn
  Z["setMode"] = nn
  Z["fastBody"] = gn
  Z["isEnabled"] = function()
    return vn
  end
  Z["modeLabel"] = m
  Z["flushKeys"] = F
  Z["tapKey"] = z
  Z["releaseAll"] = o
  Z["reelActive"] = function()
    return Ln()["isReeling"]()
  end
  Z["shakeUp"] = function()
    return Ln()["shakeUp"]()
  end
  Z["gunStatus"] = function()
    return Yn["reason"]
  end
end
local f, F, z
function FischMacro.winIsVisible()
  if not F then
    return false
  end
  local H, r = pcall(
    function()
      return F:IsVisible()
    end
  )
  if H and r ~= nil then
    return r and true or false
  end
  return not FischMacro["hiddenByUs"]
end
function FischMacro.tabIsVisible(H)
  if not FischMacro["winIsVisible"]() then
    return false
  end
  if not F["active"] or F["query"] and F["query"]:find("%S") then
    return true
  end
  return not H or F["active"] == H
end
function FischMacro.uiDragging()
  return FischMacro["menuDragging"] and (f and f["_drag"] ~= nil) or FischMacro["statusOverlay"] and FischMacro["statusOverlay"]["dragging"] or false
end
function FischMacro.winSetVisible(H)
  if not F then
    return
  end
  FischMacro["hiddenByUs"] = not H
  if pcall(
    function()
      F:SetVisible(H)
    end
  ) then
    return
  end
  pcall(
    function()
      if H then
        F:Show()
      else
        F:Hide()
      end
    end
  )
end
local W = false
local u = {["Enter"] = 13; ["E"] = 69}
local p = Z["STATE"]
FischMacro["probe"] = Z["probe"]
p["running"] = false
p["rod"] = ""
p["recoveries"] = p["recoveries"] or 0
local I = {
  ["OFF"] = "idle",
  ["CASTING"] = "casting";
  ["CASTED"] = "casting",
  ["SHAKE"] = "shaking";
  ["FISHING"] = "reeling",
  ["REEQUIP"] = "re-equipping";
  ["DONE"] = "done",
  ["NUKE"] = "nuke",
  ["STAB"] = "spear"
}
local function h()
  pcall(Z["releaseAll"])
end
local function T(H, r)
  local c, m = pcall(Z["tapKey"], H, r, tick() * 1000)
  return c and m or false
end
local M = {["autofishFallback"] = 112}
local function e(H)
  if type(iskeypressed) ~= "function" then
    return false
  end
  local r, c = pcall(iskeypressed, H)
  return r and c and true or false
end
local G = {}
local function C(H)
  local r = e(H)
  local c = r and not G[H]
  G[H] = r
  return c
end
FischMacro["hotkeyEdge"] = C
FischMacro["releaseKeys"] = function()
  pcall(Z["setEnabled"], false)
  pcall(Z["flushKeys"])
  pcall(Z["releaseAll"])
end
local function i(H)
  H = H and true or false
  if H and (FischMacro["treasure"] and FischMacro["treasure"]["job"]) then
    notify("stop the chest run before enabling auto fish.", "", 3)
    if z then
      pcall(
        function()
          z:Set(false)
        end
      )
    end
    return
  end
  if H == p["running"] then
    return
  end
  if H and (FischMacro["appraiser"] and FischMacro["appraiser"]["enabled"]) then
    FischMacro["appraiser"]["setEnabled"](false)
  end
  p["running"] = H
  FischMacro["autoLegit"]["paused"] = H and (FischMacro["autoLegit"]["active"] and FischMacro["autoLegit"]["stop"])
  pcall(Z["setEnabled"], H and not FischMacro["autoLegit"]["paused"])
  if not H then
    h()
  end
  local r = H and "auto fish on" or "auto fish off (" .. tostring(p["caught"] or 0) .. " caught)"
  if f then
    pcall(
      function()
        f:Notify(r, 2)
      end
    )
  else
    notify(r, "", 2)
  end
  if z and not W then
    W = true
    pcall(
      function()
        z:Set(H)
      end
    )
    W = false
  end
end
local function l()
  if p["running"] and Z["CONFIG"]["mode"] == "gun" then
    return "gun: " .. Z["gunStatus"]()
  end
  local H = p["running"] and (I[p["phase"]] or tostring(p["phase"])) or "idle"
  if H == "casting" then
    if Z["CONFIG"]["castMode"] == "hybrid" and not FischMacro["autoLegit"]["active"] then
      return "hybrid: " .. tostring(p["hybridStatus"] or "preparing cast")
    end
    return string["format"]("state(casting) threshold(%.0f%%) seen(%s) armed(%s)", p["castThreshold"] or 0, tostring(p["castBarSeen"]), tostring(p["castArmed"]))
  elseif H == "shaking" then
    return string["format"]("state(shaking) shook=(%d)", p["shakeCount"] or 0)
  elseif H == "reeling" then
    return string["format"]("state(reeling) progress(%.1f) bars(%d)", p["maxProgress"] or 0, p["reelDoneCount"] or 0)
  elseif H == "nuke" then
    return "state(nuke)"
  end
  return "state(" .. H .. ")"
end
local d = 540000
local o = tick() * 1000
local function j()
  if p["running"] then
    o = tick() * 1000
    return
  end
  if tick() * 1000 - o < d then
    return
  end
  if not t() then
    return
  end
  o = tick() * 1000
  T(126, 20)
end
local function K(H)
  local r = J(H, "zonename")
  if r then
    local H, c = pcall(
      function()
        return r["Value"]
      end
    )
    if H and (type(c) == "string" and c ~= "") then
      return c
    end
  end
  return H["Name"]
end
local function E(H, r)
  local c = J(Workspace, "zones")
  local function m(m)
    for c, m in ipairs(Q(J(c, m))) do
      local S, U = pcall(
        function()
          return m["Position"]
        end
      )
      if S and typeof(U) == "Vector3" then
        local c = K(m)
        if r and r[c] == nil then
          r[c] = U
        end
        if H then
          local r = false
          for H, m in ipairs(H) do
            if m["name"] == c then
              r = true
              break
            end
          end
          if not r then
            H[#H + 1] = {["name"] = c, ["pos"] = U}
          end
        end
      end
    end
  end
  m("player")
  if Settings["wp_include_fishing"] then
    m("fishing")
  end
  return H, r
end
FischMacro["chestHelpers"] = {}
do
  local H = FischMacro["chestHelpers"]
  function H.position(H)
    local r, c = pcall(
      function()
        return H and H["Position"]
      end
    )
    if r and (c and (q(c["X"]) and (q(c["Y"]) and q(c["Z"])))) then
      return c
    end
  end
  function H.resolve(r)
    local c, m
    local S, U = {r}, 1
    while U <= #S and U <= 64 do
      local r = S[U]
      U = U + 1
      if not c and H["position"](r) then
        c = r
      end
      if r["ClassName"] == "ProximityPrompt" then
        m = r
      end
      if c and m then
        break
      end
      for H, r in ipairs(Q(r)) do
        if #S < 64 then
          S[#S + 1] = r
        end
      end
    end
    if not c then
      if m and H["position"](m["Parent"]) then
        c = m["Parent"]
      end
      local S, U = pcall(
        function()
          return r["PrimaryPart"]
        end
      )
      if not c and (S and H["position"](U)) then
        c = U
      end
    end
    return c, m
  end
  function H.collect(r, c)
    local m, U = {}, {}
    local v = J(Workspace, "world")
    local function X(c)
      if not c then
        return
      end
      local S, v = pcall(
        function()
          return c["Parent"]
        end
      )
      if not S or not v then
        return
      end
      if r == "treasure" and c["Name"] ~= "ChestClosed" then
        return
      end
      local X, n = H["resolve"](c)
      if r == "sunken" and (not n or n["Enabled"] == false) then
        return
      end
      local D = H["position"](X)
      if not D then
        return
      end
      local A = string["format"]("%s:%d,%d,%d", r, math["floor"](D["X"]), math["floor"](D["Y"]), math["floor"](D["Z"]))
      if U[A] then
        return
      end
      U[A] = true
      m[#m + 1] = {
        ["name"] = r == "sunken" and "Sunken Chest" or "Chest",
        ["pos"] = D;
        ["instance"] = c;
        ["part"] = X,
        ["prompt"] = n,
        ["key"] = A
      }
    end
    local n = J(v, r == "sunken" and "ActiveChestsFolder" or "chests")
    for H, r in ipairs(Q(n)) do
      X(r)
    end
    if r == "sunken" then
      for H in pairs(c or ({})) do
        X(H)
      end
      for H, r in ipairs(Q(Workspace)) do
        if tostring(r["Name"]):lower():find("openchest", 1, true) then
          X(r)
        end
      end
    end
    local D = R()
    for H, r in ipairs(m) do
      r["dist"] = D and (r["pos"] - D)["Magnitude"] or 0
    end
    table["sort"](
      m,
      function(H, r)
        return H["dist"] < r["dist"]
      end
    )
    return m
  end
end
local function x()
  return FischMacro["chestHelpers"]["collect"]("treasure")
end
local function k()
  return FischMacro["chestHelpers"]["collect"]("sunken")
end
do
  local H = {
    ["hrp"] = nil;
    ["at"] = -1000000000;
    ["readAt"] = -1000000000;
    ["x"] = nil,
    ["y"] = nil;
    ["z"] = nil
  }
  function H.read(r)
    if r - H["readAt"] < 5 then
      return H["x"] ~= nil
    end
    H["readAt"] = r
    local c = H["hrp"]
    if c and r - H["at"] >= 1000 then
      c = nil
    end
    if c then
      local H, r = pcall(
        function()
          return c["Parent"]
        end
      )
      if not (H and r ~= nil) then
        c = nil
      end
    end
    if not c and r - H["at"] >= (H["hrp"] == nil and 250 or 0) then
      c = g()
      H["hrp"], H["at"] = c, r
    end
    H["x"], H["y"], H["z"] = nil, nil, nil
    if c then
      local r, m = pcall(
        function()
          return c["Position"]
        end
      )
      if r and m then
        H["x"], H["y"], H["z"] = m["X"], m["Y"], m["Z"]
      end
    end
    return H["x"] ~= nil
  end
  local function r(H, r)
    if pcall(
      function()
        H["Size"] = r
      end
    ) then
      return
    end
    pcall(
      function()
        H["FontSize"] = r
      end
    )
  end
  local function m(m)
    local U = {["objects"] = {}; ["conn"] = nil; ["shown"] = false; ["list"] = {}; ["lastScan"] = 0}
    local function v(H)
      while #U["objects"] < H do
        local H = FischMacro["draw"]("Square")
        H["Filled"] = true
        H["Color"] = m["color"]
        H["Visible"] = false
        local r = FischMacro["draw"]("Text")
        r["Color"] = m["textColor"]
        r["Center"] = true
        r["Outline"] = true
        r["Visible"] = false
        U["objects"][#U["objects"] + 1] = {["square"] = H, ["label"] = r, ["visible"] = false}
      end
    end
    function U.rescan()
      U["lastScan"] = 0
    end
    function U.hide()
      U["shown"] = false
      if U["conn"] then
        local H = U["conn"]
        pcall(
          function()
            H:Disconnect()
          end
        )
        for r = #FischMacro["conns"], 1, -1 do
          if FischMacro["conns"][r] == H then
            table["remove"](FischMacro["conns"], r)
            break
          end
        end
        U["conn"] = nil
      end
      for H, r in ipairs(U["objects"]) do
        pcall(
          function()
            r["square"]["Visible"] = false
            r["label"]["Visible"] = false
          end
        )
        r["visible"] = false
      end
    end
    function U.show()
      if U["shown"] then
        return
      end
      U["shown"] = true
      U["lastScan"] = 0
      U["conn"] = FischMacro["track"](
        RunService["Heartbeat"]:Connect(
          function()
            local c = tick() * 1000
            local X = m["rescan"] and Settings[m["rescan"]] or 5000
            if (U["lastScan"] == 0 or c - U["lastScan"] >= X) and not FischMacro["uiDragging"]() then
              U["lastScan"] = c
              U["list"] = m["collect"]()
              for H, r in ipairs(U["list"]) do
                r["x"], r["y"], r["z"] = r["pos"]["X"], r["pos"]["Y"], r["pos"]["Z"]
              end
            end
            local A = #U["list"]
            if m["maxTargets"] and A > m["maxTargets"] then
              A = m["maxTargets"]
            end
            v(A)
            local Y = H["read"](c)
            local b, a, N = H["x"], H["y"], H["z"]
            local V, y = Settings[m["size"]], Settings[m["text"]]
            local P, B = Settings[m["maxDistance"]], Settings[m["distance"]]
            local w = V / 2
            local q = Workspace["CurrentCamera"]
            for H, c in ipairs(U["objects"]) do
              local m, S = U["list"][H], false
              if m then
                local H
                if Y then
                  local r, c, S = m["x"] - b, m["y"] - a, m["z"] - N
                  H = math["sqrt"](r * r + c * c + S * S)
                end
                if not (P > 0 and (H and H > P)) and q then
                  local U, v, X = FischMacro["w2s"](q, m["pos"])
                  if X and (U and v) then
                    if c["size"] ~= V then
                      c["square"]["Size"] = Vector2["new"](V, V)
                      c["size"], c["x"] = V, nil
                    end
                    if c["textSize"] ~= y then
                      r(c["label"], y)
                      c["textSize"], c["x"] = y, nil
                    end
                    if c["x"] ~= U or c["y"] ~= v then
                      c["square"]["Position"] = Vector2["new"](U - w, v - w)
                      c["label"]["Position"] = Vector2["new"](U, v - w - y - 2)
                      c["x"], c["y"] = U, v
                    end
                    local X = B and H and math["floor"](H) or nil
                    if c["name"] ~= m["name"] or c["distance"] ~= X then
                      c["label"]["Text"] = (X and string["format"]("%s [%d]", m["name"], X) or m["name"]):lower()
                      c["name"], c["distance"] = m["name"], X
                    end
                    if not c["visible"] then
                      c["square"]["Visible"] = true
                      c["label"]["Visible"] = true
                      c["visible"] = true
                    end
                    S = true
                  end
                end
              end
              if not S and c["visible"] then
                c["square"]["Visible"] = false
                c["label"]["Visible"] = false
                c["visible"] = false
              end
            end
          end
        )
      )
    end
    return U
  end
  FischMacro["WP"] = m(
    {
      ["color"] = Color3["fromRGB"](255, 0, 0),
      ["textColor"] = Color3["fromRGB"](255, 255, 255),
      ["size"] = "wp_square_size";
      ["text"] = "wp_text_size",
      ["distance"] = "wp_show_distance";
      ["maxDistance"] = "wp_max_distance",
      ["rescan"] = "wp_rescan_ms";
      ["collect"] = function()
        return E({}, nil)
      end
    }
  )
  FischMacro["chestEsp"] = m(
    {
      ["color"] = Color3["fromRGB"](255, 215, 0),
      ["textColor"] = Color3["fromRGB"](255, 235, 120);
      ["size"] = "chest_square_size",
      ["text"] = "chest_text_size";
      ["distance"] = "chest_show_distance";
      ["maxDistance"] = "chest_max_distance",
      ["rescan"] = "chest_rescan_ms";
      ["collect"] = function()
        local H = x()
        for H, r in ipairs(H) do
          r["name"] = "Chest"
        end
        return H
      end
    }
  )
  FischMacro["sunkenChestEsp"] = m(
    {
      ["color"] = Color3["fromRGB"](255, 215, 0),
      ["textColor"] = Color3["fromRGB"](255, 235, 120);
      ["size"] = "chest_square_size",
      ["text"] = "chest_text_size";
      ["distance"] = "chest_show_distance";
      ["maxDistance"] = "chest_max_distance",
      ["rescan"] = "sunken_chest_rescan_ms";
      ["maxTargets"] = 24;
      ["collect"] = k
    }
  )
end
do
  local H = {
    ["enabled"] = false,
    ["pool"] = {},
    ["list"] = {},
    ["nextScan"] = 0,
    ["search"] = "";
    ["maxDistance"] = 1500;
    ["status"] = "off",
    ["selected"] = {
      "Legendary";
      "Mythical",
      "Exotic",
      "Secret",
      "Divine Secret",
      "Limited",
      "Limited+";
      "Relic";
      "Special",
      "Gemstone";
      "Apex",
      "Extinct"
    }
  }
  FischMacro["fishRadar"] = H
  H["rarities"] = {
    "Trash";
    "Common";
    "Uncommon",
    "Unusual";
    "Rare";
    "Legendary";
    "Mythical";
    "Exotic",
    "Secret";
    "Divine Secret";
    "Limited";
    "Limited+";
    "Relic";
    "Special";
    "Gemstone";
    "Apex";
    "Extinct",
    "Fragment",
    "Seed"
  }
  local r = {
    ["trash"] = Color3["fromRGB"](140, 140, 140),
    ["common"] = Color3["fromRGB"](235, 235, 235),
    ["uncommon"] = Color3["fromRGB"](120, 230, 120);
    ["unusual"] = Color3["fromRGB"](120, 220, 210),
    ["rare"] = Color3["fromRGB"](100, 160, 255),
    ["legendary"] = Color3["fromRGB"](255, 170, 60);
    ["mythical"] = Color3["fromRGB"](255, 110, 200);
    ["exotic"] = Color3["fromRGB"](190, 120, 255),
    ["secret"] = Color3["fromRGB"](255, 80, 80)
  }
  local m = Color3["fromRGB"](255, 215, 90)
  local function U()
    for H, r in ipairs(H["pool"]) do
      r["Visible"] = false
    end
  end
  local function v(H)
    if not H then
      return nil
    end
    local r, c = pcall(
      function()
        return H["Position"]
      end
    )
    if r and (c and (q(c["X"]) and (q(c["Y"]) and q(c["Z"])))) then
      return c
    end
  end
  local function X(H)
    local r = J(H, "Center") or J(H, "Hitbox")
    if v(r) then
      return r
    end
    local c, m = pcall(
      function()
        return H["PrimaryPart"]
      end
    )
    if c and v(m) then
      return m
    end
    if v(H) then
      return H
    end
    local S, U = {H}, 1
    while U <= #S and U <= 24 do
      local H = S[U]
      U = U + 1
      for H, r in ipairs(Q(H)) do
        if v(r) then
          return r
        end
        if #S < 24 then
          S[#S + 1] = r
        end
      end
    end
  end
  function H.collect()
    H["nextScan"] = tick() + .5
    local r = R()
    local c = J(J(Workspace, "active"), "roamingFish")
    if not r or not c then
      H["list"], H["status"] = {}, c and "no character" or "no roaming fish loaded here"
      return
    end
    local m, U, n, D, A = {}, {}, 0, 0, 0
    for H, r in pairs(H["selected"]) do
      local c = type(H) == "string" and (r == true and H) or r
      if type(c) == "string" then
        m[c:lower()] = true
      end
    end
    local Y = H["search"]:lower():match("^%s*(.-)%s*$")
    for c, S in ipairs(Q(c)) do
      local b = tostring(S["Name"]):lower()
      for c, S in ipairs(Q(S)) do
        n = n + 1
        local a = tostring(S["Name"]):gsub("_%x+$", "")
        if m[b] or Y ~= "" and a:lower():find(Y, 1, true) then
          D = D + 1
          local c = X(S)
          local m = v(c)
          if m then
            A = A + 1
            local S = (m - r)["Magnitude"]
            if S <= H["maxDistance"] then
              U[#U + 1] = {["name"] = a, ["rarity"] = b; ["part"] = c; ["dist"] = S}
            end
          end
        end
      end
    end
    table["sort"](
      U,
      function(H, r)
        return H["dist"] < r["dist"]
      end
    )
    for H = #U, 41, -1 do
      U[H] = nil
    end
    H["list"], H["status"] = U, string["format"]("%d loaded | %d match | %d positioned | %d in range", n, D, A, #U)
  end
  local function D()
    local c, U = R(), 0
    for v, X in ipairs(H["list"]) do
      local D, A, Y = pcall(
        function()
          return X["part"]["Position"], X["part"]["Parent"]
        end
      )
      if D and (A and (Y and c)) then
        local v = (A - c)["Magnitude"]
        if v <= H["maxDistance"] then
          local c = A + Vector3["new"](0, 3, 0)
          local D, Y, b
          if type(WorldToScreen) == "function" then
            local H, r, m = pcall(WorldToScreen, c)
            if H and r then
              D, Y, b = r["X"], r["Y"], m ~= false
            end
          else
            D, Y, b = FischMacro["w2s"](Workspace["CurrentCamera"], c)
          end
          if b and (D and Y) then
            U = U + 1
            local c = H["pool"][U]
            if not c then
              c = FischMacro["draw"]("Text")
              if not pcall(
                function()
                  c["Size"] = 13
                end
              ) then
                c["FontSize"] = 13
              end
              c["Center"], c["Outline"] = true, true
              c["Transparency"], c["ZIndex"] = 1, 5
              pcall(
                function()
                  c["Font"] = Drawing["Fonts"]["UI"]
                end
              )
              H["pool"][U] = c
            end
            c["Text"] = string["format"]("%s | %s | %d", X["name"]:lower(), X["rarity"], math["floor"](v))
            c["Color"], c["Position"], c["Visible"] = r[X["rarity"]] or m, Vector2["new"](D, Y), true
          end
        end
      end
    end
    for r = U + 1, #H["pool"], 1 do
      H["pool"][r]["Visible"] = false
    end
    H["visible"] = U
  end
  function H.updateStatus()
    if not H["label"] or not FischMacro["winIsVisible"]() then
      return
    end
    local r = H["lastError"] and "radar error: " .. H["lastError"] or H["status"] .. (H["enabled"] and " | " .. tostring(H["visible"] or 0) .. " on screen" or "")
    if r ~= H["labelText"] then
      H["label"]:SetText(r)
      H["labelText"] = r
    end
  end
  function H.setEnabled(r)
    H["enabled"] = r == true
    if not H["enabled"] then
      if H["conn"] then
        local r = H["conn"]
        pcall(
          function()
            r:Disconnect()
          end
        )
        for H = #FischMacro["conns"], 1, -1 do
          if FischMacro["conns"][H] == r then
            table["remove"](FischMacro["conns"], H)
            break
          end
        end
        H["conn"] = nil
      end
      H["list"], H["status"] = {}, "off"
      U()
      pcall(H["updateStatus"])
      return
    end
    if H["conn"] then
      return
    end
    H["nextScan"] = 0
    H["status"], H["lastError"] = "scanning roaming fish", nil
    H["conn"] = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          if FischMacro["dead"] or not H["enabled"] then
            U()
            return
          end
          local r, c = pcall(
            function()
              if tick() >= H["nextScan"] then
                H["collect"]()
              end
              D()
              H["lastError"] = nil
            end
          )
          if not r then
            H["lastError"] = tostring(c)
            U()
          end
          pcall(H["updateStatus"])
        end
      )
    )
  end
end
do
  local H = {
    ["max_distance"] = 2000;
    ["refresh_rows"] = 5;
    ["poll_every"] = .35,
    ["dot_radius"] = 3;
    ["text_size"] = 13,
    ["color"] = Color3["fromRGB"](255, 255, 255)
  }
  local r = {["enabled"] = false; ["rows"] = {}, ["targets"] = {}; ["pool"] = {}; ["lastErr"] = nil}
  FischMacro["doorEsp"] = r
  local function m()
    local H, r = pcall(
      function()
        return Workspace["world"]["map"]["Fischfright26"]["TrickOrTreat-Houses"]
      end
    )
    return H and r or nil
  end
  local function v()
    local H = m()
    if not H then
      r["rows"] = {}
      return
    end
    local c, S = {}, {}
    for H, r in ipairs(r["rows"]) do
      c[r["id"]] = r
    end
    for H, r in ipairs(H:GetChildren()) do
      local m = r:FindFirstChild("Door")
      local U = m and m:FindFirstChild("Union")
      if U then
        local H = c[r["Name"]]
        S[#S + 1] = {["id"] = r["Name"], ["part"] = U; ["samples"] = H and H["samples"] or 0}
      end
    end
    r["rows"] = S
  end
  local function X()
    local H = getLocalPlayer()
    local r = H and H["Character"]
    local c = r and r:FindFirstChild("HumanoidRootPart")
    return c and c["Position"] or nil
  end
  local function A(c)
    if r["pool"][c] then
      return r["pool"][c]
    end
    local m, S = FischMacro["draw"]("Circle"), FischMacro["draw"]("Text")
    pcall(
      function()
        m["Filled"] = true
        m["NumSides"] = 24
      end
    )
    m["Radius"] = H["dot_radius"]
    S["Size"] = H["text_size"]
    pcall(
      function()
        S["Font"] = Drawing["Fonts"]["UI"]
        S["Center"] = true
        S["Outline"] = true
      end
    )
    m["Color"], S["Color"] = H["color"], H["color"]
    m["Visible"], S["Visible"] = false, false
    r["pool"][c] = {["dot"] = m, ["text"] = S}
    return r["pool"][c]
  end
  local function Y()
    for H, r in ipairs(r["pool"]) do
      r["dot"]["Visible"], r["text"]["Visible"] = false, false
    end
  end
  function r.setEnabled(m)
    r["enabled"] = m and true or false
    if not r["enabled"] then
      if r["conn"] then
        local H = r["conn"]
        pcall(
          function()
            H:Disconnect()
          end
        )
        for r = #FischMacro["conns"], 1, -1 do
          if FischMacro["conns"][r] == H then
            table["remove"](FischMacro["conns"], r)
            break
          end
        end
        r["conn"] = nil
      end
      Y()
      return
    end
    if r["conn"] then
      return
    end
    local U, D, b = 0, 0, 0
    r["conn"] = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          local c, m = pcall(
            function()
              if not r["enabled"] then
                Y()
                return
              end
              local c = os["clock"]()
              if c >= U then
                U = c + H["refresh_rows"]
                v()
              end
              if c >= D then
                D = c + H["poll_every"]
                local m, S = X(), {}
                if m then
                  for r, c in ipairs(r["rows"]) do
                    local U = c["part"]["Position"]
                    local v = (U - m)["Magnitude"]
                    if v <= H["max_distance"] then
                      S[#S + 1] = {["id"] = c["id"]; ["pos"] = U; ["distance"] = v}
                    end
                  end
                end
                r["targets"] = S
              end
              local m, a = Workspace["CurrentCamera"], 0
              for H, r in ipairs(r["targets"]) do
                local c, S, U = FischMacro["w2s"](m, r["pos"])
                if U and (c and S) then
                  a = a + 1
                  local H = A(a)
                  H["dot"]["Position"] = Vector2["new"](c, S)
                  H["text"]["Text"] = string["format"]("Door %s [%dm]", r["id"], math["floor"](r["distance"] + .5))
                  H["text"]["Position"] = Vector2["new"](c, S - 16)
                  H["dot"]["Visible"], H["text"]["Visible"] = true, true
                end
              end
              for H = a + 1, b, 1 do
                local c = r["pool"][H]
                if c then
                  c["dot"]["Visible"], c["text"]["Visible"] = false, false
                end
              end
              b = a
            end
          )
          if not c then
            r["lastErr"] = tostring(m)
          end
        end
      )
    )
  end
  r["setEnabled"](Settings["door_show_on_load"])
end
do
  local H = {
    ["max_distance"] = 2000;
    ["refresh_rows"] = 5,
    ["poll_every"] = .35;
    ["samples_needed"] = 2;
    ["hold_seconds"] = 2,
    ["dot_radius"] = 3;
    ["text_size"] = 13;
    ["color"] = Color3["fromRGB"](255, 255, 255)
  }
  local r = {["enabled"] = false; ["rows"] = {}; ["targets"] = {}, ["pool"] = {}; ["lastErr"] = nil}
  FischMacro["hauntedDoorEsp"] = r
  local function m()
    local H, r = pcall(
      function()
        return Workspace["world"]["map"]["Fischfright26"]["TrickOrTreat-Houses"]
      end
    )
    return H and r or nil
  end
  local function v()
    local H = m()
    if not H then
      r["rows"] = {}
      return
    end
    local c, S = {}, {}
    for H, r in ipairs(r["rows"]) do
      c[r["id"]] = r
    end
    for H, r in ipairs(H:GetChildren()) do
      local m = r:FindFirstChild("Door")
      local U = m and m:FindFirstChild("Union")
      if U then
        local H, m = {}, r:FindFirstChild("HouseNumber")
        if m then
          for r, c in ipairs(m:GetDescendants()) do
            if c["ClassName"] == "TextLabel" then
              H[#H + 1] = c
            end
          end
        end
        local v = c[r["Name"]]
        S[#S + 1] = {
          ["id"] = r["Name"],
          ["part"] = U;
          ["labels"] = H;
          ["samples"] = v and v["samples"] or 0,
          ["lastEvidence"] = v and v["lastEvidence"] or -100
        }
      end
    end
    r["rows"] = S
  end
  local function X()
    local H = getLocalPlayer()
    local r = H and H["Character"]
    local c = r and r:FindFirstChild("HumanoidRootPart")
    return c and c["Position"] or nil
  end
  local function A(c)
    if r["pool"][c] then
      return r["pool"][c]
    end
    local m, S = FischMacro["draw"]("Circle"), FischMacro["draw"]("Text")
    pcall(
      function()
        m["Filled"] = true
        m["NumSides"] = 24
      end
    )
    m["Radius"] = H["dot_radius"]
    S["Size"] = H["text_size"]
    pcall(
      function()
        S["Font"] = Drawing["Fonts"]["UI"]
        S["Center"] = true
        S["Outline"] = true
      end
    )
    m["Color"], S["Color"] = H["color"], H["color"]
    m["Visible"], S["Visible"] = false, false
    r["pool"][c] = {["dot"] = m, ["text"] = S}
    return r["pool"][c]
  end
  local function Y()
    for H, r in ipairs(r["pool"]) do
      r["dot"]["Visible"], r["text"]["Visible"] = false, false
    end
  end
  function r.setEnabled(m)
    r["enabled"] = m and true or false
    if not r["enabled"] then
      if r["conn"] then
        local H = r["conn"]
        pcall(
          function()
            H:Disconnect()
          end
        )
        for r = #FischMacro["conns"], 1, -1 do
          if FischMacro["conns"][r] == H then
            table["remove"](FischMacro["conns"], r)
            break
          end
        end
        r["conn"] = nil
      end
      Y()
      return
    end
    if r["conn"] then
      return
    end
    local U, D, b = 0, 0, 0
    r["conn"] = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          local c, m = pcall(
            function()
              if not r["enabled"] then
                Y()
                return
              end
              local c = os["clock"]()
              if c >= U then
                U = c + H["refresh_rows"]
                v()
              end
              if c >= D then
                D = c + H["poll_every"]
                local m, S = X(), {}
                if m then
                  for r, U in ipairs(r["rows"]) do
                    local v = false
                    for H, r in ipairs(U["labels"]) do
                      local c = tostring(r["Text"] or ""):match("^%s*(%d+)%s*$")
                      if c and (#c == #U["id"] and c ~= U["id"]) then
                        v = true
                        break
                      end
                    end
                    U["samples"] = v and U["samples"] + 1 or 0
                    if U["samples"] >= H["samples_needed"] then
                      U["lastEvidence"] = c
                    end
                    if c - U["lastEvidence"] < H["hold_seconds"] then
                      local r = U["part"]["Position"]
                      local c = (r - m)["Magnitude"]
                      if c <= H["max_distance"] then
                        S[#S + 1] = {["id"] = U["id"], ["pos"] = r; ["distance"] = c}
                      end
                    end
                  end
                end
                r["targets"] = S
              end
              local m, a = Workspace["CurrentCamera"], 0
              for H, r in ipairs(r["targets"]) do
                local c, S, U = FischMacro["w2s"](m, r["pos"])
                if U and (c and S) then
                  a = a + 1
                  local H = A(a)
                  local m = Vector2["new"](c, S)
                  H["dot"]["Position"] = m
                  H["text"]["Text"] = string["format"]("(Haunted Door) %s [%dm]", r["id"], math["floor"](r["distance"] + .5))
                  H["text"]["Position"] = Vector2["new"](c, S - 16)
                  H["dot"]["Visible"], H["text"]["Visible"] = true, true
                end
              end
              for H = a + 1, b, 1 do
                local c = r["pool"][H]
                if c then
                  c["dot"]["Visible"], c["text"]["Visible"] = false, false
                end
              end
              b = a
            end
          )
          if not c then
            r["lastErr"] = tostring(m)
          end
        end
      )
    )
  end
  r["setEnabled"](Settings["haunted_door_show_on_load"])
end
do
  local H = {
    ["target_name"] = "Shell";
    ["check_interval"] = .5,
    ["alive_interval"] = .5;
    ["recache_interval"] = 3,
    ["stale_after"] = 30,
    ["remember_far"] = true,
    ["stream_min_dist"] = 100;
    ["label_interval"] = .25;
    ["dot_radius"] = 4,
    ["text_size"] = 13,
    ["color"] = Color3["fromRGB"](255, 255, 255)
  }
  local r = {["enabled"] = false, ["pool"] = {}; ["targets"] = {}; ["lastErr"] = nil}
  FischMacro["shellEsp"] = r
  local function m()
    if r["conn"] then
      local H = r["conn"]
      pcall(
        function()
          H:Disconnect()
        end
      )
      for r = #FischMacro["conns"], 1, -1 do
        if FischMacro["conns"][r] == H then
          table["remove"](FischMacro["conns"], r)
          break
        end
      end
      r["conn"] = nil
    end
    for H, r in ipairs(r["pool"]) do
      pcall(
        function()
          if r["dot"] then
            r["dot"]["Visible"] = false
          end
          if r["text"] then
            r["text"]["Visible"] = false
          end
          if r["dot"] then
            r["dot"]:Remove()
          end
          if r["text"] then
            r["text"]:Remove()
          end
        end
      )
    end
    r["pool"] = {}
    r["targets"] = {}
  end
  function r.destroy()
    m()
  end
  r["stop"] = r["destroy"]
  local v = {}
  local X, D, A = {}, 0, 0
  local Y = nil
  local function b(H)
    local r, c = pcall(
      function()
        return H["Position"]
      end
    )
    return r and c or nil
  end
  local function a(H, r)
    if H and b(H) then
      return H
    end
    if H and H["PrimaryPart"] then
      local r, c = pcall(
        function()
          return H["PrimaryPart"]
        end
      )
      if r and (c and b(c)) then
        return c
      end
    end
    if r <= 0 or not H or not H["GetChildren"] then
      return nil
    end
    for H, c in ipairs(H:GetChildren()) do
      local m = a(c, r - 1)
      if m then
        return m
      end
    end
    return nil
  end
  local function N(H)
    if not H then
      return false
    end
    local r, c = pcall(
      function()
        local r = H
        if not r["Parent"] then
          return false
        end
        for H = 1, 24, 1 do
          local c = r["Parent"]
          if not c then
            return r["ClassName"] == "DataModel" or r["ClassName"] == "Workspace"
          end
          r = c
        end
        return true
      end
    )
    return r and c or false
  end
  local function V(H)
    return N(H["remembered"] and H["item"] or H["part"])
  end
  local function y()
    local H = {}
    for r, c in pairs(v) do
      local m = false
      for H, r in ipairs(H) do
        if (c["pos"] - r["pos"])["Magnitude"] < 4 then
          m = true
          break
        end
      end
      if not m then
        H[#H + 1] = c
      end
    end
    r["targets"] = H
  end
  local function P(r)
    local c = r:GetChildren()
    if #c == 0 then
      c = {r}
    end
    for r, c in ipairs(c) do
      local m = c["Address"] or tostring(c)
      local S = a(c, 6)
      local U = S and b(S)
      local X = v[m]
      if U then
        local r = Y and (U - Y)["Magnitude"] or 0
        if X then
          X["part"], X["pos"], X["stamp"], X["remembered"], X["dist"] = S, U, os["clock"](), false, r
        else
          local X = {
            ["pos"] = U,
            ["label"] = H["target_name"],
            ["part"] = S,
            ["item"] = c;
            ["stamp"] = os["clock"](),
            ["dist"] = r
          }
          if V(X) then
            v[m] = X
          end
        end
      elseif X then
        if H["remember_far"] and ((X["remembered"] or (X["dist"] or 0) >= H["stream_min_dist"]) and N(c)) then
          X["remembered"], X["stamp"] = true, os["clock"]()
        else
          v[m] = nil
        end
      end
    end
    y()
  end
  local function B()
    local r = false
    for c, m in pairs(v) do
      if not V(m) then
        if H["remember_far"] and (not m["remembered"] and (m["item"] and (N(m["item"]) and (m["dist"] or 0) >= H["stream_min_dist"]))) then
          m["remembered"] = true
        else
          v[c] = nil
          r = true
        end
      end
    end
    if r then
      y()
    end
  end
  local function w(c)
    if c - D > H["recache_interval"] then
      D, A = c, 0
      local r, m = pcall(
        function()
          local r, c = {}, string["lower"](H["target_name"])
          for H, m in ipairs(Workspace:GetChildren()) do
            if string["lower"](m["Name"]) == c then
              r[#r + 1] = m
            end
          end
          return r
        end
      )
      if r then
        X = m
      end
    end
    if #X > 0 then
      A = A % #X + 1
      local H, c = pcall(P, X[A])
      if not H then
        r["lastErr"] = tostring(c)
      end
    end
    local m = false
    for r, S in pairs(v) do
      if c - S["stamp"] > H["stale_after"] then
        v[r] = nil
        m = true
      end
    end
    if m then
      y()
    end
  end
  local function q(c)
    local m = r["pool"][c]
    if m then
      return m
    end
    local S = FischMacro["draw"]("Circle")
    pcall(
      function()
        S["Filled"] = true
        S["NumSides"] = 24
      end
    )
    S["Radius"], S["Color"], S["Visible"] = H["dot_radius"], H["color"], false
    local U = FischMacro["draw"]("Text")
    U["Size"] = H["text_size"]
    pcall(
      function()
        U["Font"] = Drawing["Fonts"]["UI"]
        U["Center"] = true
        U["Outline"] = true
      end
    )
    U["Color"], U["Visible"] = H["color"], false
    m = {["dot"] = S; ["text"] = U; ["target"] = nil}
    r["pool"][c] = m
    return m
  end
  local function J()
    local H = getLocalPlayer()
    if not H then
      return nil
    end
    local r, c = pcall(
      function()
        local r = H["Character"] or Workspace:FindFirstChild(H["Name"])
        if not r then
          return nil
        end
        local c = r:FindFirstChild("HumanoidRootPart")
        return c and c["Position"] or nil
      end
    )
    return r and c or nil
  end
  local function Q(H)
    local r = Workspace["CurrentCamera"]
    if r and (FischMacro and FischMacro["w2s"]) then
      local c, m, S = FischMacro["w2s"](r, H)
      if c and m then
        return Vector2["new"](c, m), S ~= false
      end
    end
    if type(WorldToScreen) == "function" then
      local r, c, m = pcall(WorldToScreen, H)
      if r and c then
        return c, m ~= false
      end
    end
    return nil, false
  end
  local O, s = 0, 0
  local g, R = 0, 0
  local t = 16
  function r.toggle()
    r["enabled"] = not r["enabled"]
  end
  function r.status()
    return {
      ["enabled"] = r["enabled"];
      ["active_shells"] = #r["targets"];
      ["holders"] = #X;
      ["last_error"] = r["lastErr"]
    }
  end
  local function L(H)
    if not H then
      return false
    end
    local r = getLocalPlayer()
    local c = r and r["Character"]
    local m = c and c:FindFirstChild("HumanoidRootPart")
    if not m then
      return false
    end
    pcall(
      function()
        m["AssemblyLinearVelocity"] = Vector3["new"](0, 0, 0)
        m["Velocity"] = Vector3["new"](0, 0, 0)
      end
    )
    m["CFrame"] = CFrame["new"](H["X"], H["Y"] + 7, H["Z"])
    return true
  end
  local function Z(H)
    if not H then
      return false
    end
    return L(H["pos"])
  end
  function r.teleportNearest()
    if #r["targets"] == 0 then
      w(os["clock"]())
    end
    if #r["targets"] == 0 then
      return false
    end
    local H = r["targets"][1]
    if H then
      table["sort"](
        r["targets"],
        function(H, r)
          local c = Y and H["pos"] or nil
          local m = Y and r["pos"] or nil
          if c and m then
            return (H["pos"] - Y)["Magnitude"] < (r["pos"] - Y)["Magnitude"]
          end
          return (H["dist"] or math["huge"]) < (r["dist"] or math["huge"])
        end
      )
      H = r["targets"][1]
    end
    return Z(H)
  end
  function r.setEnabled(m)
    r["enabled"] = m and true or false
    if not r["enabled"] then
      if r["conn"] then
        local H = r["conn"]
        pcall(
          function()
            H:Disconnect()
          end
        )
        for r = #FischMacro["conns"], 1, -1 do
          if FischMacro["conns"][r] == H then
            table["remove"](FischMacro["conns"], r)
            break
          end
        end
        r["conn"] = nil
      end
      for H, r in ipairs(r["pool"]) do
        pcall(
          function()
            r["dot"]["Visible"] = false
            r["text"]["Visible"] = false
          end
        )
      end
      O = 0
      return
    end
    if r["conn"] then
      return
    end
    g, R = 0, 0
    r["conn"] = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          local c, m = pcall(
            function()
              local c = os["clock"]()
              if c >= R then
                R = c + H["alive_interval"]
                B()
              end
              if c >= g then
                g = c + H["check_interval"]
                w(c)
              end
              local m = c - s >= H["label_interval"]
              if m then
                s = c
                Y = J()
              end
              local S = 0
              if r["enabled"] then
                for H, r in ipairs(r["targets"]) do
                  local c, U = Q(r["pos"])
                  if U and c then
                    S = S + 1
                    local H = q(S)
                    H["dot"]["Position"] = c
                    H["dot"]["Visible"] = true
                    if H["target"] ~= r or m then
                      H["target"] = r
                      if Y then
                        H["text"]["Text"] = string["format"]("Shell [%dm]", math["floor"]((r["pos"] - Y)["Magnitude"]))
                      else
                        H["text"]["Text"] = r["label"]
                      end
                    end
                    H["text"]["Position"] = Vector2["new"](c["X"], c["Y"] - t)
                    H["text"]["Visible"] = true
                  end
                end
              end
              for H = S + 1, O, 1 do
                local c = r["pool"][H]
                if c then
                  c["dot"]["Visible"], c["text"]["Visible"] = false, false
                end
              end
              O = S
            end
          )
          if not c then
            r["lastErr"] = tostring(m)
          end
        end
      )
    )
  end
end
do
  local H = "witchkitty_wild"
  local r = {
    ["enabled"] = false,
    ["target"] = nil;
    ["part"] = nil;
    ["square"] = nil,
    ["label"] = nil,
    ["lastScan"] = 0;
    ["nextDeep"] = 0
  }
  FischMacro["witchKittyEsp"] = r
  local function m(H)
    return J(H, "RootPart") or J(H, "HumanoidRootPart") or H["PrimaryPart"] or H["FindFirstChildWhichIsA"] and H:FindFirstChildWhichIsA("BasePart", true)
  end
  local function U(H)
    return H and (H["X"] == H["X"] and (H["Y"] == H["Y"] and (H["Z"] == H["Z"] and (math["abs"](H["X"]) < 1000000 and (math["abs"](H["Y"]) < 1000000 and math["abs"](H["Z"]) < 1000000)))))
  end
  local function v(r)
    local c, m = pcall(
      function()
        return r["Name"]
      end
    )
    if not c or string["lower"](m) ~= H then
      return false
    end
    local S, U = pcall(
      function()
        return r["ClassName"]
      end
    )
    return S and U == "Model"
  end
  local function X(H)
    local r = J(Workspace, "WitchKitty_Wild")
    if r then
      return r
    end
    if not H then
      return nil
    end
    for H, r in ipairs(Q(Workspace)) do
      if v(r) then
        return r
      end
    end
    local c = J(Workspace, "CompanionParts")
    if c then
      local H, r = pcall(
        function()
          return c:GetDescendants()
        end
      )
      if H then
        for H, r in ipairs(r) do
          if v(r) then
            return r
          end
        end
      end
    end
  end
  local function D()
    if not r["target"] or not r["part"] then
      return false
    end
    local H, c = pcall(
      function()
        return r["target"]["Parent"]
      end
    )
    local m, S = pcall(
      function()
        return r["part"]["Parent"]
      end
    )
    return H and (c ~= nil and (m and S ~= nil))
  end
  local function A()
    if r["square"] then
      pcall(
        function()
          r["square"]["Visible"] = false
        end
      )
    end
    if r["label"] then
      pcall(
        function()
          r["label"]["Visible"] = false
        end
      )
    end
  end
  function r.setEnabled(H)
    r["enabled"] = H and true or false
    if not r["enabled"] then
      A()
      return
    end
    if not r["square"] then
      r["square"] = FischMacro["draw"]("Square")
      r["square"]["Filled"] = true
      r["square"]["Color"] = Color3["fromRGB"](190, 120, 255)
      r["square"]["Visible"] = false
      r["label"] = FischMacro["draw"]("Text")
      r["label"]["Color"] = Color3["fromRGB"](190, 120, 255)
      r["label"]["Center"], r["label"]["Outline"], r["label"]["Visible"] = true, true, false
    end
  end
  function r.teleport()
    if not D() then
      return false
    end
    local H = g()
    if not H then
      return false
    end
    local c, m = pcall(
      function()
        return r["part"]["Position"]
      end
    )
    if not c or not U(m) then
      return false
    end
    H["CFrame"] = CFrame["new"](m["X"] + 4, m["Y"] + 3, m["Z"])
    return true
  end
  function r.destroy()
    r["setEnabled"](false)
  end
  r["conn"] = FischMacro["track"](
    RunService["Heartbeat"]:Connect(
      function()
        local H = os["clock"]()
        if H - r["lastScan"] >= 2 and not FischMacro["uiDragging"]() then
          r["lastScan"] = H
          if not D() then
            if r["target"] then
              r["target"], r["part"] = nil, nil
              A()
            end
            local c = H >= r["nextDeep"]
            if c then
              r["nextDeep"] = H + 15
            end
            local S = X(c)
            if S then
              local H = m(S)
              local c, v = pcall(
                function()
                  return H and H["Position"]
                end
              )
              if c and U(v) then
                r["target"], r["part"] = S, H
                if f then
                  local H = g()
                  local r = H and math["floor"]((v - H["Position"])["Magnitude"] + .5) or "?"
                  pcall(
                    function()
                      f:Notify(
                        {
                          ["title"] = "WitchKitty_Wild spawned";
                          ["text"] = "found nearby - " .. tostring(r) .. " studs away",
                          ["duration"] = 8;
                          ["key"] = "witchkitty_spawn"
                        }
                      )
                    end
                  )
                end
              end
            end
          end
        end
        if not r["enabled"] then
          return
        end
        local c = pcall(
          function()
            if not D() then
              A()
              return
            end
            local H = r["part"]["Position"]
            if not U(H) then
              A()
              return
            end
            local c, m, v = FischMacro["w2s"](Workspace["CurrentCamera"], H)
            if not v or not c or not m then
              A()
              return
            end
            local X = g()
            local Y = X and math["floor"]((H - X["Position"])["Magnitude"] + .5) or 0
            r["square"]["Position"], r["square"]["Size"] = Vector2["new"](c - 4, m - 4), Vector2["new"](8, 8)
            r["label"]["Text"] = string["format"]("WitchKitty_Wild [%dm]", Y)
            r["label"]["Position"] = Vector2["new"](c, m - 16)
            r["square"]["Visible"], r["label"]["Visible"] = true, true
          end
        )
        if not c then
          A()
        end
      end
    )
  )
end
do
  local H = {
    ["scan_every"] = 1;
    ["max_targets"] = 12;
    ["dot_radius"] = 4;
    ["text_size"] = 13;
    ["start_color"] = Color3["fromRGB"](255, 255, 255)
  }
  local r = {
    {
      ["id"] = "humpback",
      ["key"] = "humpback",
      ["label"] = "Humpback Whale";
      ["color"] = Color3["fromRGB"](255, 255, 255),
      ["on"] = false
    };
    {
      ["id"] = "fin",
      ["key"] = "finwhale";
      ["label"] = "Fin Whale";
      ["color"] = Color3["fromRGB"](255, 255, 255);
      ["on"] = false
    },
    {
      ["id"] = "blue",
      ["key"] = "bluewhale",
      ["label"] = "Blue Whale";
      ["color"] = Color3["fromRGB"](255, 255, 255);
      ["on"] = false
    };
    {
      ["id"] = "sei",
      ["key"] = "seiwhale",
      ["label"] = "Sei Whale",
      ["color"] = Color3["fromRGB"](255, 255, 255),
      ["on"] = false
    };
    {
      ["id"] = "megalodon";
      ["key"] = "megalodon",
      ["label"] = "Megalodon",
      ["color"] = Color3["fromRGB"](255, 255, 255);
      ["on"] = false;
      ["zoneOnly"] = true
    }
  }
  local m = {
    ["enabled"] = false,
    ["showStarts"] = false;
    ["showDistance"] = true;
    ["pool"] = {};
    ["found"] = {};
    ["targets"] = {},
    ["lastErr"] = nil;
    ["announced"] = false
  }
  FischMacro["humpbackEsp"] = m
  local U, v, X, D = nil, nil, 0, 0
  local function A(H, c)
    if type(H) ~= "string" then
      return nil
    end
    H = H:lower():gsub("[^%a]", "")
    for r, m in ipairs(r) do
      if (m["on"] or not c) and H:find(m["key"], 1, true) then
        return m
      end
    end
    return nil
  end
  local function Y(H)
    local r, c = pcall(
      function()
        return H["Name"]
      end
    )
    return r and c or nil
  end
  local function b(H)
    local r, c = pcall(
      function()
        return H["Position"]
      end
    )
    if r and (typeof(c) == "Vector3" and (c["X"] == c["X"] and math["abs"](c["X"]) < 1000000)) then
      return c
    end
    return nil
  end
  local function a(H)
    if b(H) then
      return H
    end
    local r, c = pcall(
      function()
        return H["PrimaryPart"]
      end
    )
    if r and (c and b(c)) then
      return c
    end
    for r, c in ipairs({"HumanoidRootPart"; "RootPart", "Root", "Body", "Torso"}) do
      local m = J(H, c)
      if m and b(m) then
        return m
      end
    end
    return nil
  end
  local function N(H)
    local r = a(H)
    if r then
      return r
    end
    local c, m = {H}, 1
    while m <= #c and m <= 40 do
      local H = c[m]
      m = m + 1
      for H, r in ipairs(Q(H)) do
        if b(r) then
          return r
        end
        c[#c + 1] = r
      end
    end
    return nil
  end
  local function V(H)
    return P(H) or H
  end
  local function y(H, r)
    if not H then
      return
    end
    local c = V(H)
    if m["found"][c] then
      return
    end
    local S = Y(H)
    local U = A(S, true)
    if not U and r then
      local r = J(H, "zonename")
      if r then
        local H, c = pcall(
          function()
            return r["Value"]
          end
        )
        if H then
          U = A(c, true)
        end
      end
    end
    if not U then
      return
    end
    if U["zoneOnly"] and not r then
      return
    end
    local v, X = pcall(
      function()
        return H["Parent"]
      end
    )
    if not v or not X then
      return
    end
    if A(Y(X)) then
      return
    end
    m["found"][c] = {
      ["inst"] = H,
      ["key"] = c,
      ["kind"] = U;
      ["zone"] = r and true or false;
      ["label"] = U["label"] .. (r and not U["zoneOnly"] and " (zone)" or "")
    }
  end
  local B = {
    ["zones"] = true;
    ["Terrain"] = true,
    ["Camera"] = true;
    ["map"] = true,
    ["npcs"] = true;
    ["chests"] = true
  }
  local w = .002
  local q = {
    ["job"] = nil,
    ["nextJob"] = 0,
    ["nextDeep"] = 0;
    ["zoneSeen"] = {};
    ["topSeen"] = {};
    ["seenAt"] = 0,
    ["nextOrigin"] = 0;
    ["origin"] = nil
  }
  local function O()
    q["zoneSeen"], q["topSeen"], q["seenAt"] = {}, {}, os["clock"]()
  end
  local function s(H)
    local r = J(H, "Whale")
    if r then
      return r
    end
    local c
    for H, r in ipairs(Q(H)) do
      local m = (Y(r) or ""):lower()
      if not m:find("spawn", 1, true) and not m:find("sound", 1, true) then
        if m:find("whale", 1, true) then
          return r
        end
        if not c and a(r) then
          c = r
        end
      end
    end
    return c
  end
  local function t(H)
    local r = os["clock"]()
    if r - q["seenAt"] > 20 then
      O()
    end
    local c = J(Workspace, "zones")
    q["job"] = {
      ["deep"] = H,
      ["queue"] = {{Workspace, 1}},
      ["qi"] = 1;
      ["kids"] = nil,
      ["ki"] = 1,
      ["depth"] = 1;
      ["budget"] = 400,
      ["zoneKids"] = Q(J(c, "fishing")),
      ["zi"] = 1
    }
  end
  local function L()
    local H = q["job"]
    if not H then
      return false
    end
    local r = os["clock"]() + w
    while H["zi"] <= #H["zoneKids"] do
      local c = H["zoneKids"][H["zi"]]
      H["zi"] = H["zi"] + 1
      local m = V(c)
      if not q["zoneSeen"][m] then
        q["zoneSeen"][m] = true
        y(c, true)
      end
      if H["zi"] % 8 == 0 and os["clock"]() >= r then
        return false
      end
    end
    while true do
      if not H["kids"] then
        local c = H["queue"][H["qi"]]
        if not c or H["budget"] <= 0 then
          break
        end
        H["qi"] = H["qi"] + 1
        H["depth"] = c[2]
        H["kids"], H["ki"] = Q(c[1]), 1
        if os["clock"]() >= r then
          return false
        end
      end
      local c, m = H["kids"], H["depth"]
      while H["ki"] <= #c do
        local S = c[H["ki"]]
        H["ki"] = H["ki"] + 1
        if m > 1 then
          H["budget"] = H["budget"] - 1
        end
        local U, v, X = nil, false, false
        if m == 1 then
          U = V(S)
          local H = q["topSeen"][U]
          if H then
            v = true
            X = H == 2
          end
        end
        if not v then
          y(S, false)
          if m < 3 and (H["deep"] or m == 1) then
            local H = Y(S)
            local r, c = pcall(
              function()
                return S["ClassName"]
              end
            )
            X = not B[H] and (r and c == "Folder" or H == "world")
          end
          if U then
            q["topSeen"][U] = X and 2 or 1
          end
        end
        if X and (H["deep"] and m < 3) then
          H["queue"][#H["queue"] + 1] = {S; m + 1}
        end
        if H["ki"] % 8 == 0 and os["clock"]() >= r then
          return false
        end
      end
      H["kids"] = nil
      if not H["deep"] then
        break
      end
    end
    q["job"] = nil
    return true
  end
  local function Z()
    local r = os["clock"]()
    local c, S, U = {}, {}, {}
    for H, v in pairs(m["found"]) do
      local X, n = pcall(
        function()
          return v["inst"]["Parent"]
        end
      )
      if not (X and n) or not v["kind"]["on"] then
        m["found"][H] = nil
      else
        if v["zone"] and not v["kind"]["zoneOnly"] then
          if v["modelKey"] and not m["found"][v["modelKey"]] then
            v["modelKey"] = nil
          end
          if not v["modelKey"] and r >= (v["modelAt"] or 0) then
            v["modelAt"] = r + 2
            local H = s(v["inst"])
            if H then
              local r = V(H)
              if m["found"][r] then
                v["modelKey"] = r
              else
                U[#U + 1] = {["model"] = H; ["key"] = r; ["kind"] = v["kind"], ["zoneEntry"] = v}
              end
            end
          end
        end
        if not (v["part"] and b(v["part"])) then
          v["part"] = nil
          if r >= (v["partAt"] or 0) then
            v["partAt"] = r + 3
            v["part"] = N(v["inst"])
          end
        end
        if v["part"] then
          c[#c + 1] = v
          if not v["zone"] then
            S[v["kind"]] = true
          end
        end
      end
    end
    for H, r in ipairs(U) do
      local U = N(r["model"])
      if U then
        local H = {
          ["inst"] = r["model"];
          ["key"] = r["key"],
          ["kind"] = r["kind"];
          ["zone"] = false,
          ["label"] = r["kind"]["label"],
          ["part"] = U
        }
        m["found"][r["key"]] = H
        r["zoneEntry"]["modelKey"] = r["key"]
        c[#c + 1] = H
        S[r["kind"]] = true
      end
    end
    local v = {}
    for r, c in ipairs(c) do
      if not (c["zone"] and S[c["kind"]]) and #v < H["max_targets"] then
        v[#v + 1] = c
      end
    end
    table["sort"](
      v,
      function(H, r)
        return (H["zone"] and 1 or 0) < (r["zone"] and 1 or 0)
      end
    )
    local X = {}
    for H, r in ipairs(v) do
      local c = b(r["part"])
      local m = false
      if c then
        for H, S in ipairs(X) do
          if S["kind"] == r["kind"] and (S["pos"] and (S["pos"] - c)["Magnitude"] < 40) then
            m = true
            break
          end
        end
      end
      if not m then
        r["pos"] = c
        X[#X + 1] = r
      end
    end
    c = X
    m["targets"] = c
    if #c > 0 and not m["announced"] then
      m["announced"] = true
      if f then
        pcall(
          function()
            f:Notify(
              {
                ["title"] = "migration";
                ["text"] = c[1]["label"] .. " detected";
                ["duration"] = 8,
                ["key"] = "whale_spawn"
              }
            )
          end
        )
      end
    elseif #c == 0 then
      m["announced"] = false
    end
  end
  local function F(r)
    local c = m["pool"][r]
    if c then
      return c
    end
    local S, U = FischMacro["draw"]("Circle"), FischMacro["draw"]("Text")
    pcall(
      function()
        S["Filled"] = true
        S["NumSides"] = 24
      end
    )
    S["Radius"] = H["dot_radius"]
    U["Size"] = H["text_size"]
    pcall(
      function()
        U["Font"] = Drawing["Fonts"]["UI"]
        U["Center"] = true
        U["Outline"] = true
      end
    )
    S["Visible"], U["Visible"] = false, false
    c = {["dot"] = S, ["text"] = U}
    m["pool"][r] = c
    return c
  end
  local function z()
    for H, r in ipairs(m["pool"]) do
      pcall(
        function()
          r["dot"]["Visible"] = false
          r["text"]["Visible"] = false
        end
      )
    end
    D = 0
  end
  local function W(H)
    if not H then
      return
    end
    pcall(
      function()
        H:Disconnect()
      end
    )
    for r = #FischMacro["conns"], 1, -1 do
      if FischMacro["conns"][r] == H then
        table["remove"](FischMacro["conns"], r)
        break
      end
    end
  end
  local function u()
    local r = os["clock"]()
    if q["job"] then
      if L() then
        Z()
        q["nextJob"] = os["clock"]() + H["scan_every"]
      end
    elseif r >= q["nextJob"] then
      local H = r >= q["nextDeep"]
      if H then
        q["nextDeep"] = r + 8
      end
      t(H)
    end
    local c = Workspace["CurrentCamera"]
    if r >= q["nextOrigin"] then
      q["nextOrigin"] = r + .2
      q["origin"] = R()
    end
    local U = q["origin"]
    local v = 0
    local function X(H, r, S)
      local X, D, A = FischMacro["w2s"](c, H)
      if not (A and (X and D)) then
        return
      end
      v = v + 1
      local Y = F(v)
      if Y["color"] ~= S then
        Y["dot"]["Color"], Y["text"]["Color"], Y["color"] = S, S, S
      end
      Y["dot"]["Position"] = Vector2["new"](X, D)
      local b = m["showDistance"] and U and string["format"](" [%dm]", math["floor"]((H - U)["Magnitude"] + .5)) or ""
      Y["text"]["Text"] = r .. b
      Y["text"]["Position"] = Vector2["new"](X, D - 16)
      Y["dot"]["Visible"], Y["text"]["Visible"] = true, true
    end
    if c then
      for H, r in ipairs(m["targets"]) do
        local c = b(r["part"])
        if c then
          X(c, r["label"], r["kind"]["color"])
        end
      end
      if m["showStarts"] then
        for r, c in ipairs(START_POINTS or ({})) do
          X(c["pos"], c["label"], H["start_color"])
        end
      end
    end
    for H = v + 1, D, 1 do
      local r = m["pool"][H]
      if r then
        r["dot"]["Visible"], r["text"]["Visible"] = false, false
      end
    end
    D = v
  end
  local function p(H)
    m["enabled"] = H and true or false
    if not m["enabled"] then
      W(U)
      W(v)
      U, v = nil, nil
      m["found"], m["targets"], m["announced"] = {}, {}, false
      q["job"], q["nextJob"], q["nextDeep"] = nil, 0, 0
      O()
      z()
      return
    end
    if U then
      return
    end
    q["job"], q["nextJob"], q["nextDeep"] = nil, 0, 0
    U = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          local H, r = pcall(u)
          if not H then
            m["lastErr"] = tostring(r)
          end
        end
      )
    )
  end
  function m.setType(H, c)
    local S = false
    for r, m in ipairs(r) do
      if m["id"] == H then
        m["on"] = c and true or false
      end
      S = S or m["on"]
    end
    if not S then
      m["found"] = {}
    end
    local U = {}
    for H, r in ipairs(m["targets"]) do
      if r["kind"]["on"] then
        U[#U + 1] = r
      end
    end
    m["targets"] = U
    q["job"], q["nextJob"], q["nextDeep"] = nil, 0, 0
    O()
    p(S)
  end
  m["setEnabled"] = p
  function m.setShowStarts(H)
    m["showStarts"] = H and true or false
  end
  function m.setShowDistance(H)
    m["showDistance"] = H and true or false
  end
  function m.teleport(H)
    local r, c
    local S = R()
    for m, U in ipairs(m["targets"]) do
      local v = (not H or U["kind"]["id"] == H) and b(U["part"])
      if v then
        local H = S and (v - S)["Magnitude"] or 0
        if not c or H < c then
          r, c = v, H
        end
      end
    end
    if not r then
      notify("no migration whale found right now.", "", 3)
      return false
    end
    local U = g()
    if not U then
      return false
    end
    pcall(
      function()
        U["AssemblyLinearVelocity"] = Vector3["new"](0, 0, 0)
        U["Velocity"] = Vector3["new"](0, 0, 0)
      end
    )
    U["CFrame"] = CFrame["new"](r["X"], r["Y"] + 8, r["Z"])
    return true
  end
  function m.destroy()
    m["setEnabled"](false)
    for H, r in ipairs(m["pool"]) do
      pcall(
        function()
          r["dot"]:Remove()
        end
      )
      pcall(
        function()
          r["text"]:Remove()
        end
      )
    end
    m["pool"] = {}
  end
end
do
  local H = {["Starfall Totem"] = 5, ["Cosmic Relic"] = 4; ["Lunar Thread"] = 3, ["Basalt"] = 2, ["Rock"] = 1}
  local r = {
    ["checkInterval"] = 1.5,
    ["labelInterval"] = .25,
    ["dotRadius"] = 3,
    ["textSize"] = 13,
    ["color"] = Color3["fromRGB"](255, 255, 255);
    ["showDistance"] = true
  }
  local m = {
    ["enabled"] = false;
    ["pool"] = {};
    ["targets"] = {},
    ["lastErr"] = nil,
    ["selectedItems"] = {
      ["Rock"] = true;
      ["Basalt"] = true;
      ["Cosmic Relic"] = true;
      ["Lunar Thread"] = true;
      ["Starfall Totem"] = true
    }
  }
  local v, X = 0, 0
  local D, A = 0, nil
  local function Y(H)
    local r = H:FindFirstChild("Root")
    if r then
      return r["Position"]
    end
    for H, r in ipairs(H:GetChildren()) do
      local c, m = pcall(
        function()
          return r["Position"]
        end
      )
      if c and (typeof(m) == "Vector3" and r["Name"] ~= "KillPart") then
        return m
      end
    end
  end
  local function b(H, r)
    local c, m = pcall(
      function()
        return H["Position"]
      end
    )
    if c and typeof(m) == "Vector3" then
      return m
    end
    local S, U = pcall(
      function()
        return H:GetDescendants()
      end
    )
    if S then
      for H, r in ipairs(U) do
        local c, m = pcall(
          function()
            return r["Position"]
          end
        )
        if c and typeof(m) == "Vector3" then
          return m
        end
      end
    end
    return r
  end
  local function a()
    local H, r = pcall(
      function()
        local H = getLocalPlayer()
        local r = H and (H["Character"] or Workspace:FindFirstChild(H["Name"]))
        local c = r and r:FindFirstChild("HumanoidRootPart")
        return c and c["Position"]
      end
    )
    return H and r or nil
  end
  local function N()
    local r, c = pcall(
      function()
        local r = {}
        local c = a()
        for S, U in ipairs(Workspace:GetChildren()) do
          if U["Name"] == "StarCrater" then
            local S = Y(U)
            if S then
              for U, v in ipairs(U:GetChildren()) do
                if H[v["Name"]] and m["selectedItems"][v["Name"]] then
                  local H = b(v, S)
                  r[#r + 1] = {["item"] = v["Name"]; ["pos"] = H, ["dist"] = c and (H - c)["Magnitude"] or math["huge"]}
                  break
                end
              end
            end
          end
        end
        table["sort"](
          r,
          function(H, r)
            return H["dist"] < r["dist"]
          end
        )
        return r
      end
    )
    if r then
      m["targets"] = c
      m["lastErr"] = nil
    else
      m["targets"] = {}
      m["lastErr"] = tostring(c)
    end
  end
  local function V(H)
    local c = m["pool"][H]
    if c then
      return c
    end
    local S = FischMacro["draw"]("Circle")
    pcall(
      function()
        S["Filled"] = true
        S["NumSides"] = 24
      end
    )
    S["Radius"], S["Color"], S["Visible"] = r["dotRadius"], r["color"], false
    local U = FischMacro["draw"]("Text")
    U["Size"] = r["textSize"]
    pcall(
      function()
        U["Font"] = Drawing["Fonts"]["UI"]
        U["Center"] = true
        U["Outline"] = true
      end
    )
    U["Color"], U["Visible"] = r["color"], false
    c = {["dot"] = S, ["text"] = U; ["target"] = nil}
    m["pool"][H] = c
    return c
  end
  local function y(H)
    for r, c in ipairs(m["pool"]) do
      pcall(
        function()
          c["dot"]["Visible"] = H
          c["text"]["Visible"] = H
        end
      )
    end
    if not H then
      D = 0
    end
  end
  local function P()
    if m["conn"] then
      local H = m["conn"]
      pcall(
        function()
          H:Disconnect()
        end
      )
      for r = #FischMacro["conns"], 1, -1 do
        if FischMacro["conns"][r] == H then
          table["remove"](FischMacro["conns"], r)
          break
        end
      end
      m["conn"] = nil
    end
    y(false)
  end
  function m.setEnabled(H)
    m["enabled"] = H and true or false
    if not m["enabled"] then
      P()
      return
    end
    if m["conn"] then
      return
    end
    v = 0
    m["conn"] = FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          local H, c = pcall(
            function()
              local H = os["clock"]()
              if H >= v then
                v = H + r["checkInterval"]
                N()
              end
              local c = H - X >= r["labelInterval"]
              if c then
                X, A = H, a()
              end
              local U = 0
              local Y = Workspace["CurrentCamera"]
              if Y then
                for H, m in ipairs(m["targets"]) do
                  local S, v, X = FischMacro["w2s"](Y, m["pos"] + Vector3["new"](0, 2, 0))
                  if X and (S and v) then
                    U = U + 1
                    local H = V(U)
                    local X = Vector2["new"](S, v)
                    H["dot"]["Position"] = X
                    H["dot"]["Visible"] = true
                    if H["target"] ~= m or c then
                      H["target"] = m
                      local c = r["showDistance"] and (A and string["format"](" [%dm]", math["floor"]((m["pos"] - A)["Magnitude"]))) or ""
                      H["text"]["Text"] = m["item"] .. c
                    end
                    H["text"]["Position"] = Vector2["new"](S, v - 16)
                    H["text"]["Visible"] = true
                  end
                end
              end
              for H = U + 1, D, 1 do
                local r = m["pool"][H]
                if r then
                  r["dot"]["Visible"], r["text"]["Visible"] = false, false
                end
              end
              D = U
            end
          )
          if not H then
            m["lastErr"] = tostring(c)
          end
        end
      )
    )
  end
  function m.toggle()
    m["setEnabled"](not m["enabled"])
  end
  function m.setShowDistance(H)
    r["showDistance"] = H and true or false
  end
  function m.setSelectedItems(H)
    local r = {}
    if type(H) == "table" then
      for H, c in pairs(H) do
        if type(H) == "number" and type(c) == "string" then
          r[c] = true
        elseif c then
          r[H] = true
        end
      end
    end
    m["selectedItems"] = r
    v = 0
    N()
  end
  local function B(H)
    if not H then
      return false
    end
    local r = getLocalPlayer()
    local c = r and r["Character"]
    local m = c and c:FindFirstChild("HumanoidRootPart")
    if not m then
      return false
    end
    pcall(
      function()
        m["AssemblyLinearVelocity"] = Vector3["new"](0, 0, 0)
        m["Velocity"] = Vector3["new"](0, 0, 0)
      end
    )
    m["CFrame"] = CFrame["new"](H["X"], H["Y"] + 7, H["Z"])
    return true
  end
  local function w(H)
    if not H then
      return false
    end
    return B(H["pos"])
  end
  function m.teleportNearest()
    N()
    if m["lastErr"] then
      return false
    end
    return w(m["targets"][1])
  end
  function m.destroy()
    m["setEnabled"](false)
    for H, r in ipairs(m["pool"]) do
      for H, r in ipairs({r["dot"]; r["text"]}) do
        pcall(
          function()
            r:Remove()
          end
        )
      end
    end
    m["pool"] = {}
    if rawget(_G, "FSE") == m then
      _G["FSE"] = nil
    end
    if FischMacro["starfallEsp"] == m then
      FischMacro["starfallEsp"] = nil
    end
  end
  FischMacro["starfallEsp"] = m
  _G["FSE"] = m
end
local Hn = {}
Hn["locations"] = {
  ["Obsidian Pocket"] = Vector3["new"](141.56, -6551, 48.81);
  ["Boreal Hollow"] = Vector3["new"](854.15, -2603.62, 1606.92),
  ["Grand Reef"] = Vector3["new"](-3577.17, 162.33, 503.51);
  ["Desolate Deep"] = Vector3["new"](-1512.57, -234.7, -2862.52),
  ["Glacial Grotto (Summit)"] = Vector3["new"](19990.91, 1142.24, 5550.1);
  ["Atlantis"] = Vector3["new"](-4343.68, -602.31, 1813.18),
  ["Boreal Pines"] = Vector3["new"](21575.56, 141.52, 4137.94),
  ["Castaway Cliff"] = Vector3["new"](384.89, 207.49, -1818.55),
  ["Everturn Forest"] = Vector3["new"](2426.63, 149.82, -2500.87),
  ["Forsaken Shores"] = Vector3["new"](-2584.73, 167.55, 1608.71);
  ["Lost Jungle"] = Vector3["new"](-2707.33, 158.2, -2060.92),
  ["Moosewood"] = Vector3["new"](486.56, 157.84, 268.3);
  ["Mushgrove"] = Vector3["new"](2697.28, 140.33, -756.55),
  ["Roslit Bay"] = Vector3["new"](-1486.62, 142.08, 704.4);
  ["Scoria Reach"] = Vector3["new"](-5108.09, 145.09, -1456.06),
  ["Snowcap Island"] = Vector3["new"](2687.71, 160.31, 2385.95),
  ["Sunstone Island"] = Vector3["new"](-986.11, 208.64, -1074.15),
  ["Terrapin"] = Vector3["new"](-132.3, 188.15, 1952.43);
  ["Tidefall"] = Vector3["new"](3133.05, -1081.1, 788.25);
  ["Treasure Island"] = Vector3["new"](8284, 195, -17093),
  ["Poseidon's Storm of Floods"] = Vector3["new"](-8985.58, -3191.38, 780.49),
  ["Abyssal Zenith"] = Vector3["new"](-13541, -11048, 154),
  ["Brine Pool"] = Vector3["new"](-1795, -142, -3331),
  ["Ancient Archives"] = Vector3["new"](-3162.13, -747.21, 1701.17);
  ["Enchanted Crevice"] = Vector3["new"](681.17, -754.03, -472.44),
  ["Luminescent Cavern"] = Vector3["new"](-1013, -313, -4038),
  ["Cursed Isle"] = Vector3["new"](1860, 135, 1210),
  ["Zeus's Thunder of Chaos"] = Vector3["new"](-8878, -3539, 594),
  ["Living Garden"] = Vector3["new"](-2401, -316, -2771);
  ["Carrot Garden"] = Vector3["new"](3732, -1127, -1080);
  ["Northern Expedition"] = Vector3["new"](19512.69, 132.67, 5303.36),
  ["Above The Clouds"] = Vector3["new"](1489.51, 2601.67, -1718.3),
  ["Ancient Isle"] = Vector3["new"](6069, 224, 262),
  ["Mineshaft"] = Vector3["new"](-684, -864, -74),
  ["Overgrowth Caves"] = Vector3["new"](20269.78, 273.2, 5557.13);
  ["Cryogenic Canal"] = Vector3["new"](19956.81, 635.28, 5717.43),
  ["Glacial Grotto (Cave)"] = Vector3["new"](20007.97, 1035.2, 5699.71),
  ["Bellona's Frenzy of War"] = Vector3["new"](-8667.92, -2361.67, 757.59);
  ["Apollo's Song of Light"] = Vector3["new"](-8707.94, -2904.53, 731.84),
  ["Hades' Underworld of Indefinite"] = Vector3["new"](-8649, -4243, 434),
  ["Olympian Fissure"] = Vector3["new"](-8830, -4243, -147),
  ["Challenger's Deep"] = Vector3["new"](-775, -3283, -675),
  ["Volcanic Vents"] = Vector3["new"](-3390, -2263, 3822),
  ["Calm Zone"] = Vector3["new"](-4336, -11174, 3704),
  ["Veil of the Forsaken"] = Vector3["new"](-2361, -11184, -7073);
  ["Cultist Lair"] = Vector3["new"](4476, -1997, -4676),
  ["Crystal Cove"] = Vector3["new"](1364, -612, 2472),
  ["Keepers Altar"] = Vector3["new"](1296, -805, -296);
  ["Snowburrow"] = Vector3["new"](2784, 141, 2557),
  ["Collapsed Ruins"] = Vector3["new"](3136, -1102, 1611);
  ["Crowned Ruins"] = Vector3["new"](3126, -1126, 2039),
  ["Coral Bastion"] = Vector3["new"](2544, -1098, 849),
  ["Sunken Reliquary"] = Vector3["new"](2950, -1102, 443),
  ["Roslit Volcano"] = Vector3["new"](-1893, 173, 314),
  ["Drylands"] = Vector3["new"](-6455.02, 204.97, -1539.97),
  ["Vertigo"] = Vector3["new"](-107, -515, 1143);
  ["The Depths"] = Vector3["new"](608, -712, 1230),
  ["Crimson Cavern"] = Vector3["new"](-1035, -360, -4800),
  ["Toxic Grove"] = Vector3["new"](-2745, -317, -2272),
  ["Poseidons Temple"] = Vector3["new"](-3950, -550, 968);
  ["Nectar Den"] = Vector3["new"](-2066, -327, -3125);
  ["Sunken Depths"] = Vector3["new"](-4938.35, -595.12, 1840.24);
  ["Ethereal Abyss"] = Vector3["new"](-3792.98, -564.27, 1828.82),
  ["Kraken Lair"] = Vector3["new"](-4380.05, -996.26, 2052.43),
  ["Zeus' Sanctuary"] = Vector3["new"](-4294, -627, 2655);
  ["Astral Observatory"] = Vector3["new"](842.98, -2603.62, 1619.96),
  ["Blue Moon - First Sea"] = Vector3["new"](2685.14, 141.51, 2582.13),
  ["Skycrest"] = Vector3["new"](2779.58, 1621.31, 830.14),
  ["The Deep"] = Vector3["new"](385.44, -2238.58, -11910.56),
  ["Outer Deep"] = Vector3["new"](-436.9, -2367.8, -12685.32);
  ["Gloomy Crevice"] = Vector3["new"](134.63, -2512.3, -11836.59);
  ["Lower Deep"] = Vector3["new"](1708.02, -2805.78, -11772.06),
  ["Atlantean Storm"] = Vector3["new"](-3866, 154, 445),
  ["Frigid Cavern"] = Vector3["new"](19845.54, 440.16, 5633.05)
}
Hn["poi"] = {
  ["Obsidian Trench"] = Vector3["new"](-1668.61, -12350.83, 62.88),
  ["Toucan"] = Vector3["new"](-2933, 275, -2156),
  ["Rodtp"] = Vector3["new"](19227, 395.9, 6028.3),
  ["Statue of Sovereignty"] = Vector3["new"](17.04, 166.1, -1048.24),
  ["The Arch"] = Vector3["new"](1005.03, 131.32, -1241.27),
  ["Haddock Rock"] = Vector3["new"](-464.45, 160.01, -454.63),
  ["Earmark Island"] = Vector3["new"](1272.97, 140.1, 542.9),
  ["Birch Cay"] = Vector3["new"](1747.19, 143, -2449.68),
  ["Harvesters Spike"] = Vector3["new"](-1254.81, 137.25, 1556.77);
  ["Heaven"] = Vector3["new"](1459.48, 8876.25, -1717.73);
  ["Hawaii"] = Vector3["new"](-1346, 130, -39935),
  ["Meteor"] = Vector3["new"](5733, 184, 625);
  ["Ghosts Tavern"] = Vector3["new"](268, 800, -6864),
  ["Underground Music Venue"] = Vector3["new"](2037, -644, 2474);
  ["Oscars Locker"] = Vector3["new"](213.22, -394.45, 3534.9);
  ["The Laboratory"] = Vector3["new"](-1934, 224, -449);
  ["Shady Bazaar"] = Vector3["new"](-2941, -1029, 6178);
  ["Forgotten Temple"] = Vector3["new"](-5286, -1759, -10000),
  ["Thalassar's Secret"] = Vector3["new"](2897, -579, 1177),
  ["Detonator's Rest"] = Vector3["new"](-1409, -902, -3493);
  ["Aether"] = Vector3["new"](-146, -654, 966),
  ["Trident Temple"] = Vector3["new"](-1480, -225, -2242);
  ["Zeus's Rod Room"] = Vector3["new"](-4294, -627, 2655),
  ["Volcanic Depths (Pool)"] = Vector3["new"](-3345, -2026, 4084),
  ["Challangers Deep (Pool)"] = Vector3["new"](747, -3353, -1566);
  ["Mossjaw Rest"] = Vector3["new"](-4928.72, -1792.56, -10168.67),
  ["Forsaken Shores Pond"] = Vector3["new"](-2665.24, 167.5, 1754.01),
  ["Claypans - Drylands"] = Vector3["new"](-5765.58, 137, -915.12);
  ["Sunken Reservoir"] = Vector3["new"](-6627.04, 158.68, -1247.25);
  ["Abaia's Chamber - Skycrest"] = Vector3["new"](3412.14, 1562.36, 950.12);
  ["Shark Sanctuary"] = Vector3["new"](-4027.41, -1890.38, -744.47),
  ["button1"] = Vector3["new"](400, 135, 265);
  ["button2"] = Vector3["new"](5506, 147, -315),
  ["button3"] = Vector3["new"](2930, 281, 2594),
  ["button4"] = Vector3["new"](-1715, 149, 737),
  ["button5"] = Vector3["new"](-2566, 181, 1353),
  ["Blue crystal"] = Vector3["new"](20125, 211, 5449);
  ["Green Crystal"] = Vector3["new"](19873, 448, 5556),
  ["Yellow Crystal"] = Vector3["new"](19488, 335, 5553),
  ["Door"] = Vector3["new"](19986, 906, 5453),
  ["Scoria Mines"] = Vector3["new"](-4544.53, -707.31, -2032.08);
  ["Hall of Whispers"] = Vector3["new"](4346.09, -2234.82, -4679.79),
  ["Passage of Oaths"] = Vector3["new"](4284.83, -2483.02, -4680.36),
  ["The Sanctum"] = Vector3["new"](4373.79, -2710.14, -4673.39),
  ["Inner Tidefall Castle"] = Vector3["new"](4317.5, -1100.92, 919.84);
  ["Snowcap Island - Astral Cavern"] = Vector3["new"](2637.73, -410.04, 2521.67),
  ["Boreal Pines - Astral Cavern"] = Vector3["new"](21878.31, -148.6, 4246.41);
  ["Abyssal Zenith - Astral Cavern"] = Vector3["new"](-13802.84, -11569.7, 122.17);
  ["Everturn Forest - Astral Cavern"] = Vector3["new"](2523.82, -126.48, -2498.27);
  ["Cryogenic Canal - Astral Cavern"] = Vector3["new"](-1859.83, -262.67, 4012.63),
  ["Dr. Lt Fish's Lair"] = Vector3["new"](-889, -255.83, -2698.79),
  ["Nates Cave"] = Vector3["new"](-431.82, -853.62, -1241.65);
  ["Snowcap Cave"] = Vector3["new"](2808.58, 133.82, 2729.93)
}
Hn["spotDefaults"] = {
  ["npcs"] = {
    ["marc merchant (moosewood)"] = {463.36; 150.53; 235.97};
    ["appraiser"] = {447.39; 150.55; 207.13},
    ["drowned appraiser"] = {3169.53; -1099.74, 775.32},
    ["shady appraiser"] = {-3029.78, -1029.4, 6057.22};
    ["treasure appraiser"] = {8192.86; 230.87; -17174.35},
    ["companion dealer"] = {-3010.85; -1027.17, 6121.31},
    ["shady rod dealer"] = {-2931.75; -1029.04; 6105.41};
    ["shady bait dealer"] = {-2941.66; -1029.71; 6054.81},
    ["shady rare goods dealer"] = {-2976.33, -1023.21, 6043.48};
    ["black market dealer"] = {-3052.81, -1029.4; 6065.85},
    ["shady merchant"] = {-3052.32, -1029.4; 6042.76},
    ["admin relic dealer"] = {-2970.22, -1029.79; 5946.76},
    ["scrip vender"] = {-2921.05; -1029.19; 5957.09},
    ["merlin"] = {-960, 222; -988};
    ["dr monty"] = {-10271.9, -494.02, 989.27},
    ["ro red (tryhard rod)"] = {-1920.76; 262.82, 115.06};
    ["lyren"] = {998.34, -2600.47; 1627.42},
    ["sprout"] = {-2581.32; 156.06, -2077.97},
    ["fabulous deity"] = {-4307.02; -11003, 3657.76};
    ["wind master"] = {19945.92; 1211.92, 5280.43},
    ["glorp shop"] = {-1716.97, 155, 493.97};
    ["plagued reaper"] = {-2674.58, -317.17, -2288.41},
    ["apprentice archaelogist"] = {6082.42; 194.98, 283.13},
    ["doug"] = {-1863.29, 224.69, -604.36},
    ["nick"] = {1266.13, -724.24; 1289.97};
    ["dr. crookspire"] = {-1921.43, 227; -532.82};
    ["astronomer vega"] = {-1957.62, 227, -463.49};
    ["weekly shop"] = {3004.32, 1637.95; 899.38},
    ["daily shop"] = {223.83, 138.9; 22.29};
    ["calyra"] = {-3822; -1280; 500};
    ["bubble mermaid"] = {-3550, 130, 568};
    ["divine hunter"] = {-1522.58; 131.33, 2191.83},
    ["dave"] = {1077.79; 306.4, -1217.73},
    ["keeper warden"] = {661.68; -753.54, -463.88};
    ["crazy cat lady"] = {2014.43, -644.86, 2464.13},
    ["totem carver"] = {-1023.55, 207.34, -932.27},
    ["hammi"] = {-4020.8, -1876.78; -903.1}
  },
  ["crate"] = {
    ["bait crate"] = {376.13, 137.1, 282.75},
    ["aquatic tackle box"] = {-432.49, -2388.51; -12670.59},
    ["coral geode"] = {-1643.36, -213.68, -2850.72},
    ["metal strongbox"] = {3154.78, -1100, 780.49},
    ["quality bait crate"] = {-220; 134, 1890};
    ["tropical bait crate"] = {-1045.48, 202.84; -1099.55};
    ["volcanic geode"] = {-5081.86, 145.87, -1509.32}
  },
  ["crabs"] = {
    ["crab cage"] = {474.58; 150.5, 235.19};
    ["relic crab cage"] = {2919.32; -1102.42, -75.87},
    ["coral crab cage"] = {2543.26, -1098.42; 842.7};
    ["golden crab cage"] = {3122.27; -1126.79, 1955.42},
    ["reinforced crab cage"] = {21337.81; 251.81, 3879.77}
  },
  ["aurora"] = {
    ["aurora totem 1"] = {-1813, -136.9; -3281},
    ["aurora totem 2"] = {-1836, -103, -3321};
    ["aurora totem 3"] = {-1716; -100, -3392};
    ["aurora totem 4"] = {-950, -232; -2751},
    ["aurora totem 5"] = {-1155; -329, -4366};
    ["aurora totem 6"] = {-1161, -345; -4922};
    ["aurora totem 7"] = {-934; -361, -4771};
    ["aurora totem 8"] = {-5120; 158, -1629};
    ["aurora totem 9"] = {-5502; 153, -1962},
    ["aurora totem 10"] = {-5219; 158, -1511};
    ["aurora totem 11"] = {-4508; -699; -2027},
    ["aurora totem 12"] = {15, 136; 1933},
    ["aurora totem 13"] = {4376, -2009; -4728};
    ["aurora totem 14"] = {4453, -2710, -4600},
    ["aurora totem 15"] = {4376; -2706, -4749},
    ["aurora totem 16"] = {-4061; -561; 1529};
    ["aurora totem 17"] = {-3552; -550, 924},
    ["aurora totem 18"] = {-4231, -627; 2664},
    ["aurora totem 19"] = {-3952, -673; 2421},
    ["aurora totem 20"] = {-5018; -589, 1762};
    ["aurora totem 21"] = {-9068, -2346, 1050},
    ["aurora totem 22"] = {-8972, -2272; 150};
    ["aurora totem 23"] = {-8560, -2881; 847};
    ["aurora totem 24"] = {-8700; -2838, 786},
    ["aurora totem 25"] = {-9084, -2799, 860};
    ["aurora totem 26"] = {-8635; -3091, 504};
    ["aurora totem 27"] = {-8905; -3171; 464},
    ["aurora totem 28"] = {-7638, -4242; 426};
    ["aurora totem 29"] = {-8406, -4250; 148},
    ["aurora totem 30"] = {-8279; -4252, 596},
    ["aurora totem 31"] = {-8699, -4196; -521},
    ["aurora totem 32"] = {-8685, -4243; -313},
    ["aurora totem 33"] = {-8862; -4303, -892};
    ["aurora totem 34"] = {-8904, -4300; -8784};
    ["aurora totem 35"] = {-2885, 142; -2258};
    ["aurora totem 36"] = {-2819; -286, -2431};
    ["aurora totem 37"] = {-2437, -267; -2557};
    ["aurora totem 38"] = {-2584; -309, -3109},
    ["aurora totem 39"] = {-2570, -310; -2928};
    ["aurora totem 40"] = {-1934; -302, -3349},
    ["aurora totem 41"] = {-1885, 354, 198};
    ["aurora totem 42"] = {-3393, -1974; 3887},
    ["aurora totem 43"] = {-2941; -1954, 4252},
    ["aurora totem 44"] = {-4418, -11167; 1595};
    ["aurora totem 45"] = {-106, -566; 1578},
    ["aurora totem 46"] = {-87, -724, 1154};
    ["aurora totem 47"] = {908, -620, 616},
    ["aurora totem 48"] = {1007; -596, 1212},
    ["aurora totem 49"] = {1357, -614; 2357},
    ["aurora totem 50"] = {6026, 258, 589};
    ["aurora totem 51"] = {5944; 154; 453},
    ["aurora totem 52"] = {-3105, -756, 1667},
    ["aurora totem 53"] = {-3222, -768, 1866},
    ["aurora totem 54"] = {3038, -1102; 431},
    ["aurora totem 55"] = {4630, -1083; 835},
    ["aurora totem 56"] = {4311; -1086, 1045};
    ["aurora totem 57"] = {2999; -1126, 2046};
    ["aurora totem 58"] = {2383, -1011, 747};
    ["aurora totem 59"] = {20260; 273; 5596};
    ["aurora totem 60"] = {19862; 424; 5390},
    ["aurora totem 61"] = {20016; 900, 5675};
    ["aurora totem 62"] = {20067; 1226; 5413};
    ["aurora totem 63"] = {21236; 617, 3561},
    ["aurora totem 64"] = {21779.2; 132.7; 3909.5},
    ["aurora totem 65"] = {-711, -864; -9};
    ["aurora totem 66"] = {-790; -812; -316},
    ["aurora totem 67"] = {-265, -897, -99},
    ["aurora totem 68"] = {1523, -802; -238},
    ["aurora totem 69"] = {790; -716, -14},
    ["aurora totem 70"] = {567, 281; -2121},
    ["aurora totem 71"] = {285, 211, -2233};
    ["aurora totem 72"] = {-2796; 208, 1542},
    ["aurora totem 73"] = {2884; 136, 2705};
    ["aurora totem 74"] = {2794; 89; 2498};
    ["aurora totem 75"] = {1821; -324, -2440}
  };
  ["totems"] = {
    ["sundial totem"] = {-1148.38; 134.5; -1075.72};
    ["clearcast totem"] = {702.58, 252.38, 305.73},
    ["tempest totem"] = {34.75, 132.5; 1943.82};
    ["windset totem"] = {2849.92, 178.21, 2702.83},
    ["smokescreen totem"] = {2790; 140; -625},
    ["eclipse totem"] = {5966.12; 274.11; 838.94},
    ["meteor totem"] = {-1948.15; 275.36; 230.72};
    ["avalanche totem"] = {19711; 468; 6059},
    ["blizzard totem"] = {20148; 743, 5804},
    ["zeus storm totem"] = {-4321.35; -627.72, 2686.35},
    ["poseidon wrath totem"] = {-3955, -555, 855},
    ["blue moon totem"] = {2717; 141, 2480},
    ["dripstone collapse totem"] = {3149.58; -1100.05, 787.77}
  },
  ["eventLocations"] = {},
  ["eventNpcs"] = {}
}
function Hn.resolve(H, r)
  if not r then
    return Hn["resolve"](H, Hn["locations"]) or Hn["resolve"](H, Hn["poi"])
  end
  if type(H) ~= "string" then
    return nil
  end
  local c = string["lower"](H or "")
  for H, r in pairs(r) do
    if string["lower"](H) == c then
      return r
    end
  end
  return nil
end
function Hn.toPos(H, r, c)
  local m = g()
  if not m then
    return false
  end
  pcall(
    function()
      m["CFrame"] = CFrame["new"](H, r, c)
    end
  )
  return true
end
function Hn.to(H, r)
  local c = Hn["resolve"](H, r)
  if not c then
    return false
  end
  return Hn["toPos"](c["X"], c["Y"], c["Z"])
end
local rn = {["_list"] = {}; ["_lastScan"] = 0}
function rn.collect()
  local H, r = {}, {}
  local function c(H)
    if not H then
      return nil
    end
    local r, c = pcall(
      function()
        local r = H["Position"]
        return r and r["X"] ~= nil and r or nil
      end
    )
    return r and c or nil
  end
  local function m(m)
    local S = c(J(m, "HumanoidRootPart")) or c(J(m, "Head"))
    if not S then
      for H, r in ipairs(Q(m)) do
        S = c(r)
        if S then
          break
        end
      end
    end
    if not S then
      return
    end
    local U = m["Name"] .. "@" .. math["floor"](S["X"]) .. "," .. math["floor"](S["Z"])
    if not r[U] then
      r[U] = true
      H[#H + 1] = {["name"] = m["Name"]; ["pos"] = S}
    end
  end
  local function U(H, r)
    if not H or r > 3 then
      return
    end
    for H, c in ipairs(Q(H)) do
      if J(c, "Humanoid") or J(c, "HumanoidRootPart") then
        m(c)
      elseif #Q(c) > 0 then
        U(c, r + 1)
      end
    end
  end
  U(J(J(Workspace, "world"), "npcs"), 1)
  U(J(Workspace, "npcs"), 1)
  pcall(
    function()
      for H, r in ipairs(game:GetService("CollectionService"):GetTagged("NewNpc")) do
        m(r)
      end
    end
  )
  return H
end
function rn.snapshot(H)
  local r = tick() * 1000
  if r - (rn["_lastScan"] or 0) >= (H or 10000) then
    rn["_lastScan"] = r
    rn["_list"] = rn["collect"]()
  end
  return rn["_list"] or ({})
end
local cn = {}
cn["catalog"] = {
  {
    ["name"] = "Flimsy Rod",
    ["zone"] = "Moosewood";
    ["pos"] = Vector3["new"](470, 151, 232),
    ["how"] = "Starter rod - you spawn with it"
  };
  {
    ["name"] = "Training Rod",
    ["zone"] = "Moosewood",
    ["pos"] = Vector3["new"](465, 150, 230);
    ["npc"] = "Marc Merchant";
    ["how"] = "Merchant - 300 C$"
  };
  {
    ["name"] = "Plastic Rod";
    ["zone"] = "Moosewood",
    ["pos"] = Vector3["new"](463.36, 150.53, 235.97),
    ["npc"] = "Marc Merchant";
    ["how"] = "Merchant - 900 C$"
  };
  {
    ["name"] = "Carbon Rod";
    ["zone"] = "Moosewood";
    ["pos"] = Vector3["new"](463.36, 150.53, 235.97),
    ["npc"] = "Marc Merchant";
    ["how"] = "Merchant - 2,000 C$"
  };
  {
    ["name"] = "Fast Rod",
    ["zone"] = "Moosewood";
    ["pos"] = Vector3["new"](463.36, 150.53, 235.97);
    ["npc"] = "Marc Merchant",
    ["how"] = "Merchant - 2,000 C$"
  },
  {
    ["name"] = "Long Rod";
    ["zone"] = "Moosewood";
    ["pos"] = Vector3["new"](463.36, 150.53, 235.97);
    ["npc"] = "Marc Merchant",
    ["how"] = "Merchant - 4,500 C$"
  },
  {
    ["name"] = "Lucky Rod";
    ["zone"] = "Moosewood",
    ["pos"] = Vector3["new"](463.36, 150.53, 235.97);
    ["npc"] = "Marc Merchant";
    ["how"] = "Merchant - 5,250 C$"
  },
  {
    ["name"] = "Steady Rod",
    ["zone"] = "Roslit Bay";
    ["pos"] = Vector3["new"](-1499.41, 141.43, 750.98);
    ["npc"] = "Alfredrickus";
    ["how"] = "Blacksmith - 7,000 C$"
  };
  {
    ["name"] = "Fortune Rod",
    ["zone"] = "Roslit Bay";
    ["pos"] = Vector3["new"](-1499.41, 141.43, 750.98),
    ["npc"] = "Alfredrickus",
    ["how"] = "Blacksmith - 12,750 C$"
  },
  {
    ["name"] = "Rapid Rod",
    ["zone"] = "Roslit Bay",
    ["pos"] = Vector3["new"](-1499.41, 141.43, 750.98);
    ["npc"] = "Alfredrickus";
    ["how"] = "Merchant - 14,000 C$"
  };
  {
    ["name"] = "Magma Rod";
    ["zone"] = "Roslit Bay",
    ["pos"] = Vector3["new"](-1850, 165, 160);
    ["npc"] = "Orc";
    ["how"] = "Quest: give the Orc a Pufferfish (teleport lands at the Orc)"
  },
  {
    ["name"] = "Cinder Block Rod";
    ["zone"] = "The Laboratory";
    ["pos"] = Vector3["new"](-1970, 260, -530),
    ["how"] = "Hand-marked spot at The Laboratory (added 2026-09-06) - acquisition not catalogued"
  };
  {
    ["name"] = "Magnet Rod",
    ["zone"] = "Terrapin Island";
    ["pos"] = Vector3["new"](-234.2, 141.85, 1955.3);
    ["how"] = "Shipwright - 15,000 C$"
  },
  {
    ["name"] = "Reinforced Rod";
    ["zone"] = "Desolate Deep",
    ["pos"] = Vector3["new"](-990, -245, -2695),
    ["how"] = "Secret merchant - 20,000 C$"
  };
  {
    ["name"] = "Trident Rod",
    ["zone"] = "Desolate Deep",
    ["pos"] = Vector3["new"](-1483, -225, -2207);
    ["how"] = "Complete Bestiary + 5 Enchant Relics - 150,000 C$ (the teleport bypasses the Enchant Relic door)"
  },
  {
    ["name"] = "Nocturnal Rod",
    ["zone"] = "Vertigo",
    ["pos"] = Vector3["new"](-144.04, -515.3, 1144.86);
    ["how"] = "Merchant - 11,000 C$"
  },
  {
    ["name"] = "Aurora Rod",
    ["zone"] = "Vertigo",
    ["pos"] = Vector3["new"](-144.04, -515.3, 1144.86);
    ["how"] = "Buy Aurora Totem (500k), activate during whirlpool - 90,000 C$"
  };
  {
    ["name"] = "Fungal Rod";
    ["zone"] = "Mushgrove Swamp";
    ["pos"] = Vector3["new"](2588.54, 132, -725.91),
    ["npc"] = "Agaric",
    ["how"] = "Quest: show Agaric an Alligator (catchable at this spot)"
  };
  {
    ["name"] = "Rod of the Exalted One";
    ["zone"] = "Mushgrove Swamp";
    ["pos"] = Vector3["new"](2232.82, -804.18, 1032.22),
    ["how"] = "Place 7 mutated Enchant Relics on the altar"
  },
  {
    ["name"] = "Kings Rod";
    ["zone"] = "Keeper's Altar (below the Statue)";
    ["pos"] = Vector3["new"](1383.54, -807.31, -303.38),
    ["how"] = "Sold at the Keeper's Altar - ~100,000 C$"
  };
  {
    ["name"] = "Destiny Rod";
    ["zone"] = "The Arch";
    ["pos"] = Vector3["new"](985.49, 131.32, -1234.51),
    ["npc"] = "Caleia",
    ["how"] = "Caleia - 190,000 C$ (needs 70% Bestiary)"
  },
  {
    ["name"] = "Sunken Rod",
    ["zone"] = "Forsaken Shores",
    ["pos"] = Vector3["new"](-2494, 133.1, 1551.27),
    ["how"] = "Find a treasure map, repair it, dig up the chest"
  },
  {
    ["name"] = "Scurvy Rod",
    ["zone"] = "Forsaken Shores",
    ["pos"] = Vector3["new"](-2825, 215, 1515);
    ["npc"] = "Jack Marrow",
    ["how"] = "Jack Marrow - 50,000 C$"
  };
  {
    ["name"] = "Rod of the Depths";
    ["zone"] = "The Depths",
    ["pos"] = Vector3["new"](1705.52, -902.53, 1441.27),
    ["how"] = "Place relics on the altars + key - 750,000 C$"
  };
  {
    ["name"] = "Relic Rod",
    ["zone"] = "Archaeological Site",
    ["tp"] = "Mineshaft",
    ["how"] = "Cave puzzle at the dig site - 8,000 C$"
  },
  {
    ["name"] = "Stone Rod";
    ["zone"] = "Ancient Isle";
    ["pos"] = Vector3["new"](5500, 143, -316);
    ["how"] = "Sold on the isle - 3,000 C$"
  };
  {
    ["name"] = "Phoenix Rod",
    ["zone"] = "Ancient Isle";
    ["pos"] = Vector3["new"](5963.22, 269.62, 851.75),
    ["how"] = "Inside the cave - 40,000 C$"
  },
  {
    ["name"] = "Mythical Rod",
    ["zone"] = "Traveling Merchant (random spawn)";
    ["how"] = "110,000 C$ when the merchant is around"
  },
  {
    ["name"] = "Midas Rod",
    ["zone"] = "Traveling Merchant (random spawn)";
    ["how"] = "55,000 C$ when the merchant is around"
  },
  {["name"] = "No-Life Rod"; ["zone"] = "Anywhere"; ["how"] = "Reach level 500"},
  {["name"] = "Seraphic Rod"; ["zone"] = "Anywhere"; ["how"] = "Reach level 1,000"},
  {
    ["name"] = "Free Spirit Rod",
    ["zone"] = "Mineshaft";
    ["pos"] = Vector3["new"](-314, -864, -81),
    ["how"] = "100% Bestiary + 200,000 C$"
  },
  {
    ["name"] = "Arctic Rod",
    ["zone"] = "Northern Summit",
    ["pos"] = Vector3["new"](19575, 135, 5310);
    ["how"] = "Base-camp merchant table - 25,000 C$"
  };
  {
    ["name"] = "Avalanche Rod";
    ["zone"] = "Northern Summit";
    ["pos"] = Vector3["new"](19771, 415, 5415),
    ["how"] = "Camp near Overgrowth Cave - 35,000 C$"
  },
  {
    ["name"] = "Crystalized Rod",
    ["zone"] = "Northern Summit",
    ["pos"] = Vector3["new"](20296, 272, 5463);
    ["how"] = "35,000 C$ - needs 2 players + a Glass Diamond"
  };
  {
    ["name"] = "Ice Warpers Rod",
    ["zone"] = "Glacial Grotto";
    ["tp"] = "Glacial Grotto (Summit)";
    ["how"] = "Unlock the 6 levers - 65,000 C$"
  },
  {
    ["name"] = "Summit Rod",
    ["zone"] = "Northern Summit (peak)",
    ["pos"] = Vector3["new"](20213.5, 736.7, 5713);
    ["how"] = "Crate at the top - 300,000 C$"
  },
  {
    ["name"] = "Heaven's Rod",
    ["zone"] = "Heaven (above the Summit)",
    ["tp"] = "Heaven",
    ["how"] = "Energy Crystals + buttons - 1,750,000 C$"
  },
  {
    ["name"] = "Champions Rod";
    ["zone"] = "Atlantis";
    ["pos"] = Vector3["new"](-4259.02, -603.21, 1870.9),
    ["how"] = "Left of the Inn Keeper - 1,000,000 C$"
  },
  {
    ["name"] = "Depthseeker Rod",
    ["zone"] = "Atlantis",
    ["pos"] = Vector3["new"](-4459.58, -605.66, 1866.08),
    ["how"] = "Merchant stall by the east bridge - 125,000 C$"
  };
  {
    ["name"] = "Tempest Rod";
    ["zone"] = "Atlantis",
    ["pos"] = Vector3["new"](-4931.56, -595.24, 1852.3),
    ["how"] = "Mythological Clock room after the Sunken Trial - 1,850,000 C$"
  };
  {
    ["name"] = "Abyssal Specter Rod",
    ["zone"] = "Atlantis",
    ["pos"] = Vector3["new"](-3802.18, -566.77, 1862.8);
    ["how"] = "Clock room after the Ethereal Abyss Trial - 1,004,269 C$"
  },
  {
    ["name"] = "Poseidon Rod";
    ["zone"] = "Poseidon's Temple (Atlantis)";
    ["pos"] = Vector3["new"](-4078.5, -558.23, 895.9);
    ["how"] = "After Poseidon's trial - 450,000 C$"
  },
  {
    ["name"] = "Zeus Rod",
    ["zone"] = "Zeus's Rod Room (Atlantis)",
    ["pos"] = Vector3["new"](-4275.86, -627.11, 2659.67);
    ["how"] = "After Zeus's trial - 500,000 C$"
  },
  {
    ["name"] = "Kraken Rod";
    ["zone"] = "Kraken Pool (Atlantis)";
    ["pos"] = Vector3["new"](-4404.55, -996.26, 2053.8);
    ["how"] = "All 4 trials + 5 clocks - 950,000 C$"
  },
  {
    ["name"] = "Volcanic Rod";
    ["zone"] = "Volcanic Vents (Mariana's Veil)",
    ["pos"] = Vector3["new"](-3175, -2030, 4020);
    ["how"] = "300,000 C$"
  },
  {
    ["name"] = "Challenger's Rod";
    ["zone"] = "Challenger's Deep (Mariana's Veil)",
    ["pos"] = Vector3["new"](740, -3350, -1530);
    ["how"] = "400,000 C$"
  };
  {
    ["name"] = "Rod of the Zenith";
    ["zone"] = "Abyssal Zenith",
    ["pos"] = Vector3["new"](-13629.56, -11035.21, 349.12);
    ["how"] = "700,000 C$"
  };
  {
    ["name"] = "Ethereal Prism Rod";
    ["zone"] = "Calm Zone Rainbow Pond (Mariana's Veil)";
    ["pos"] = Vector3["new"](-4360, -11170, 3710);
    ["how"] = "3,500,000 C$"
  },
  {
    ["name"] = "Leviathan's Fang Rod";
    ["zone"] = "Veil of the Forsaken";
    ["how"] = "Defeat the Scylla boss - 1,000,000 C$ (no fixed spot - can't teleport)"
  };
  {
    ["name"] = "Precision Rod";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 7,000 C$ + materials"
  },
  {
    ["name"] = "Resourceful Rod";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 15,000 C$ + materials"
  },
  {
    ["name"] = "Wisdom Rod";
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 50,000 C$ + materials"
  };
  {
    ["name"] = "Krampus's Rod",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 30,000 C$ + materials"
  };
  {
    ["name"] = "Seasons Rod",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives";
    ["how"] = "Level 145 - craft, 35,000 C$ + materials"
  },
  {
    ["name"] = "Riptide Rod";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives",
    ["how"] = "Level 200 - craft, 40,000 C$ + materials"
  };
  {
    ["name"] = "Voyager Rod";
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "Level 400 - craft, 30,000 C$ + materials"
  };
  {
    ["name"] = "The Lost Rod";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "Level 450 - craft, 50,000 C$ + materials"
  },
  {
    ["name"] = "Celestial Rod",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "Level 500 - craft, 100,000 C$ + materials"
  };
  {
    ["name"] = "Rod of the Eternal King",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "Level 650 - craft, 250,000 C$ + materials"
  },
  {
    ["name"] = "Rod of the Forgotten Fang",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "Level 750 - craft, 300,000 C$ + materials"
  };
  {
    ["name"] = "Abaia's Spite",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft - 750,000 C$ + materials"
  },
  {
    ["name"] = "Marrow Rod",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives";
    ["how"] = "Mysterious Marrow questline in the Drylands, then craft at the Ancient Archives"
  },
  {
    ["name"] = "Terrotrapper Rod",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "Obtained in the Drylands then crafted at Ancient Archives"
  },
  {
    ["name"] = "Scarlet Spincaster",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft - 15,000 C$ + materials"
  };
  {
    ["name"] = "Anchor n' Chain",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 5,000 C$ + materials"
  },
  {
    ["name"] = "Requiem",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 15,000,000 C$ + materials"
  };
  {
    ["name"] = "Tidemourner";
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft - 1,200,000 C$ + materials"
  };
  {
    ["name"] = "Dead Man's Rod",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 5,000,000 C$ + materials"
  };
  {
    ["name"] = "Titanium Rod",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 200,000 C$ + materials"
  },
  {
    ["name"] = "Cusk Purger",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 750,000 C$ + materials"
  },
  {
    ["name"] = "Lucid Rod",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 80,000 C$ + materials"
  };
  {
    ["name"] = "Vineweaver Rod";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft - 150,000 C$ + materials"
  },
  {
    ["name"] = "Toxic Spire Rod",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft - 170,000 C$ + materials"
  },
  {
    ["name"] = "Elder Mossripper",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives",
    ["how"] = "craft 2,500,000 C$ + materials"
  },
  {
    ["name"] = "Gardenkeeper Rod",
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft 150,000 C$ + materials"
  };
  {
    ["name"] = "Toxinburst Rod";
    ["zone"] = "Ancient Vault",
    ["tp"] = "Ancient Archives",
    ["how"] = "craft 185,000 C$ + materials"
  },
  {
    ["name"] = "Evil Pitchfork";
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives",
    ["how"] = "craft 1,666,000 C$ + materials"
  };
  {
    ["name"] = "Spiritbinder",
    ["zone"] = "Ancient Vault";
    ["tp"] = "Ancient Archives";
    ["how"] = "craft 500,000 C$ + materials"
  };
  {
    ["name"] = "Bellona's Waraxe",
    ["zone"] = "Bellona's Frenzy of War",
    ["pos"] = Vector3["new"](-8409, -2363, 729);
    ["how"] = "100% Bestiary + 5,000,000 C$"
  },
  {
    ["name"] = "Apollo's Sunshot";
    ["zone"] = "Apollo's Song of Light";
    ["pos"] = Vector3["new"](-8841.05, -2898.85, 478.91);
    ["how"] = "100% Bestiary + 17,500,000 C$"
  };
  {
    ["name"] = "Poseidon's Lance";
    ["zone"] = "Poseidon's Storm of Floods";
    ["pos"] = Vector3["new"](-8944.04, -3188.01, 418.37);
    ["how"] = "100% Bestiary + 13,000,000 C$"
  },
  {
    ["name"] = "Zeus's Thundermaul",
    ["zone"] = "Zeus's Thunder of Chaos";
    ["pos"] = Vector3["new"](-9165.15, -3380.2, 701.57);
    ["how"] = "100% Bestiary + 18,750,000 C$"
  };
  {
    ["name"] = "Hades' Soul Scythe",
    ["zone"] = "Hades' Underworld of Indefinite";
    ["pos"] = Vector3["new"](-7682.7, -4260.6, 363),
    ["how"] = "100% Bestiary + 25,000,000 C$"
  },
  {
    ["name"] = "Olympian Godbreaker",
    ["zone"] = "Olympian Fissure",
    ["pos"] = Vector3["new"](-8881.52, -4293.92, -848.7);
    ["how"] = "100% Bestiary + All Rods + 50,000,000 C$"
  };
  {
    ["name"] = "Boreal Rod",
    ["zone"] = "Boreal Pines";
    ["pos"] = Vector3["new"](21586, 134, 4151),
    ["how"] = "Merchant - 42,000 C$"
  },
  {
    ["name"] = "Cryolash",
    ["zone"] = "Boreal Pines",
    ["pos"] = Vector3["new"](21479, 186, 4059);
    ["how"] = "100% Bestiary, 3,500,000 C$"
  }
}
do
  local H = {}
  H["catalog"] = {
    {
      ["name"] = "Artisan Spear",
      ["zone"] = "Skycrest",
      ["pos"] = Vector3["new"](3006, 1637, 902),
      ["how"] = "Merchant - 30,000 C$"
    };
    {
      ["name"] = "Barbed Spear",
      ["zone"] = "Lost Jungle",
      ["pos"] = Vector3["new"](-2747.06, 160.18, -2077.26);
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Chitin Piercer",
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2747.06, 160.18, -2077.26);
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Prism Spear";
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2747.06, 160.18, -2077.26);
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Poison-Tipped Spear";
      ["zone"] = "Lost Jungle",
      ["pos"] = Vector3["new"](-2747.06, 160.18, -2077.26);
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Bone Lance",
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2747.06, 160.18, -2077.26);
      ["how"] = "Crafting Materials"
    },
    {
      ["name"] = "Poseidon's Spear";
      ["zone"] = "Poseidon's Storm of Floods";
      ["how"] = "Switching Poseidon's Lance into a Spear"
    };
    {
      ["name"] = "Mini Spear";
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2757.17, 160.18, -2081.5),
      ["how"] = "9,000 C$"
    },
    {
      ["name"] = "Flimsy Spear",
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2750.79, 160.18, -2076.79);
      ["how"] = "150 C$"
    },
    {
      ["name"] = "Steady Spear",
      ["zone"] = "Lost Jungle";
      ["pos"] = Vector3["new"](-2750.54, 160.18, -2086.38),
      ["how"] = "15,000 C$"
    },
    {
      ["name"] = "Coral Spear";
      ["zone"] = "Coral Bastion",
      ["pos"] = Vector3["new"](2389.78, -1046.45, 745.15),
      ["how"] = "75% Bestiary + 75,000 C$"
    },
    {
      ["name"] = "Withered Spear",
      ["zone"] = "Tidefall";
      ["pos"] = Vector3["new"](3146.8, -1100, 790.03),
      ["how"] = "100% Bestiary + 1,750,000 C$"
    },
    {
      ["name"] = "Royal Spear";
      ["zone"] = "Crowned Ruins";
      ["pos"] = Vector3["new"](3154.14, -1126.21, 1967.5),
      ["how"] = "100% Bestiary + 3,750,000 C$"
    }
  }
  Hn["spearCatalog"] = H["catalog"]
  local r = {}
  r["catalog"] = {
    {
      ["name"] = "Halibut Harpoon Gun";
      ["zone"] = "The Deep",
      ["pos"] = Vector3["new"](-10277, -494, 992);
      ["how"] = "Dr. Monty Questline"
    };
    {
      ["name"] = "Sightless Oracle";
      ["zone"] = "Lower Deep",
      ["pos"] = Vector3["new"](1511, -2485, -11965);
      ["how"] = "The Blind Oracle Questline"
    },
    {
      ["name"] = "Scrap-Cannon",
      ["zone"] = "Outer Deep";
      ["pos"] = Vector3["new"](1540, -2480, -12025),
      ["how"] = "Sledge Questline"
    },
    {
      ["name"] = "Breeze Guster";
      ["zone"] = "Skycrest";
      ["pos"] = Vector3["new"](3212.84, 1672.82, 710.9),
      ["how"] = "Aero Questline"
    },
    {
      ["name"] = "Cusk-Shot";
      ["zone"] = "Ancient Vault";
      ["pos"] = Vector3["new"](-3176.41, -747.22, 1700.24),
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Titanic Scalder";
      ["zone"] = "Ancient Vault";
      ["pos"] = Vector3["new"](-3176.41, -747.22, 1700.24),
      ["how"] = "Crafting Materials"
    };
    {
      ["name"] = "Relic Piercer",
      ["zone"] = "Ancient Vault";
      ["pos"] = Vector3["new"](-3176.41, -747.22, 1700.24);
      ["how"] = "Crafting Materials + 175,000 C$"
    };
    {
      ["name"] = "Frost Bitter";
      ["zone"] = "Boreal Pines",
      ["pos"] = Vector3["new"](21455, 238, 3919);
      ["how"] = "100% Bestiary + 270,000 C$"
    },
    {
      ["name"] = "Crystal Crasher";
      ["zone"] = "Crystal Cove";
      ["pos"] = Vector3["new"](1341, -580, 2369),
      ["how"] = "100% Bestiary + 2,400,000 C$"
    };
    {
      ["name"] = "Great Dream Walker";
      ["zone"] = "Cursed Isle";
      ["pos"] = Vector3["new"](),
      ["how"] = "75% Bestiary + 1,500,000 C$"
    };
    {
      ["name"] = "Fungal Harpoon Gun";
      ["zone"] = "Mushgrove Swamp";
      ["pos"] = Vector3["new"](2655.06, 131, -836.52);
      ["how"] = "155,000 C$"
    };
    {
      ["name"] = "Steady Harpoon Gun";
      ["zone"] = "Roslit Bay";
      ["pos"] = Vector3["new"](-1480.26, 133.87, 792.1);
      ["how"] = "9,000 C$"
    },
    {
      ["name"] = "Trident Striker";
      ["zone"] = "Trident Temple";
      ["pos"] = Vector3["new"](-1767.49, -403.39, -2125.05),
      ["how"] = "Tasks in Trident Temple + 175,00 C$"
    }
  }
  Hn["gunCatalog"] = r["catalog"]
end
cn["SRC_LABEL"] = {
  ["exact"] = "exact spot";
  ["hub"] = "island hub (walk from there)";
  ["zone"] = "zone center (live lookup)"
}
function cn.zonePos(H)
  if not H or H == "" then
    return nil
  end
  if not cn["_zmap"] or tick() - (cn["_zmapAt"] or 0) > 5 then
    local H, r, c = pcall(E, nil, {})
    cn["_zmap"] = H and type(c) == "table" and c or ({})
    cn["_zmapAt"] = tick()
  end
  local r = string["lower"](H)
  local c = nil
  for H, m in pairs(cn["_zmap"]) do
    local S = string["lower"](H)
    if S == r then
      return m
    end
    if not c and (S:find(r, 1, true) or r:find(S, 1, true)) then
      c = m
    end
  end
  return c
end
function cn.pos(H)
  if H["pos"] then
    return H["pos"], "exact"
  end
  local r = Hn["resolve"](H["tp"] or H["zone"])
  if r then
    return r, "hub"
  end
  local c = cn["zonePos"](H["zone"])
  if c then
    return c, "zone"
  end
  return nil, nil
end
function cn.match(H)
  if not H or H == "" then
    return nil
  end
  H = string["lower"](H)
  local r, c, m
  for S, U in ipairs(cn["catalog"]) do
    local v = string["lower"](U["name"])
    if v == H then
      return U
    end
    if not r and v:sub(1, #H) == H then
      r = U
    end
    if not c and v:find(H, 1, true) then
      c = U
    end
    if not m and string["lower"](U["zone"]):find(H, 1, true) then
      m = U
    end
  end
  return r or c or m
end
function cn.describe(H)
  return string["format"]("%s\nWhere: %s\nHow: %s", H["name"], H["zone"], H["how"])
end
function cn.teleport(H)
  local r = cn["pos"](H)
  if not r then
    notify((H["name"] .. " has no fixed spot (" .. H["zone"] .. ")"):lower(), "", 4)
    return false
  end
  Hn["toPos"](r["X"], r["Y"], r["Z"])
  return true
end
local mn = {
  ["claimed"] = 0,
  ["sunkenClaimed"] = 0,
  ["skipped"] = 0;
  ["status"] = "idle";
  ["blocked"] = {};
  ["nextWatch"] = 0
}
FischMacro["treasure"] = mn
do
  local H = FischMacro["chestHelpers"]
  local function r()
    pcall(keyrelease, u["E"])
    if mn["mouseHeld"] then
      pcall(mouse1release)
      mn["mouseHeld"] = false
    end
    if mn["turnHeld"] then
      pcall(mouse2release)
      mn["turnHeld"] = false
    end
  end
  local function m()
    local H = getLocalPlayer()
    local r = H and H["Character"]
    local c = J(r, "Humanoid")
    local m, S = pcall(
      function()
        return c and c["Health"]
      end
    )
    return m and (q(S) and S) or nil
  end
  local function v()
    local H
    for r, c in ipairs({"HeatTemperature"; "FrostTemperature"}) do
      local m = J(O(), c)
      if m and m["Enabled"] ~= false then
        local r, c = {m}, 1
        while c <= #r and c <= 40 do
          local m = r[c]
          c = c + 1
          local S = w(m)
          local U = S:find(string["char"](194, 176), 1, true) and tonumber(S:match("(%-?%d+)"))
          if U and (not H or math["abs"](U) > math["abs"](H)) then
            H = U
          end
          for H, c in ipairs(Q(m)) do
            if #r < 40 then
              r[#r + 1] = c
            end
          end
        end
      end
    end
    return H
  end
  local function X()
    local H = getLocalPlayer()
    local r = H and J(J(J(J(J(Workspace, "PlayerStats"), H["Name"]), "T"), H["Name"]), "Stats")
    local c = J(r, "tracker_fishcaught")
    local m, v = pcall(
      function()
        return c and tonumber(c["Value"])
      end
    )
    return m and v or nil
  end
  function mn.mapCount()
    local H, r = getLocalPlayer(), 0
    if not H then
      return 0
    end
    for H, c in ipairs({J(H, "Backpack") or false; H["Character"] or false}) do
      for H, c in ipairs(Q(c or nil)) do
        if c["Name"] == "Treasure Map" then
          r = r + 1
        end
      end
    end
    return r
  end
  local function A(H)
    local r = H == "sunken" and k() or x()
    local c, m = {}, tick()
    for H, r in ipairs(r) do
      local S = mn["blocked"][r["key"]]
      local U = P(r["instance"]) or r["instance"]
      if not S or S["identity"] ~= U or m >= S["untilAt"] then
        mn["blocked"][r["key"]] = nil
        c[#c + 1] = r
      end
    end
    for H, r in pairs(mn["blocked"]) do
      if m >= r["untilAt"] then
        mn["blocked"][H] = nil
      end
    end
    return c
  end
  local function Y(H, r)
    mn["blocked"][H["key"]] = {["identity"] = P(H["instance"]) or H["instance"]; ["untilAt"] = tick() + r}
  end
  function mn.tpNearest()
    local H = x()[1]
    if not H then
      notify("no treasure chests loaded.", "", 3)
      return false
    end
    return Hn["toPos"](H["pos"]["X"] + 4, H["pos"]["Y"] + 2, H["pos"]["Z"])
  end
  function mn.tpNext()
    local H = x()
    if #H == 0 then
      notify("no treasure chests loaded.", "", 3)
      return false
    end
    mn["_cycle"] = (mn["_cycle"] or 0) % #H + 1
    local r = H[mn["_cycle"]]["pos"]
    return Hn["toPos"](r["X"] + 4, r["Y"] + 2, r["Z"])
  end
  function mn.tpNearestSunken()
    local H = k()[1]
    if not H then
      notify("no sunken chests loaded.", "", 3)
      return false
    end
    return Hn["toPos"](H["pos"]["X"] + 4, H["pos"]["Y"] + 2, H["pos"]["Z"])
  end
  local function b(H, c)
    r()
    mn["job"] = nil
    mn["status"] = string["format"]("%s (%d opened, %d skipped)", c, H["done"], H["skipped"])
    mn["nextWatch"] = tick() + 5
    local S = m()
    if H["resume"] and (not FischMacro["dead"] and (not S or S > 0)) then
      i(true)
    end
  end
  local function a(H, c)
    r()
    H["stage"], H["message"], H["returnTries"], H["nextAt"] = "RETURN", c, 0, 0
  end
  function mn.runStop()
    if mn["job"] and mn["job"]["auto"] then
      mn["job"]["auto"] = false
      Settings["sunken_auto"] = false
      if mn["autoToggle"] then
        pcall(
          function()
            mn["autoToggle"]:Set(false)
          end
        )
      end
    end
    if mn["job"] then
      a(mn["job"], "stopped")
    end
  end
  function mn.unload()
    local H = mn["job"]
    r()
    mn["job"] = nil
    if H and H["back"] then
      pcall(
        function()
          local r = g()
          if r then
            r["CFrame"] = H["back"]
          end
        end
      )
    end
  end
  function mn.start(H)
    if mn["job"] then
      notify("a chest run is already active.", "", 3)
      return false
    end
    if FischMacro["appraiser"] and FischMacro["appraiser"]["enabled"] then
      notify("stop auto appraise before claiming chests.", "", 3)
      return false
    end
    local r = A(H)
    if #r == 0 and (H == "sunken" or not Settings["treasure_reveal"] or mn["mapCount"]() == 0) then
      mn["status"] = H == "sunken" and "no sunken chests loaded" or "no chests loaded or maps to reveal"
      return false
    end
    if not R() then
      mn["status"] = "character unavailable"
      return false
    end
    local c = m()
    if c and c <= 0 then
      mn["status"] = "wait for your character to respawn"
      return false
    end
    mn["job"] = {
      ["kind"] = H,
      ["stage"] = "PAUSE";
      ["nextAt"] = 0,
      ["done"] = 0,
      ["skipped"] = 0,
      ["maximum"] = H == "sunken" and 50 or math["max"](1, math["min"](500, tonumber(Settings["treasure_max"]) or 100)),
      ["began"] = tick(),
      ["reveals"] = 0
    }
    mn["status"] = "preparing " .. H .. " claims"
    return true
  end
  function mn.runStart()
    return mn["start"]("treasure")
  end
  function mn.sunkenClaim()
    return mn["start"]("sunken")
  end
  local function N(H, r, c)
    local m = Workspace["CurrentCamera"]
    local U = m and m["CFrame"]
    if not U or type(mousemoverel) ~= "function" then
      return false
    end
    local v, X = r - U["Position"], U["LookVector"]
    local n = math["deg"](math["atan2"](X["X"] * v["Z"] - X["Z"] * v["X"], X["X"] * v["X"] + X["Z"] * v["Z"]))
    local D = v["Magnitude"] > .1 and math["deg"](math["asin"](math["max"](-1, math["min"](1, v["Unit"]["Y"])))) - math["deg"](math["asin"](math["max"](-1, math["min"](1, X["Y"])))) or 0
    H["turns"] = (H["turns"] or 0) + 1
    if math["abs"](n) < 10 and math["abs"](D) < 15 or H["turns"] > 30 then
      if mn["turnHeld"] then
        pcall(mouse2release)
        mn["turnHeld"] = false
      end
      return false
    end
    if not mn["turnHeld"] then
      local H = m["ViewportSize"]
      if not H or type(mousemoveabs) ~= "function" then
        return false
      end
      pcall(mousemoveabs, math["floor"](H["X"] / 2), math["floor"](H["Y"] / 2))
      local r, c = pcall(mouse2press)
      if not r or c == false then
        return false
      end
      mn["turnHeld"] = true
    else
      H["sign"] = H["sign"] or 1
      if H["lastAngle"] and math["abs"](n) > math["abs"](H["lastAngle"]) + 2 then
        H["sign"] = -H["sign"]
      end
      H["lastAngle"] = n
      pcall(mousemoverel, math["floor"](math["max"](-300, math["min"](300, n * 12)) * H["sign"]), math["floor"](math["max"](-200, math["min"](200, -D * 12))))
    end
    H["nextAt"] = c + .08
    return true
  end
  local function V()
    local H = J(O(), "options")
    local r = {}
    if not H or H["Enabled"] == false then
      return r
    end
    local c = J(H, "safezone")
    for H = 1, 8, 1 do
      local m = J(c, H .. "option")
      local S = w(J(m, "text")):lower()
      if S == "" then
        break
      end
      r[#r + 1] = {["node"] = m; ["text"] = S; ["index"] = H}
    end
    return r
  end
  local function y(H, r, c, m)
    local U, v, X = pcall(
      function()
        return r["node"]["AbsolutePosition"], r["node"]["AbsoluteSize"]
      end
    )
    local n, D
    if U and (v and (X and (q(X["X"], 5) and q(X["Y"], 5)))) then
      n, D = v["X"] + X["X"] / 2, v["Y"] + X["Y"] / 2
    else
      local m = Workspace["CurrentCamera"]
      local U = m and m["ViewportSize"]
      if not U then
        a(H, "cannot locate Jack's dialogue")
        return
      end
      n, D = U["X"] / 2 + 100, U["Y"] / 2 + 19 + (r["index"] - (c + 1) / 2) * 21
    end
    H["click"], H["afterClick"], H["stage"] = {["x"] = math["floor"](n), ["y"] = math["floor"](D); ["stage"] = 0}, m, "CLICK"
  end
  local function B()
    local H = J(J(J(Workspace, "world"), "npcs"), "Jack Marrow")
    local r = J(J(H, "Head"), "dialogline")
    local c, m, U = {r or false}, 1, ""
    while m <= #c and m <= 40 do
      local H = c[m]
      m = m + 1
      if H then
        local r = w(H)
        if r ~= "" and not r:find("failed to fetch", 1, true) then
          U = r:lower()
        end
        for H, r in ipairs(Q(H)) do
          if #c < 40 then
            c[#c + 1] = r
          end
        end
      end
    end
    return U
  end
  local function s(H, r)
    Y(H["cur"], 120)
    H["cur"], H["stage"], H["nextAt"] = nil, "SELECT", tick() + .2
    H["skipped"], mn["skipped"] = H["skipped"] + 1, mn["skipped"] + 1
    mn["status"] = "skipped chest: " .. r
  end
  local function L(H)
    local r = H["cur"]
    local c, m = pcall(
      function()
        if not r["instance"]["Parent"] then
          return true
        end
        if H["kind"] == "treasure" then
          return r["instance"]["Name"] ~= "ChestClosed"
        end
        return not r["prompt"]["Parent"] or r["prompt"]["Enabled"] == false
      end
    )
    if c and m then
      return true
    end
    local S = H["kind"] == "sunken" and X()
    return S and (r["caught0"] and S > r["caught0"]) or false
  end
  local function f(c, U)
    local P = g()
    if c["stage"] == "RETURN" then
      if not c["backPos"] then
        b(c, c["message"])
        return
      end
      if P and (P["Position"] - c["backPos"])["Magnitude"] < 15 then
        b(c, c["message"])
        return
      end
      c["returnTries"] = c["returnTries"] + 1
      if c["returnTries"] > 20 then
        c["resume"] = false
        b(c, c["message"] .. "; could not return home")
        return
      end
      if P then
        pcall(
          function()
            P["CFrame"] = c["back"]
          end
        )
      end
      c["nextAt"] = U + .25
      return
    end
    if c["stage"] == "PAUSE" then
      if not t() then
        mn["status"] = "focus Roblox to begin"
        return
      end
      if p["running"] and (p["phase"] == "FISHING" or p["phase"] == "SHAKE") then
        mn["status"] = "waiting for the current catch to finish"
        c["nextAt"] = U + .1
        return
      end
      if not P then
        a(c, "character unavailable")
        return
      end
      c["resume"], c["backPos"], c["hp"] = p["running"], P["Position"], m()
      local H, r = pcall(
        function()
          return P["CFrame"]
        end
      )
      c["back"] = H and r or CFrame["new"](c["backPos"]["X"], c["backPos"]["Y"], c["backPos"]["Z"])
      if p["running"] then
        i(false)
      end
      local S = Z["afBuilt"]()
      if S then
        S["setEnabled"](false)
      end
      if FischMacro["winIsVisible"]() then
        FischMacro["winSetVisible"](false)
      end
      c["stage"], c["nextAt"] = "SELECT", U + .4
      return
    end
    local w, q = m(), v()
    if not P or w and (w <= 0 or c["hp"] and w < c["hp"] - .5) or q and math["abs"](q) >= 20 then
      if c["cur"] then
        Y(c["cur"], 120)
      end
      a(c, "stopped: character lost, damage or temperature")
      return
    end
    if U - c["began"] > 3600 then
      a(c, "stopped: run timed out")
      return
    end
    if not t() then
      r()
      mn["status"] = "paused - focus Roblox"
      c["nextAt"] = U + .5
      return
    end
    if c["stage"] == "SELECT" then
      if c["done"] >= c["maximum"] then
        a(c, "claim limit reached")
        return
      end
      local H = A(c["kind"])
      if #H == 0 then
        if c["kind"] == "treasure" and (Settings["treasure_reveal"] and (not c["noMaps"] and (c["reveals"] < 6 and mn["mapCount"]() > #x()))) then
          c["stage"], c["jackAt"], c["talks"], c["asked"] = "JACK_GO", U, 0, false
        else
          a(c, "finished")
        end
        return
      end
      c["cur"], c["stage"], c["nextAt"] = H[1], "GO", U
      c["cur"]["writes"], c["cur"]["tries"] = 0, 0
      mn["status"] = "going to " .. c["cur"]["name"]:lower()
    elseif c["stage"] == "GO" then
      local H = c["cur"]
      if (P["Position"] - H["pos"])["Magnitude"] > 10 then
        H["writes"] = H["writes"] + 1
        if H["writes"] > 40 then
          s(c, "teleport did not reach chest")
          return
        end
        Hn["toPos"](H["pos"]["X"] + 4, H["pos"]["Y"] + 2, H["pos"]["Z"])
        c["nextAt"] = U + .25
      else
        c["stage"], c["turns"], c["nextAt"] = "TURN", 0, U + .3
      end
    elseif c["stage"] == "TURN" then
      if not N(c, c["cur"]["pos"], U) then
        c["stage"], c["nextAt"] = "OPEN", U + .2
      end
    elseif c["stage"] == "OPEN" then
      if c["cur"]["tries"] >= 3 then
        s(c, "opening not confirmed after 3 attempts")
        return
      end
      local H = tonumber(c["cur"]["prompt"] and c["cur"]["prompt"]["HoldDuration"]) or 0
      H = math["max"](.15, math["min"](10, H + .15))
      if T(u["E"], math["floor"](H * 1000)) then
        c["cur"]["tries"] = c["cur"]["tries"] + 1
        c["cur"]["caught0"] = X()
        c["stage"], c["nextAt"], c["checkUntil"] = "CHECK", U + H + .15, U + H + 2.5
        mn["status"] = "opening " .. c["cur"]["name"]:lower()
      end
    elseif c["stage"] == "CHECK" then
      if L(c) then
        Y(c["cur"], 300)
        c["done"], mn["claimed"] = c["done"] + 1, mn["claimed"] + 1
        if c["kind"] == "sunken" then
          mn["sunkenClaimed"] = mn["sunkenClaimed"] + 1
        end
        c["cur"], c["stage"], c["nextAt"] = nil, "SELECT", U + .6
        mn["status"] = string["format"]("opened %d chest(s) this run", c["done"])
      elseif U >= c["checkUntil"] then
        c["stage"], c["turns"] = "TURN", 0
      else
        c["nextAt"] = U + .2
      end
    elseif c["stage"] == "JACK_GO" then
      if U - c["jackAt"] > 20 then
        c["noMaps"], c["stage"] = true, "SELECT"
        return
      end
      local r = J(J(J(Workspace, "world"), "npcs"), "Jack Marrow")
      local m = H["position"](J(r, "HumanoidRootPart")) or Vector3["new"](-2829.8, 215.3, 1517.5)
      if (P["Position"] - m)["Magnitude"] > 12 then
        Hn["toPos"](m["X"] + 5, m["Y"] + 2, m["Z"])
        c["nextAt"] = U + .3
      else
        c["jackPos"], c["stage"], c["turns"], c["nextAt"] = m, "JACK_TURN", 0, U + .5
      end
      mn["status"] = "going to Jack Marrow to reveal maps"
    elseif c["stage"] == "JACK_TURN" then
      if not N(c, c["jackPos"], U) then
        c["stage"], c["nextAt"] = "JACK_TALK", U + .3
      end
    elseif c["stage"] == "JACK_TALK" then
      local H = V()
      if c["pressed"] then
        for r, m in ipairs(H) do
          if m["node"]["Visible"] ~= false and m["text"]:find("reveal all", 1, true) then
            c["line0"] = B()
            y(c, m, #H, "JACK_WAIT")
            mn["status"] = "asking Jack to reveal all maps"
            return
          end
        end
      end
      if c["talks"] >= 4 then
        c["noMaps"], c["stage"] = true, "SELECT"
        mn["status"] = "Jack did not reveal maps"
        return
      end
      T(u["E"], 60)
      c["talks"], c["pressed"], c["nextAt"] = c["talks"] + 1, true, U + 1.3
    elseif c["stage"] == "CLICK" then
      local H = c["click"]
      local r = type(mousemoveabs) == "function" and mousemoveabs or setcursorpos
      if type(r) ~= "function" then
        a(c, "cursor movement unavailable")
        return
      end
      if H["stage"] < 2 then
        local m, S = pcall(r, H["x"] + H["stage"], H["y"] + H["stage"])
        if not m or S == false then
          a(c, "dialogue aim failed")
          return
        end
        H["stage"], c["nextAt"] = H["stage"] + 1, U + .12
      elseif H["stage"] == 2 then
        mn["mouseHeld"] = true
        local r, m = pcall(mouse1press)
        if not r or m == false then
          a(c, "dialogue press failed")
          return
        end
        H["stage"], c["nextAt"], c["askedAt"] = 3, U + .08, U
      else
        pcall(mouse1release)
        mn["mouseHeld"] = false
        c["stage"], c["nextAt"], c["click"] = c["afterClick"], U + .2, nil
      end
    elseif c["stage"] == "JACK_WAIT" then
      local H = B()
      if #x() > 0 or H ~= c["line0"] and H:find("revealed", 1, true) then
        c["reveals"], c["stage"], c["pressed"] = c["reveals"] + 1, "SELECT", false
        c["nextAt"] = U + .6
        for H, r in ipairs(V()) do
          if r["text"]:find("thanks", 1, true) then
            y(c, r, #V(), "SELECT")
            break
          end
        end
      elseif U - c["askedAt"] > 5 then
        c["noMaps"], c["stage"] = true, "SELECT"
        mn["status"] = "map reveal not confirmed"
      else
        c["nextAt"] = U + .2
      end
    end
  end
  FischMacro["track"](
    RunService["Heartbeat"]:Connect(
      function()
        if FischMacro["dead"] then
          return
        end
        local H = tick()
        local r = mn["job"]
        if r and H >= r["nextAt"] then
          local c, m = pcall(f, r, H)
          if not c then
            if r["stage"] == "RETURN" then
              r["resume"] = false
              b(r, "stopped: unable to restore starting position")
            else
              a(r, "claim error: " .. tostring(m):sub(1, 100))
            end
          end
        elseif not r and (Settings["sunken_auto"] and H >= mn["nextWatch"]) then
          mn["nextWatch"] = H + 2
          if t() and not (FischMacro["appraiser"] and FischMacro["appraiser"]["enabled"]) then
            local H, r = pcall(A, "sunken")
            if H and (#r > 0 and (mn["sunkenClaim"]() and mn["job"])) then
              mn["job"]["auto"] = true
            end
          end
        end
        if H >= (mn["nextUi"] or 0) then
          mn["nextUi"] = H + .5
          if FischMacro["tabIsVisible"](mn["tab"]) and not FischMacro["uiDragging"]() then
            mn["uiText"] = mn["uiText"] or ({})
            local function r(H, r)
              if not mn[H] or mn["uiText"][H] == r then
                return
              end
              local c = pcall(
                function()
                  mn[H]:SetText(r)
                end
              )
              if c then
                mn["uiText"][H] = r
              end
            end
            r("statusLabel", "status: " .. mn["status"])
            r("countLabel", string["format"]("opened: %d total / %d sunken | skipped: %d", mn["claimed"], mn["sunkenClaimed"], mn["skipped"]))
            if H >= (mn["nextCounts"] or 0) then
              mn["nextCounts"] = H + 3
              if mn["mapLabel"] then
                pcall(
                  function()
                    local H = #x()
                    r("mapLabel", string["format"]("%d chests loaded | %d maps to reveal", H, math["max"](0, mn["mapCount"]() - H)))
                  end
                )
              end
              mn["sunkenCountDue"] = true
            elseif mn["sunkenCountDue"] then
              mn["sunkenCountDue"] = false
              if mn["sunkenLabel"] then
                pcall(
                  function()
                    r("sunkenLabel", string["format"]("%d sunken chests loaded", #k()))
                  end
                )
              end
            end
          end
        end
      end
    )
  )
end
local Sn = (function()
  local H = {
    ["instantCatch"] = false,
    ["forceNonPerfect"] = false;
    ["controlBar"] = false,
    ["controlBarSize"] = 50,
    ["reelSpeed"] = false;
    ["icBoost"] = Settings["instant_reel_speed"];
    ["icFullBar"] = Settings["instant_reel_full_bar"]
  }
  local r, S = .025, 8192
  local function U()
    return tick()
  end
  local v = 0
  local function X()
    return U() >= v and not FischMacro["winIsVisible"]()
  end
  local A = {["playerGui"] = O}
  local Y = {}
  local function b(H, r, ...)
    if not X() then
      return false, "discovery deferred while menu is open"
    end
    local c = U()
    local m, S = pcall(r, ...)
    local v = U() - c
    Y[H] = {["seconds"] = v, ["at"] = U()}
    return m, S
  end
  local function N(H, r, c, m)
    notify(H .. ": " .. r, "", m or 5)
  end
  local V = 320
  local y = 1
  local B = "fisch_instant_reel_offsets.json"
  local q = {
    ["tableNode"] = 24;
    ["tagOffset"] = 12,
    ["nodeSize"] = 32,
    ["peSlot"] = 992;
    ["fpFromPe"] = -576;
    ["barFromPe"] = 1664;
    ["peFromRes"] = -3040
  }
  local s = {"tableNode", "tagOffset"; "nodeSize"; "peSlot"; "fpFromPe"; "barFromPe"; "peFromRes"}
  local g = {
    ["v"] = {};
    ["checked"] = {};
    ["fixed"] = {};
    ["rbx"] = "unknown",
    ["fileRbx"] = nil;
    ["tableTag"] = nil,
    ["note"] = "defaults",
    ["dirty"] = false;
    ["trusted"] = false
  }
  for H, r in pairs(q) do
    g["v"][H] = r
  end
  local function R()
    g["dirty"] = false
    local H = {["rbx"] = g["rbx"]; ["values"] = g["v"]; ["checked"] = {}, ["tableTag"] = g["tableTag"]}
    for r, c in ipairs(s) do
      if g["checked"][c] then
        H["checked"][#H["checked"] + 1] = c
      end
    end
    pcall(
      function()
        writefile(B, HttpService:JSONEncode(H))
      end
    )
  end
  local function t()
    local H, r = pcall(
      function()
        return getrbxversion()
      end
    )
    g["rbx"] = H and (type(r) == "string" and r) or "unknown"
    local c, S = pcall(
      function()
        return HttpService:JSONDecode(readfile(B))
      end
    )
    local U = {}
    if c and (type(S) == "table" and type(S["values"]) == "table") then
      g["fileRbx"] = S["rbx"]
      for H in pairs(q) do
        local r = tonumber(S["values"][H])
        if r then
          g["v"][H] = math["floor"](r + .5)
        end
      end
      for H, r in ipairs(type(S["checked"]) == "table" and S["checked"] or ({})) do
        U[r] = true
      end
      g["tableTag"] = tonumber(S["tableTag"])
    end
    local v = g["tableTag"] ~= nil
    for H, r in ipairs(s) do
      if not U[r] then
        v = false
      end
    end
    g["trusted"] = g["fileRbx"] == g["rbx"] and v
    if g["trusted"] then
      for H, r in ipairs(s) do
        g["checked"][r] = true
      end
      g["note"] = "saved for this Roblox version"
    else
      g["tableTag"] = nil
      g["note"] = not g["fileRbx"] and "no saved offsets, checking" or (g["fileRbx"] ~= g["rbx"] and "Roblox updated, rechecking" or "incomplete, checking")
    end
  end
  local function L(H, r, c)
    r = math["floor"](r + .5)
    if g["v"][H] ~= r then
      g["v"][H] = r
      g["fixed"][H] = true
      g["dirty"] = true
    end
    if not g["checked"][H] then
      g["checked"][H] = true
      g["dirty"] = true
      local r = g["tableTag"] ~= nil
      for H, c in ipairs(s) do
        if not g["checked"][c] then
          r = false
        end
      end
      if r then
        g["trusted"] = true
      end
    end
  end
  local function f(H)
    local r = tostring(H):match("%((0x%x+)%)")
    return r and tonumber(r) or nil
  end
  local F = {
    ["status"] = "OFF";
    ["detail"] = "";
    ["baseline"] = nil,
    ["calibrating"] = false;
    ["calibrateAt"] = 0;
    ["dead"] = {},
    ["deadOrder"] = {},
    ["reelAddr"] = nil;
    ["entry"] = nil;
    ["fp"] = nil;
    ["orig"] = nil;
    ["bar"] = nil;
    ["barOrig"] = nil;
    ["verifyUntil"] = 0;
    ["classAnchor"] = nil,
    ["classTried"] = false;
    ["activeNode"] = nil;
    ["tableTag"] = nil;
    ["fastMisses"] = 0,
    ["candidates"] = nil;
    ["samples"] = nil;
    ["nextSampleAt"] = 0,
    ["attempts"] = 0;
    ["nextScanAt"] = 0;
    ["findEmpty"] = 0;
    ["reelSeenAt"] = nil,
    ["writes"] = 0,
    ["lastScanSec"] = 0;
    ["lastMethod"] = nil,
    ["reels"] = 0;
    ["acquired"] = 0;
    ["failures"] = 0
  }
  local function z(H, r)
    if F["status"] ~= H or F["detail"] ~= (r or "") then
      F["status"], F["detail"] = H, r or ""
    end
  end
  local function W(H)
    if not H or F["dead"][H] then
      return
    end
    F["dead"][H] = true
    F["deadOrder"][#F["deadOrder"] + 1] = H
    if #F["deadOrder"] > 200 then
      F["dead"][table["remove"](F["deadOrder"], 1)] = nil
    end
  end
  local function u(H)
    local r, c = pcall(readtbl, H, 1)
    local m = r and (type(c) == "table" and c[1])
    if type(m) == "table" and m["addr"] == H then
      return m
    end
    return nil
  end
  local function I(H)
    local r = u(H["addr"])
    if not r then
      return nil, nil
    end
    return r["key"], r["value"]
  end
  local function h(H, r, c)
    local m = g["v"][c]
    local S = u(H + m)
    if S and S["key"] == r then
      L(c, m, "reel table")
      return S
    end
    local U, v = pcall(readtbl, H - 4096, V)
    if not U or type(v) ~= "table" then
      return nil
    end
    local X, n
    for c, m in ipairs(v) do
      if m["key"] == r and type(m["addr"]) == "number" then
        local r = math["abs"](m["addr"] - H)
        if not n or r < n then
          X, n = m, r
        end
      end
    end
    return X
  end
  local function T(H)
    H = tonumber(H)
    return H ~= nil and (H >= 0 and H <= 1)
  end
  local function M()
    local H, r = b("findgc reel candidates", findgc, "progressefficiency", {["resilience"] = "number"; ["barSize"] = "number"})
    if not H or type(r) ~= "table" then
      return nil, tostring(r)
    end
    local c = {}
    for H, r in ipairs(r) do
      if r["key"] == "resilience" and type(r["addr"]) == "number" then
        local H = h(r["addr"], "progressefficiency", "peFromRes")
        local m = H and h(H["addr"], "fishPosition", "fpFromPe")
        if H and (m and (tonumber(H["value"]) and T(m["value"]))) then
          c[#c + 1] = {["pe"] = H, ["fp"] = m; ["tbl"] = r["tbl"]}
        end
      end
    end
    return c
  end
  local function e()
    local H, r = b("getgc reel candidates", getgc, {"progressefficiency"; "fishPosition"})
    if not H or type(r) ~= "table" then
      return nil, tostring(r)
    end
    local c, m = {}, {}
    for H, r in ipairs(r) do
      if r["type"] == "number" and type(r["addr"]) == "number" then
        if r["key"] == "progressefficiency" then
          c[#c + 1] = r
        else
          m[#m + 1] = r
        end
      end
    end
    local U = {}
    for H, r in ipairs(c) do
      for H, c in ipairs(m) do
        if math["abs"](r["addr"] - c["addr"]) < S and T(c["value"]) then
          U[#U + 1] = {["pe"] = r, ["fp"] = c; ["tbl"] = r["tbl"]}
          break
        end
      end
    end
    return U
  end
  local function G(H)
    local r = U()
    local c = (H or type(findgc) ~= "function") and "getgc" or "findgc"
    local m, S
    if c == "findgc" then
      m, S = M()
    else
      m, S = e()
    end
    local X = U() - r
    v = U() + math["max"](5, X * 2)
    F["lastScanSec"], F["lastMethod"] = X, c
    if not m then
      return nil, X, S
    end
    return m, X, c
  end
  local function C(H)
    if F["calibrating"] then
      return
    end
    F["calibrating"] = true
    z("CALIBRATING", "memory scan, UI pauses a moment")
    local r, c, m = G()
    F["calibrating"] = false
    if not r then
      F["baseline"] = nil
      F["calibrateAt"] = U() + 30
      z("FAILED", "calibration scan failed: " .. tostring(m))
      return
    end
    F["baseline"] = {}
    for H, r in ipairs(r) do
      F["baseline"][r["pe"]["addr"]] = true
    end
    z("READY", "waiting for a reel")
  end
  local function i(H)
    if not H then
      return nil
    end
    local r = f(H["value"])
    if not r then
      local c, m = pcall(memory_read, "uintptr_t", H["addr"])
      if c and (type(m) == "number" and m > 65536) then
        r = m
      end
    end
    return r
  end
  local function l()
    if type(memory_read) ~= "function" or type(findgc) ~= "function" then
      return false, "memory_read/findgc unavailable"
    end
    local H, r = b("findgc reel controller", findgc, "AddModifier", {["CreateModifier"] = "function", ["TweenModifier"] = "function"})
    if not H or type(r) ~= "table" then
      return false, tostring(r)
    end
    local c, m, S, U = nil, nil, 0, 0
    for H, v in ipairs(r) do
      local X, n = pcall(readtbl, v["addr"] - 2048, 192)
      if X and type(n) == "table" then
        local H, X, D = false, false, nil
        for r, c in ipairs(n) do
          if c["key"] == "type" and tostring(c["value"]):gsub("\"", "") == "reel" then
            H = true
          elseif c["key"] == "ActiveReel" then
            X = true
          elseif c["key"] == "__index" then
            D = c
          end
        end
        if H then
          S = S + 1
        end
        if H and X then
          U = U + 1
          F["classAnchor"] = v["addr"]
          F["classTbl"] = i(D)
          F["classInfo"] = string["format"]("%d matches, %d reel classes, %d with ActiveReel (picked it) tbl=%s", #r, S, U, tostring(F["classTbl"]))
          return true
        end
        if H and not c then
          c, m = v["addr"], i(D)
        end
      end
    end
    if c then
      F["classAnchor"] = c
      F["classTbl"] = m
      F["classInfo"] = string["format"]("%d matches, %d reel classes, none had ActiveReel (picked first) tbl=%s", #r, S, tostring(m))
      return true
    end
    F["classInfo"] = string["format"]("%d matches, no reel class", #r)
    return false, "reel controller class not found"
  end
  local function d()
    local H = F["classTbl"]
    if not H then
      F["refreshOk"] = "no class table address"
      return false
    end
    local r, c = pcall(memory_read, "uintptr_t", H + g["v"]["tableNode"])
    if not r or type(c) ~= "number" or c < 65536 then
      F["refreshOk"] = "bad node pointer " .. tostring(c)
      return false
    end
    for H, r in ipairs({256; 128, 64, 32}) do
      local m, S = pcall(readtbl, c, r)
      if m and type(S) == "table" then
        for H, r in ipairs(S) do
          if r["key"] == "AddModifier" and type(r["addr"]) == "number" then
            F["classAnchor"] = r["addr"]
            F["refreshOk"] = "ok"
            return true
          end
        end
      end
    end
    F["refreshOk"] = "AddModifier not found at node pointer"
    return false
  end
  local function o()
    d()
    local H, r = pcall(readtbl, F["classAnchor"] - 2048, 192)
    if not H or type(r) ~= "table" then
      return false
    end
    local c, m
    for H, r in ipairs(r) do
      if r["key"] == "ActiveReel" then
        local H = math["abs"](r["addr"] - F["classAnchor"])
        if not m or H < m then
          c, m = r, H
        end
      end
    end
    if not c then
      return false
    end
    F["activeNode"] = c["addr"]
    local S, U = pcall(memory_read, "int", c["addr"] + g["v"]["tagOffset"])
    F["tableTag"] = g["tableTag"] or (S and U or nil)
    return true
  end
  local function j()
    local H, r = pcall(readtbl, F["classAnchor"] - 1024, 96)
    if not H or type(r) ~= "table" then
      return false, "readtbl failed"
    end
    local c, m, S, U
    for H, v in ipairs(r) do
      if v["key"] == "__index" then
        c = v
      elseif v["key"] == "type" then
        m = v
      elseif v["key"] == "AddModifier" then
        S = v
      end
      local X = r[H - 1]
      if X and (v["addr"] > X["addr"] and (not U or v["addr"] - X["addr"] < U)) then
        U = v["addr"] - X["addr"]
      end
    end
    if U then
      L("nodeSize", U, "reel class slot stride")
    end
    if not (c and (m and S)) then
      return false, "reel class slots missing"
    end
    local function v(H, r)
      local c, m = pcall(memory_read, "int", r["addr"] + H)
      return c and (type(m) == "number" and (m >= 0 and (m < 32 and m))) or nil
    end
    local function X(H)
      local r, U, X = v(H, c), v(H, m), v(H, S)
      return r and (U and (X and (r ~= U and (r ~= X and U ~= X))))
    end
    local n = X(g["v"]["tagOffset"]) and g["v"]["tagOffset"] or nil
    if not n then
      for H = 4, 28, 4 do
        if X(H) then
          n = H
          break
        end
      end
    end
    if n then
      L("tagOffset", n, "reel class type tags")
      g["tableTag"] = v(n, c)
    end
    local D = f(c["value"])
    if not D then
      local H, r = pcall(memory_read, "uintptr_t", c["addr"])
      D = H and (type(r) == "number" and r) or nil
    end
    if not D then
      return false, "__index pointer unreadable"
    end
    local function A(H)
      local r, c = pcall(memory_read, "uintptr_t", D + H)
      if not r or type(c) ~= "number" or c < 65536 then
        return false
      end
      local m, S = pcall(readtbl, c, 128)
      for H, r in ipairs(m and S or ({})) do
        if r["addr"] == F["classAnchor"] then
          return true
        end
      end
      return false
    end
    local Y = A(g["v"]["tableNode"]) and g["v"]["tableNode"] or nil
    if not Y then
      for H = 0, 64, 8 do
        if H ~= g["v"]["tableNode"] and A(H) then
          Y = H
          break
        end
      end
    end
    if not Y then
      return false, "table node pointer not found"
    end
    L("tableNode", Y, "reel class __index")
    return true
  end
  local function K(H)
    local r = g["v"]["nodeSize"]
    for c, m in ipairs({128, 256}) do
      local S, U = pcall(readtbl, H, m)
      local v = {}
      for c, S in ipairs(S and (type(U) == "table" and U) or ({})) do
        if S["addr"] >= H and (S["addr"] < H + m * r and (S["key"] ~= nil and v[S["key"]] == nil)) then
          v[S["key"]] = S
        end
      end
      if v["progressefficiency"] then
        return v
      end
    end
    return nil
  end
  local function E(H)
    local r = H["progressefficiency"]
    if H["fishPosition"] then
      L("fpFromPe", H["fishPosition"]["addr"] - r["addr"], "reel table")
    end
    if H["barSize"] then
      L("barFromPe", H["barSize"]["addr"] - r["addr"], "reel table")
    end
    if H["resilience"] then
      L("peFromRes", r["addr"] - H["resilience"]["addr"], "reel table")
    end
  end
  local function x(H)
    local function r(r)
      local c, m = pcall(memory_read, "uintptr_t", H + r)
      return c and (type(m) == "number" and (m > 65536 and m)) or nil
    end
    local c = r(g["v"]["tableNode"])
    local m = c and u(c + g["v"]["peSlot"])
    if m and m["key"] == "progressefficiency" then
      L("peSlot", g["v"]["peSlot"], "reel table")
      return m, c
    end
    local S, U = {g["v"]["tableNode"]}, {}
    for H = 0, 64, 8 do
      S[#S + 1] = H
    end
    for H, c in ipairs(S) do
      local m = not U[c] and r(c)
      U[c] = true
      local S = m and K(m)
      local v = S and S["progressefficiency"]
      if v and tonumber(v["value"]) then
        L("tableNode", c, "reel table")
        L("peSlot", v["addr"] - m, "reel table")
        E(S)
        return v, m
      end
    end
    return nil
  end
  local k
  local function Hn()
    local H = g["v"]
    local function r(H)
      F["vf"] = H
      return false
    end
    if not F["activeNode"] and not o() then
      return r("no ActiveReel node near class anchor")
    end
    local c, m = pcall(memory_read, "int", F["activeNode"] + H["tagOffset"])
    if not c or F["tableTag"] and m ~= F["tableTag"] then
      return r("tag mismatch: read=" .. tostring(m) .. " expected=" .. tostring(F["tableTag"]) .. " tagOffset=" .. tostring(H["tagOffset"]))
    end
    local S, U = pcall(memory_read, "uintptr_t", F["activeNode"])
    if not S or type(U) ~= "number" or U == 0 then
      return r("bad controller pointer: " .. tostring(U))
    end
    local v, X = x(U)
    if not (v and tonumber(v["value"])) then
      if g["dirty"] then
        R()
      end
      return r("progressefficiency not found: controller=" .. tostring(U) .. " tableNode=" .. tostring(H["tableNode"]) .. " peSlot=" .. tostring(H["peSlot"]) .. " nodeSize=" .. tostring(H["nodeSize"]))
    end
    local n = u(v["addr"] + H["fpFromPe"])
    local D, A
    if not g["trusted"] then
      D, A = u(v["addr"] + H["barFromPe"]), u(v["addr"] - H["peFromRes"])
    end
    if n and (n["key"] == "fishPosition" and (g["trusted"] or D and (D["key"] == "barSize" and (A and A["key"] == "resilience")))) then
      L("fpFromPe", H["fpFromPe"], "reel table")
      L("barFromPe", H["barFromPe"], "reel table")
      L("peFromRes", H["peFromRes"], "reel table")
    else
      local H = K(X)
      if H then
        E(H)
      end
      n = H and H["fishPosition"]
    end
    if g["dirty"] then
      R()
    end
    if not n then
      return r("fishPosition not found near progressefficiency (nodeSize=" .. tostring(H["nodeSize"]) .. ")")
    end
    F["vf"] = nil
    F["lastMethod"], F["lastScanSec"] = "pointer", 0
    k({["pe"] = v, ["fp"] = n; ["base"] = X}, "active reel pointer")
    return true
  end
  local function rn()
    if Hn() then
      return true
    end
    if not F["classAnchor"] then
      return false
    end
    if F["activeNode"] then
      F["activeNode"] = nil
      g["tableTag"] = nil
      if Hn() then
        if F["tableTag"] then
          g["tableTag"] = F["tableTag"]
          R()
        end
        return true
      end
    end
    if not F["anchorRefreshed"] and (not FischMacro["winIsVisible"]() and U() - (F["reelSeenAt"] or U()) >= y) then
      F["anchorRefreshed"] = true
      F["activeNode"] = nil
      g["tableTag"] = nil
      v = 0
      local H = U()
      local r = l()
      v = U() + math["max"](5, (U() - H) * 2)
      if r and Hn() then
        if F["tableTag"] then
          g["tableTag"] = F["tableTag"]
          R()
        end
        return true
      end
    end
    return false
  end
  local function cn()
    if F["calibrating"] then
      return
    end
    F["calibrating"], F["classTried"] = true, true
    z("CALIBRATING", "finding the reel controller, UI pauses a moment")
    local H = U()
    local r, c = l()
    v = U() + math["max"](5, (U() - H) * 2)
    F["calibrating"] = false
    if r and not g["trusted"] then
      local H, r = j()
      if g["dirty"] then
        R()
      end
      if H then
      else
      end
    end
    if r then
      F["midReelClassTries"] = 0
      z("READY", "waiting for a reel")
    else
      F["classRetryAt"] = U() + 15
    end
  end
  k = function(H, r)
    if FischMacro["captureReelFish"] then
      pcall(FischMacro["captureReelFish"])
    end
    F["entry"], F["fp"] = H["pe"], H["fp"]
    F["orig"] = tonumber(H["pe"]["value"]) or 1
    local c = h(H["pe"]["addr"], "barSize", "barFromPe")
    if c and tonumber(c["value"]) then
      F["bar"], F["barOrig"] = c, tonumber(c["value"])
    else
      F["bar"], F["barOrig"] = nil, nil
    end
    local m = H["base"]
    if not m then
      local r = f(H["tbl"])
      if r then
        local c, S = x(r)
        if c and c["addr"] == H["pe"]["addr"] then
          m = S
        end
      end
    end
    local S = m and K(m)
    if S and S["progressefficiency"]["addr"] == H["pe"]["addr"] then
      F["readySlot"], F["activeSlot"], F["progressSlot"] = S["ready"], S["active"], S["progress"]
      F["perfectSlot"], F["controllerBase"] = S["perfect"], m
      local H = S["minBarSize"]
      if H and tonumber(H["value"]) then
        F["minBar"], F["minBarOrig"] = H, tonumber(H["value"])
      end
    end
    F["lastAcquireDelay"] = U() - (F["reelSeenAt"] or U())
    F["candidates"], F["samples"] = nil, nil
    F["acquired"] = F["acquired"] + 1
    if g["dirty"] then
      R()
    end
    z("ACTIVE", string["format"]("boosting (%s, %s %.1fs)", r, F["lastMethod"] or "scan", F["lastScanSec"]))
  end
  local function mn()
    if not X() then
      return
    end
    F["attempts"] = F["attempts"] + 1
    local H = F["attempts"] >= 3 and F["findEmpty"] >= 2
    z("SCANNING", string["format"]("attempt %d/3 (%s)", F["attempts"], H and "getgc" or "findgc"))
    local r, c, m = G(H)
    if not r then
      F["failures"] = F["failures"] + 1
      z("FAILED", "scan error: " .. tostring(m))
      F["nextScanAt"] = U() + .5
      return
    end
    if #r == 0 and m == "findgc" then
      F["findEmpty"] = F["findEmpty"] + 1
    end
    local S = {}
    for H, r in ipairs(r) do
      if not F["dead"][r["pe"]["addr"]] and not (F["baseline"] and F["baseline"][r["pe"]["addr"]]) then
        S[#S + 1] = r
      end
    end
    if #S == 1 then
      for H, r in ipairs(r) do
        if r ~= S[1] then
          W(r["pe"]["addr"])
        end
      end
      k(S[1], "new table")
      return
    end
    local v = #S > 1 and S or r
    if #v == 0 then
      F["failures"] = F["failures"] + 1
      z("FAILED", string["format"]("reel table not found (attempt %d/3)", F["attempts"]))
      F["nextScanAt"] = U() + .5
      return
    end
    F["candidates"] = v
    F["samples"] = {}
    for H, r in ipairs(v) do
      local c, m = I(r["fp"])
      F["samples"][H] = tostring(m ~= nil and m or r["fp"]["value"])
    end
    F["nextSampleAt"] = U() + .25
    F["verifyUntil"] = U() + 2.5
    z("VERIFYING", string["format"]("%d candidates, waiting for the fish to move", #v))
  end
  local function Sn()
    for H, r in ipairs(F["candidates"]) do
      local c, m = I(r["fp"])
      if c == "fishPosition" and (m ~= nil and tostring(m) ~= F["samples"][H]) then
        for r, c in ipairs(F["candidates"]) do
          if r ~= H then
            W(c["pe"]["addr"])
          end
        end
        k(r, "movement check")
        return
      end
    end
  end
  local function Un(H, r)
    if not H then
      return nil
    end
    local c = u(H["addr"])
    if not c or c["key"] ~= r or c["type"] ~= "boolean" then
      return nil
    end
    local m, S = pcall(memory_read, "int", c["addr"])
    if m and (S == 0 or S == 1) then
      return S == 1
    end
    return nil
  end
  local function vn()
    if not H["forceNonPerfect"] then
      F["nonPerfectStatus"] = "OFF"
      return
    end
    local r, c = Un(F["readySlot"], "ready"), Un(F["activeSlot"], "active")
    if r == nil or c == nil then
      F["nonPerfectStatus"] = "unavailable: reel lifecycle flags unreadable"
      return
    end
    if not r or not c then
      F["nonPerfectStatus"] = "waiting for active reel"
      return
    end
    if not F["activeNode"] or not F["tableTag"] then
      F["nonPerfectStatus"] = "unavailable: live reel pointer not resolved"
      return
    end
    local m, S = pcall(memory_read, "int", F["activeNode"] + g["v"]["tagOffset"])
    local U, v = pcall(memory_read, "uintptr_t", F["activeNode"])
    if not m or S ~= F["tableTag"] or not U or type(v) ~= "number" or v < 65536 then
      F["nonPerfectStatus"] = "unavailable: active reel changed"
      return
    end
    local X, n = pcall(memory_read, "uintptr_t", v + g["v"]["tableNode"])
    if not X or n ~= F["controllerBase"] then
      F["nonPerfectStatus"] = "unavailable: active reel changed"
      return
    end
    local D = Un(F["perfectSlot"], "perfect")
    if D == nil then
      F["nonPerfectStatus"] = "unavailable: perfect flag unreadable"
      return
    end
    if D then
      local H = pcall(applygc, {F["perfectSlot"]}, "perfect", false)
      if not H or Un(F["perfectSlot"], "perfect") ~= false then
        F["nonPerfectStatus"] = "unavailable: perfect flag write failed"
        return
      end
      F["nonPerfectWrites"] = (F["nonPerfectWrites"] or 0) + 1
    end
    F["nonPerfectStatus"] = "active"
  end
  local Xn = {["secondary"] = nil, ["nextSearch"] = 0; ["scanIndex"] = 0, ["diagnostic"] = "waiting"}
  FischMacro["dualInstantReady"] = function()
    return Xn["secondary"] ~= nil and Xn["secondary"]["verified"] == true
  end
  function Xn.clear(H)
    local r = Xn["secondary"]
    if r and H then
      for H, c in ipairs(
        {
          {"pe"; "progressefficiency", "peOrig"},
          {"bar"; "barSize", "barOrig"};
          {"minBar", "minBarSize"; "minBarOrig"}
        }
      ) do
        local m, S = r[c[1]], r[c[3]]
        if m and (S ~= nil and I(m) == c[2]) then
          pcall(applygc, {m}, c[2], S)
        end
      end
    end
    Xn["secondary"] = nil
    Xn["nextSearch"] = 0
    Xn["scanIndex"] = 0
  end
  function Xn.step()
    local r = F
    if not r["entry"] or not r["readySlot"] or not r["activeSlot"] then
      Xn["diagnostic"] = string["format"]("primary missing: entry=%s ready=%s active=%s", tostring(r["entry"] ~= nil), tostring(r["readySlot"] ~= nil), tostring(r["activeSlot"] ~= nil))
      Xn["clear"](false)
      return
    end
    local c = A["playerGui"]()
    local m = 0
    if c then
      local H, r = pcall(c["GetChildren"], c)
      if H then
        for H, r in ipairs(r) do
          if r["Name"] == "reel" then
            m = m + 1
          end
        end
      end
    end
    local S = Xn["secondary"]
    if m < 2 and not S then
      Xn["diagnostic"] = "reel guis=" .. m
      return
    end
    if S and S["primary"] ~= r["entry"]["addr"] then
      Xn["clear"](false)
      S = nil
    end
    if not S then
      if U() < Xn["nextSearch"] then
        return
      end
      Xn["nextSearch"] = U() + .025
      local H = {4096, -4096}
      if Xn["lastDelta"] then
        table["insert"](H, 1, Xn["lastDelta"])
      end
      local c = Xn["scanIndex"]
      Xn["scanIndex"] = (c + 1) % 17
      local m = c == 0 and -8192 or (c % 2 == 1 and math["floor"]((c + 1) / 2) * 16384 - 8192 or -math["floor"](c / 2) * 16384 - 8192)
      local v, X = pcall(readtbl, r["entry"]["addr"] + m, 512)
      if v and type(X) == "table" then
        for c, m in ipairs(X) do
          if m["key"] == "progressefficiency" and (type(m["addr"]) == "number" and m["addr"] ~= r["entry"]["addr"]) then
            H[#H + 1] = m["addr"] - r["entry"]["addr"]
          end
        end
      end
      local n = {}
      for H, c in ipairs(H) do
        local function m(H, r)
          local m = H and u(H["addr"] + c)
          if m and m["key"] == r then
            return m
          end
        end
        local U = m(r["entry"], "progressefficiency")
        local v, X = m(r["readySlot"], "ready"), m(r["activeSlot"], "active")
        local D, A = m(r["bar"], "barSize"), m(r["minBar"], "minBarSize")
        if U and r["controllerBase"] then
          local H = K(r["controllerBase"] + c)
          if H and (H["progressefficiency"] and (H["progressefficiency"]["addr"] == U["addr"] and (H["resilience"] and H["fishPosition"]))) then
            v, X = H["ready"], H["active"]
            D, A = H["barSize"], H["minBarSize"]
          end
        end
        if U then
          n[#n + 1] = string["format"]("delta=%s ready=%s active=%s bar=%s min=%s", tostring(c), tostring(Un(v, "ready")), tostring(Un(X, "active")), tostring(D ~= nil), tostring(A ~= nil))
        end
        if U and (v and (X and (Un(v, "ready") == true and (Un(X, "active") == true and (D or A))))) then
          local H, m = I(U)
          local n, Y
          if D then
            local H, r = I(D)
            n = r
          end
          if A then
            local H, r = I(A)
            Y = r
          end
          S = {
            ["primary"] = r["entry"]["addr"],
            ["pe"] = U;
            ["ready"] = v,
            ["active"] = X;
            ["bar"] = D;
            ["minBar"] = A,
            ["peOrig"] = tonumber(m),
            ["barOrig"] = tonumber(n);
            ["minBarOrig"] = tonumber(Y)
          }
          Xn["secondary"] = S
          Xn["lastDelta"] = c
          break
        end
      end
      Xn["diagnostic"] = "primary=" .. tostring(r["entry"]["addr"]) .. " base=" .. tostring(r["controllerBase"]) .. " region=" .. m .. " candidates=" .. #H .. " " .. table["concat"](n, "; ")
    end
    if not S then
      return
    end
    if I(S["pe"]) ~= "progressefficiency" or Un(S["ready"], "ready") ~= true or Un(S["active"], "active") ~= true then
      Xn["clear"](false)
      return
    end
    local function v(H, r, c)
      if not H or c == nil then
        return
      end
      local m, S = I(H)
      if m == r and tonumber(S) ~= c then
        pcall(applygc, {H}, r, c)
      end
    end
    if H["instantCatch"] then
      v(S["pe"], "progressefficiency", H["icBoost"])
      local r, c = I(S["pe"])
      S["verified"] = r == "progressefficiency" and tonumber(c) == tonumber(H["icBoost"])
      Xn["diagnostic"] = string["format"]("secondary=%s key=%s value=%s target=%s verified=%s", tostring(S["pe"]["addr"]), tostring(r), tostring(c), tostring(H["icBoost"]), tostring(S["verified"]))
    end
    local X = H["controlBar"] and H["controlBarSize"] / 100 or (H["instantCatch"] and (H["icFullBar"] and 2) or nil)
    v(S["bar"], "barSize", X or S["barOrig"])
    v(S["minBar"], "minBarSize", X or S["minBarOrig"])
  end
  local function nn(r, c)
    local m = F["entry"]
    if not m then
      return false
    end
    local S, v = I(m)
    if S ~= "progressefficiency" then
      W(m["addr"])
      F["entry"], F["fp"] = nil, nil
      F["attempts"] = math["min"](F["attempts"], 2)
      F["nextScanAt"] = U()
      z("SCANNING", "slot moved, rescanning")
      return false
    end
    local X = true
    if tonumber(v) ~= r then
      X = pcall(applygc, {m}, "progressefficiency", r)
    end
    local n = F["minBar"]
    if X and (n and not c) then
      local r, c = I(n)
      if r == "minBarSize" then
        local r = H["controlBar"] and H["controlBarSize"] / 100 or (H["icFullBar"] and math["max"](2, F["minBarOrig"] or 0) or F["minBarOrig"])
        if r and tonumber(c) ~= r then
          pcall(applygc, {n}, "minBarSize", r)
        end
      else
        F["minBar"] = nil
      end
    end
    local D = F["bar"]
    if X and (D and (H["icFullBar"] and (not H["controlBar"] and not c))) then
      local H, r = I(D)
      if H == "barSize" then
        if tonumber(r) ~= 2 then
          pcall(applygc, {D}, "barSize", 2)
        end
      else
        F["bar"] = nil
      end
    end
    return X
  end
  local function Dn(H)
    Xn["clear"](H)
    local r = F["entry"]
    if r then
      if H and I(r) == "progressefficiency" then
        pcall(applygc, {r}, "progressefficiency", F["orig"] or 1)
      end
      if H and (F["bar"] and (F["barOrig"] and I(F["bar"]) == "barSize")) then
        pcall(applygc, {F["bar"]}, "barSize", F["barOrig"])
      end
      if H and (F["minBar"] and (F["minBarOrig"] and I(F["minBar"]) == "minBarSize")) then
        pcall(applygc, {F["minBar"]}, "minBarSize", F["minBarOrig"])
      end
    end
    F["entry"], F["fp"], F["orig"], F["bar"], F["barOrig"] = nil, nil, nil, nil, nil
    F["readySlot"], F["activeSlot"], F["progressSlot"], F["readyAt"], F["finishedAt"] = nil, nil, nil, nil, nil
    F["minBar"], F["minBarOrig"] = nil, nil
    F["perfectSlot"], F["controllerBase"] = nil, nil
    F["candidates"], F["samples"] = nil, nil
  end
  local function An(r)
    r = r == true
    if H["instantCatch"] == r and r == (F["status"] ~= "OFF") then
      return
    end
    H["instantCatch"] = r
    if not r then
      local H = A["playerGui"]()
      local r = H and H:FindFirstChild("reel")
      Dn(r ~= nil and (F["reelAddr"] ~= nil and r["Address"] == F["reelAddr"]))
      F["attempts"] = 0
      z("OFF", "")
      return
    end
    local c = type(findgc) == "function" or type(getgc) == "function"
    if not c or type(applygc) ~= "function" or type(readtbl) ~= "function" then
      z("FAILED", "this matcha has no findgc/applygc/readtbl - update matcha")
      return
    end
    local m, S = pcall(
      function()
        return getbase()
      end
    )
    local U, v = false, nil
    if m and S then
      U, v = pcall(memory_read, "int", S)
    end
    if type(memory_read) ~= "function" or not U or v == nil then
      z("FAILED", "turn on matcha's \"allow unsafe luau\", then reinject")
      N("instant catch", "turn on matcha's \"allow unsafe luau\" setting, then reinject - instant catch reads game memory", "error", 10)
      return
    end
    z("READY", F["baseline"] and "waiting for a reel" or "calibrates before the next reel")
  end
  function A.controlBarStep()
    local r = H["controlBar"] and H["controlBarSize"] / 100 or (H["instantCatch"] and (H["icFullBar"] and 2) or nil)
    local function c(H, c, m)
      if not H then
        return false
      end
      local S, U = I(H)
      if S ~= c then
        return false
      end
      local v = r or m
      if v ~= nil and tonumber(U) ~= v then
        return pcall(applygc, {H}, c, v)
      end
      return true
    end
    local m = c(F["minBar"], "minBarSize", F["minBarOrig"])
    local S = c(F["bar"], "barSize", F["barOrig"])
    return m or S
  end
  local function Yn()
    if not H["instantCatch"] and (not H["forceNonPerfect"] and (not H["controlBar"] and not H["reelSpeed"])) then
      return r
    end
    local c = A["playerGui"]()
    local m = c and c:FindFirstChild("reel")
    if not m then
      F["nonPerfectStatus"] = H["forceNonPerfect"] and "waiting for a reel" or "OFF"
      if F["reelAddr"] then
        Dn(false)
        F["reelAddr"] = nil
      end
      if not F["calibrating"] and (U() >= F["calibrateAt"] and X()) then
        if not F["classAnchor"] and U() >= (F["classRetryAt"] or 0) then
          cn()
        elseif not F["classAnchor"] and not F["baseline"] then
          C("idle")
        end
      end
      if F["status"] ~= "FAILED" or F["baseline"] or F["classAnchor"] then
        z("READY", "waiting for a reel")
      end
      return r
    end
    local S = m["Address"]
    if S ~= F["reelAddr"] then
      Dn(false)
      F["nonPerfectStatus"] = H["forceNonPerfect"] and "waiting for active reel" or "OFF"
      F["reelAddr"] = S
      F["dead"], F["deadOrder"] = {}, {}
      F["reels"] = F["reels"] + 1
      F["attempts"], F["nextScanAt"], F["writes"], F["findEmpty"], F["reelSeenAt"] = 0, 0, 0, 0, U()
      F["missCounted"] = false
      F["reelClassTried"] = false
      F["anchorRefreshed"] = false
    end
    if F["entry"] then
      if F["finishedAt"] then
        Xn["step"]()
        return r
      end
      if F["progressSlot"] then
        local H, c = I(F["progressSlot"])
        if H ~= "progress" then
          F["progressSlot"] = nil
        elseif tonumber(c) and tonumber(c) >= 100 then
          F["finishedAt"] = U()
          F["lastReelTime"] = F["finishedAt"] - F["reelSeenAt"]
          F["lastReadyDelay"] = F["readyAt"] and F["readyAt"] - F["reelSeenAt"] or nil
          F["lastFinishDelay"] = F["readyAt"] and F["finishedAt"] - F["readyAt"] or nil
          Xn["step"]()
          return r
        end
      end
      vn()
      if F["readySlot"] and Un(F["readySlot"], "ready") ~= true then
        return r
      end
      if F["activeSlot"] and Un(F["activeSlot"], "active") ~= true then
        return r
      end
      if F["readySlot"] and not F["readyAt"] then
        F["readyAt"] = U()
      end
      if H["controlBar"] then
        A["controlBarStep"]()
      end
      Xn["step"]()
      if H["instantCatch"] and U() - (F["reelSeenAt"] or U()) >= (p["dualReelSeen"] and not FischMacro["dualInstantReady"]() and 1 or .15) then
        if nn(H["icBoost"]) then
          F["writes"] = F["writes"] + 1
        end
      end
      return r
    end
    if not F["classAnchor"] and (not F["reelClassTried"] and ((F["midReelClassTries"] or 0) < 3 and not FischMacro["winIsVisible"]())) then
      v = 0
      F["reelClassTried"] = true
      F["midReelClassTries"] = (F["midReelClassTries"] or 0) + 1
      cn()
    end
    if F["classAnchor"] and (F["attempts"] == 0 and not F["candidates"]) then
      if rn() then
        F["fastMisses"] = 0
        return r
      end
      if U() - (F["reelSeenAt"] or U()) < y then
        return r
      end
      if not F["missCounted"] then
        F["missCounted"] = true
        F["fastMisses"] = F["fastMisses"] + 1
      end
      if F["fastMisses"] >= 3 then
        F["classAnchor"] = nil
        F["activeNode"] = nil
        F["fastMisses"] = 0
        F["classTried"] = false
        F["calibrateAt"] = 0
      end
    end
    if not H["instantCatch"] and (not H["controlBar"] and not H["forceNonPerfect"]) then
      F["nonPerfectStatus"] = "unavailable: live reel pointer not resolved"
      return r
    end
    if F["candidates"] then
      if U() >= F["nextSampleAt"] then
        F["nextSampleAt"] = U() + .25
        Sn()
      end
      if F["candidates"] and U() > (F["verifyUntil"] or 0) then
        for H, r in ipairs(F["candidates"]) do
          W(r["pe"]["addr"])
        end
        F["candidates"], F["samples"] = nil, nil
        F["failures"] = F["failures"] + 1
        F["nextScanAt"] = U()
      end
      return r
    end
    if F["attempts"] < 3 and U() >= F["nextScanAt"] then
      if not X() then
        return .25
      end
      mn()
      return 0
    end
    if F["attempts"] >= 3 and F["status"] ~= "FAILED" then
      z("FAILED", "gave up for this reel (3 scans)")
    end
    return r
  end
  local Nn = {
    ["enabled"] = false,
    ["desired"] = false,
    ["suppressed"] = false,
    ["controlDesired"] = false,
    ["busy"] = false;
    ["timings"] = Y
  }
  FischMacro["instantReelEnabled"] = function()
    return Nn["enabled"]
  end
  local function yn()
    H["icBoost"] = tonumber(Settings["instant_reel_speed"]) or 3000
    H["icFullBar"] = Settings["instant_reel_full_bar"] == true
    H["controlBar"] = Nn["controlDesired"] and (not Nn["suppressed"] and not FischMacro["dead"])
    H["controlBarSize"] = math["max"](1, math["min"](100, tonumber(Settings["control_bar_size"]) or 50))
    H["forceNonPerfect"] = Settings["instant_reel_non_perfect"] == true and (p["running"] and (not Nn["enabled"] and (Z["CONFIG"]["mode"] == "rod" and (not Nn["suppressed"] and not FischMacro["dead"]))))
  end
  local function Pn()
    local r = Nn["desired"] and (not Nn["suppressed"] and not FischMacro["dead"])
    Nn["enabled"] = r == true
    yn()
    An(Nn["enabled"])
    if Nn["enabled"] and F["status"] == "FAILED" then
      Nn["enabled"], H["instantCatch"] = false, false
      notify("instant reel unavailable: " .. F["detail"], "", 8)
    end
    yn()
    if not Nn["enabled"] then
      F["reelAddr"] = nil
    end
    notify("instant reel " .. (Nn["enabled"] and F["status"]:lower() or "off"), "", 3)
  end
  function Nn.setEnabled(H)
    Nn["desired"] = H == true
    Pn()
    if Nn["desired"] and (not Nn["suppressed"] and not Nn["enabled"]) then
      Nn["desired"] = false
    end
  end
  function Nn.setControlBar(H)
    H = H == true
    if H and (type(findgc) ~= "function" and type(getgc) ~= "function" or type(applygc) ~= "function" or type(readtbl) ~= "function" or type(memory_read) ~= "function") then
      notify("control bar unavailable: Matcha memory functions are missing", "", 6)
      return false
    end
    Nn["controlDesired"] = H
    yn()
    if F["entry"] then
      A["controlBarStep"]()
      Xn["step"]()
    end
    return true
  end
  function Nn.setSuppressed(H)
    H = H == true
    if Nn["suppressed"] == H then
      return
    end
    Nn["suppressed"] = H
    Pn()
  end
  function Nn.step()
    if FischMacro["dead"] then
      return
    end
    yn()
    if H["forceNonPerfect"] and F["entry"] then
      vn()
    end
    if not H["instantCatch"] then
      return
    end
    if not F["entry"] or F["readyAt"] or F["finishedAt"] or not F["readySlot"] or not F["activeSlot"] then
      return
    end
    if U() - (F["reelSeenAt"] or U()) < (p["dualReelSeen"] and not FischMacro["dualInstantReady"]() and 1 or .15) then
      return
    end
    local r = A["playerGui"]()
    local c = r and r:FindFirstChild("reel")
    if not c or c["Address"] ~= F["reelAddr"] then
      return
    end
    if Un(F["readySlot"], "ready") == true and Un(F["activeSlot"], "active") == true then
      F["readyAt"] = U()
      Xn["step"]()
      if nn(H["icBoost"]) then
        F["writes"] = F["writes"] + 1
      end
    end
  end
  function Nn.status()
    return F["status"]
  end
  local Bn = {["nextAt"] = 0}
  FischMacro["catchInfo"] = Bn
  local function wn(H)
    if type(H) ~= "string" then
      return nil
    end
    H = H:gsub("^\"(.*)\"$", "%1"):gsub("<[^>]+>", ""):gsub("[%c]", " ")
    if H == "" or H == "nil" then
      return nil
    end
    return H
  end
  function FischMacro.captureReelFish(H)
    if FischMacro["dead"] or type(readtbl) ~= "function" or not F["classAnchor"] then
      return
    end
    local r = A["playerGui"]()
    local c = J(r, "reel")
    local m = J(c, "bar")
    local S = P(m)
    if not S or H and P(H) ~= S then
      return
    end
    if Bn["pending"] and Bn["pending"]["barAddr"] == S then
      return
    end
    if U() < Bn["nextAt"] then
      return
    end
    Bn["nextAt"] = U() + .1
    if not F["activeNode"] and not o() then
      return
    end
    local v = F["activeNode"]
    local X, D = pcall(memory_read, "int", v + g["v"]["tagOffset"])
    if not X or F["tableTag"] and D ~= F["tableTag"] then
      return
    end
    local Y = a(v)
    local b = Y and a(Y + g["v"]["tableNode"])
    if not b then
      return
    end
    local N, V = pcall(readtbl, b, 128)
    if not N or type(V) ~= "table" then
      return
    end
    local y
    for H, r in ipairs(V) do
      if r["key"] == "fish" then
        y = f(r["value"])
        break
      end
    end
    local B = y and a(y + g["v"]["tableNode"])
    if not B then
      return
    end
    N, V = pcall(readtbl, B, 8)
    if not N or type(V) ~= "table" then
      return
    end
    local w, q
    for H, r in ipairs(V) do
      if r["key"] == "Name" then
        w = wn(r["value"])
      elseif r["key"] == "Mutation" then
        q = wn(r["value"])
      end
    end
    if not w then
      return
    end
    if q and (q ~= "None" and q ~= "none") then
      w = q .. " " .. w
    end
    Bn["pending"] = {["name"] = w, ["barAddr"] = S; ["caught"] = p["caught"] or 0}
  end
  function FischMacro.recordFishCatch(H)
    local r = Bn["pending"]
    local c = H and P(H)
    if r and ((not c or r["barAddr"] == c) and r["caught"] < (p["caught"] or 0)) then
      p["lastFishName"] = r["name"]
    elseif Bn["announcement"] and (not Bn["announcement"]["used"] and (U() - Bn["announcement"]["at"] <= 3 and Bn["announcement"]["caught"] == (p["caught"] or 0) - 1)) then
      p["lastFishName"] = Bn["announcement"]["name"]
      Bn["announcement"]["used"] = true
    else
      p["lastFishName"] = "unknown"
    end
    Bn["pending"] = nil
  end
  function Bn.parseAnnouncement(H)
    if type(H) ~= "string" then
      return nil
    end
    H = H:gsub("<[^>]+>", ""):gsub("%s+", " ")
    local r = H:match("You just caught (.+)$")
    if not r then
      return nil
    end
    r = r:match("^(.-) at [%d,%.]+%s*kg") or r:match("^(.-)!") or r
    r = r:gsub("%s*%([^%)]*%)%s*$", ""):gsub("^an? ", ""):gsub("^x?%d+x? ", "")
    r = r:match("^%s*(.-)%s*$")
    return r ~= "" and r or nil
  end
  Bn["seen"], Bn["pollAt"] = {}, 0
  function Bn.pollAnnouncements()
    if FischMacro["dead"] or U() < Bn["pollAt"] then
      return
    end
    Bn["pollAt"] = U() + .2
    local H = not Bn["primed"]
    Bn["primed"] = true
    local r = A["playerGui"]()
    local c = J(J(J(r, "hud"), "safezone"), "announcements")
    if not c then
      return
    end
    local m = P(c) or c
    if Bn["holderId"] ~= m then
      Bn["holderId"], Bn["seen"] = m, {}
    end
    local S, v = Q(c), {}
    for r = 1, math["min"](#S, 64), 1 do
      local c = S[r]
      if c["Name"] == "catch" then
        local r = P(c) or c
        local m = w(J(c, "Main"))
        v[r] = m
        if not H and m ~= Bn["seen"][r] then
          local H = Bn["parseAnnouncement"](m)
          if H then
            Bn["announcement"] = {["name"] = H; ["at"] = U(); ["caught"] = p["caught"] or 0}
            p["lastFishName"] = H
          end
        end
      end
    end
    Bn["seen"] = v
  end
  pcall(Bn["pollAnnouncements"])
  FischMacro["track"](
    RunService["Heartbeat"]:Connect(
      function()
        local H, r = pcall(Bn["pollAnnouncements"])
        if not H then
          Bn["lastError"] = tostring(r)
        end
      end
    )
  )
  t()
  local function qn()
    if FischMacro["dead"] or F["classTried"] or F["calibrating"] or not X() then
      return
    end
    if type(findgc) ~= "function" or type(readtbl) ~= "function" or type(memory_read) ~= "function" or type(getbase) ~= "function" then
      return
    end
    local r, c = pcall(getbase)
    local m, S = false, nil
    if r and tonumber(c) then
      m, S = pcall(memory_read, "int", tonumber(c))
    end
    if not m or tonumber(S) == nil then
      return
    end
    local U = A["playerGui"]()
    if U and U:FindFirstChild("reel") then
      return
    end
    cn()
    if not H["instantCatch"] then
      z("OFF", "")
    end
  end
  local Jn, Qn = pcall(qn)
  if not Jn then
    F["calibrating"] = false
  end
  task["spawn"](
    function()
      wait(r)
      while not FischMacro["dead"] do
        Nn["busy"] = true
        local c = U()
        local m, S = pcall(
          function()
            yn()
            if Nn["enabled"] or H["controlBar"] or H["forceNonPerfect"] then
              return Yn()
            end
            qn()
            return .5
          end
        )
        Nn["busy"] = false
        local v = U() - c
        Nn["lastStepSeconds"] = v
        if not m then
          F["calibrating"] = false
          local H = tostring(S)
          z("FAILED", H)
          if Nn["lastError"] ~= H then
            Nn["lastError"] = H
            notify("instant reel error: " .. H:sub(1, 120), "", 8)
          end
        end
        if FischMacro["dead"] then
          break
        end
        wait(math["max"](r, m and tonumber(S) or .5))
      end
    end
  )
  FischMacro["instantReelDiagnostics"] = function()
    return {
      ["enabled"] = Nn["enabled"];
      ["status"] = F["status"];
      ["detail"] = F["detail"];
      ["dual"] = Xn["diagnostic"],
      ["pointerReady"] = F["classAnchor"] ~= nil,
      ["method"] = F["lastMethod"];
      ["classTable"] = F["classTbl"];
      ["activeNode"] = F["activeNode"],
      ["nonPerfectStatus"] = F["nonPerfectStatus"];
      ["nonPerfectWrites"] = F["nonPerfectWrites"],
      ["failedReels"] = F["fastMisses"];
      ["quickLookup"] = F["refreshOk"];
      ["classInfo"] = F["classInfo"];
      ["anchorRefreshed"] = F["anchorRefreshed"],
      ["validateFail"] = F["vf"],
      ["trusted"] = g["trusted"],
      ["offsets"] = g["v"];
      ["stepSeconds"] = Nn["lastStepSeconds"],
      ["lookups"] = Y
    }
  end
  FischMacro["instantReelStop"] = function()
    Nn["setEnabled"](false)
  end
  return Nn
end)()
do
  local H = {
    ["dead"] = false;
    ["enabled"] = false;
    ["count"] = 0,
    ["delay"] = .35;
    ["pressHold"] = .05;
    ["held"] = false,
    ["pressedAt"] = 0,
    ["nextClick"] = 0,
    ["status"] = "idle",
    ["dropSel"] = {},
    ["maxRolls"] = 100;
    ["reserve"] = 1000000,
    ["unlimited"] = false;
    ["autoTeleport"] = false;
    ["spent"] = 0,
    ["spentKnown"] = true,
    ["runCount"] = 0,
    ["nextPoll"] = 0;
    ["filters"] = {["sizes"] = {}; ["qualities"] = {}, ["mutations"] = {}, ["custom"] = {}}
  }
  FischMacro["appraiser"] = H
  _G["FischAppraiser"] = H
  local r = {"giant"; "big"; "small"; "tiny"}
  local c = {"shiny"; "sparkling"}
  local m = {
    "albino",
    "darkened",
    "negative",
    "glossy";
    "bioluminescent",
    "lunar",
    "translucent";
    "electric";
    "hexed",
    "silver";
    "entrenched";
    "frozen",
    "mosaic";
    "scorched";
    "amber";
    "abyssal",
    "coral",
    "decayed";
    "gusty",
    "poisoned";
    "fossilized";
    "vined",
    "midas";
    "crimson",
    "honey";
    "petrified";
    "boreal",
    "fallen",
    "greedy";
    "spirit";
    "mourned",
    "mythical",
    "shrouded";
    "soultorn";
    "rhythm",
    "aurora",
    "atlantean",
    "celestial";
    "sinister";
    "glitched";
    "electrified",
    "luminous";
    "crystalline",
    "prism";
    "refracted",
    "titanium";
    "monstrous",
    "skeletal",
    "frostbite"
  }
  H["sizeNames"] = r
  H["qualityNames"] = c
  H["mutationNames"] = m
  local v, X = {}, {}
  for H, r in ipairs(r) do
    v[r] = true
  end
  for H, r in ipairs(c) do
    X[r] = true
  end
  local function D(H)
    return tostring(H or ""):gsub(string["char"](226, 128, 153), "'"):lower()
  end
  local function A(H)
    for H, r in pairs(H) do
      if r then
        return true
      end
    end
    return false
  end
  local function Y(H, r)
    return H == r or H:sub(1, #r + 1) == r .. " "
  end
  local function b(H)
    local r = w(H):gsub("<[^>]+>", "")
    if D(r):find("failed to fetch", 1, true) then
      return nil
    end
    return r
  end
  local function a()
    for H, r in ipairs(s()) do
      local c = J(r, "fishinfo")
      local m = J(c, "Info")
      local S = b(J(m, "_Name"))
      local U = b(J(m, "Subvalues"))
      if S and S ~= "" then
        return {["name"] = S, ["modifiers"] = U or "", ["serial"] = b(J(c, "Serial")) or ""}
      end
    end
    return nil
  end
  local function N()
    local H = getLocalPlayer()
    if not H then
      return nil
    end
    local r = J(J(J(J(J(Workspace, "PlayerStats"), H["Name"]), "T"), H["Name"]), "Stats")
    local c = J(r, "coins")
    local m, v = pcall(
      function()
        return c and tonumber(c["Value"])
      end
    )
    if m and q(v, 0) then
      return v
    end
    c = J(J(H, "leaderstats"), "C$")
    m, v = pcall(
      function()
        return c and tonumber(c["Value"])
      end
    )
    if m and q(v) then
      return v < 0 and v + 4294967296 or v
    end
    return nil
  end
  local function V(H)
    local r, c, m = nil, {}, {}
    for H in D((H or ""):gsub(",", " ")):gmatch("%S+") do
      if v[H] then
        r = r or H
      elseif X[H] then
        c[H] = true
      else
        m[#m + 1] = H
      end
    end
    return r, c, table["concat"](m, " ")
  end
  local function y(r)
    local c = H["filters"]
    local m = A(c["sizes"])
    local S = A(c["qualities"])
    local U = A(c["mutations"])
    if not m and (not S and not U) then
      return "click", "no filters selected - rolling unconditionally"
    end
    local v, X = r["name"], r["modifiers"]
    local n, D, b = V(X)
    local a = not m or n ~= nil and c["sizes"][n] == true
    local N = true
    if S then
      for H, r in pairs(c["qualities"]) do
        if r and not D[H] then
          N = false
          break
        end
      end
    end
    local y = not U
    if U then
      for H, r in pairs(c["mutations"]) do
        if r and Y(b, H) then
          y = true
          break
        end
      end
    end
    local P = v
    if X ~= "" then
      P = P .. ", " .. X
    end
    local B = a and (N and y)
    return B and "stop" or "click", P .. (B and " -> HIT, stopping" or " -> no hit, rolling")
  end
  function H.rebuildMutations()
    local r = {}
    for H in pairs(H["dropSel"]) do
      r[H] = true
    end
    for H in pairs(H["filters"]["custom"]) do
      r[H] = true
    end
    H["filters"]["mutations"] = r
  end
  function H.setMutationSelection(r)
    local c = {}
    if type(r) == "table" then
      for H, r in pairs(r) do
        if type(r) == "string" then
          c[D(r)] = true
        elseif r == true and type(H) == "string" then
          c[D(H)] = true
        end
      end
    end
    H["dropSel"] = c
    H["rebuildMutations"]()
  end
  function H.addCustomMutation(r)
    r = D(r)
    if r ~= "" then
      H["filters"]["custom"][r] = true
      H["rebuildMutations"]()
    end
  end
  function H.syncSettings(m)
    local function S(H)
      local r, c = pcall(
        function()
          return m:GetValue(H)
        end
      )
      return r and c or nil
    end
    for r, c in ipairs(r) do
      H["filters"]["sizes"][c] = S("appraise_size_" .. c) == true
    end
    for r, c in ipairs(c) do
      H["filters"]["qualities"][c] = S("appraise_quality_" .. c) == true
    end
    H["delay"] = tonumber(S("appraise_delay")) or H["delay"]
    H["pressHold"] = tonumber(S("appraise_press_hold")) or H["pressHold"]
    H["maxRolls"] = tonumber(S("appraise_max_rolls")) or H["maxRolls"]
    H["reserve"] = tonumber(S("appraise_reserve")) or H["reserve"]
    H["unlimited"] = S("appraise_unlimited") == true
    local U = S("appraise_auto_teleport")
    if type(U) == "boolean" then
      H["autoTeleport"] = U
    end
    H["setMutationSelection"](S("appraise_mutations"))
  end
  local function P()
    if H["held"] then
      pcall(mouse1release)
      H["held"] = false
    end
  end
  function H.stop(r, c)
    local m = H["enabled"]
    P()
    H["enabled"], H["click"], H["pending"] = false, nil, nil
    H["status"] = r or "idle"
    if H["autoToggle"] then
      pcall(
        function()
          H["autoToggle"]:Set(false)
        end
      )
    end
    if c and f then
      pcall(
        function()
          f:Notify({["title"] = "got it", ["text"] = r:lower(), ["duration"] = 8, ["key"] = "appraise_hit"})
        end
      )
    elseif m and (r and (r ~= "stopped" and r ~= "idle")) then
      notify(r, "", 4)
    end
  end
  function H.unload()
    H["dead"] = true
    H["stop"]("idle")
  end
  function H.setEnabled(r)
    if H["dead"] then
      return
    end
    r = r == true
    if r == H["enabled"] then
      return
    end
    if not r then
      H["stop"]("stopped")
      return
    end
    local function c(r)
      H["stop"](r)
      notify(r, "", 4)
    end
    if FischMacro["treasure"] and FischMacro["treasure"]["job"] then
      c("stop chest claims before appraising")
      return
    end
    local m = a()
    if p["running"] then
      c("pause Auto Fish to appraise")
      return
    end
    if not m then
      c("hold out the fish to appraise first")
      return
    end
    local S, U = y(m)
    if S == "stop" then
      c(U)
      return
    end
    if H["reserve"] > 0 and not N() then
      c("cannot read C$ for reserve check")
      return
    end
    H["enabled"], H["identity"], H["runCount"] = true, m, 0
    H["click"], H["pending"], H["settleUntil"], H["goneAt"] = nil, nil, nil, nil
    H["nextClick"], H["nextPoll"], H["talks"], H["misses"] = 0, 0, 0, 0
    H["forceTalk"], H["lastCost"], H["status"] = false, nil, "starting on " .. m["name"]
    if type(setrobloxinput) == "function" then
      pcall(setrobloxinput, true)
    end
    if FischMacro["winIsVisible"]() then
      FischMacro["winSetVisible"](false)
    end
  end
  local function B(H)
    local r = tostring(math["floor"](H)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return r
  end
  function H.updateStatus(r)
    if r - (H["_uiAt"] or -1) < .2 then
      return
    end
    H["_uiAt"] = r
    if not FischMacro["tabIsVisible"](H["tab"]) then
      return
    end
    local c = ("status: " .. tostring(H["status"])):lower()
    if #c > 70 then
      c = c:sub(1, 68) .. ".."
    end
    if H["statusLabel"] and c ~= H["_uiText"] then
      local r = pcall(
        function()
          H["statusLabel"]:SetText(c)
        end
      )
      if r then
        H["_uiText"] = c
      end
    end
    local m = string["format"]("rolls: %d this run / %d total", H["runCount"], H["count"])
    if H["rollLabel"] and m ~= H["_rollText"] then
      local r = pcall(
        function()
          H["rollLabel"]:SetText(m)
        end
      )
      if r then
        H["_rollText"] = m
      end
    end
    local S = "total spent: C$ " .. B(H["spent"]) .. (H["spentKnown"] and "" or " (partial; C$ unreadable)")
    if H["spentLabel"] and S ~= H["_spentText"] then
      local r = pcall(
        function()
          H["spentLabel"]:SetText(S)
        end
      )
      if r then
        H["_spentText"] = S
      end
    end
  end
  local function Q()
    local H = J(O(), "options")
    if not H or H["Enabled"] == false then
      return {}
    end
    local r = J(H, "safezone")
    local c = {}
    for H = 1, 8, 1 do
      local m = J(r, H .. "option")
      local S = J(m, "text")
      local U = S and b(S)
      if not U or U == "" then
        break
      end
      c[#c + 1] = {["node"] = m; ["text"] = D(U); ["index"] = H}
    end
    return c
  end
  local function R(r, c, m, U, v, X)
    local n, D
    local A, Y, b = pcall(
      function()
        return r["node"]["AbsolutePosition"], r["node"]["AbsoluteSize"]
      end
    )
    if A and (Y and (b and (q(b["X"], 5) and q(b["Y"], 5)))) then
      n, D = Y["X"] + b["X"] / 2, Y["Y"] + b["Y"] / 2
    else
      local m = Workspace["CurrentCamera"]
      local U = m and m["ViewportSize"]
      if not U or not q(U["X"], 1) or not q(U["Y"], 1) then
        H["stop"]("cannot read appraisal option position")
        return
      end
      n, D = U["X"] / 2 + 100, U["Y"] / 2 + 19 + (r["index"] - (c + 1) / 2) * 21
    end
    H["click"] = {
      ["x"] = math["floor"](n);
      ["y"] = math["floor"](D),
      ["stage"] = 0;
      ["bill"] = m;
      ["modifiers"] = U["modifiers"],
      ["coins"] = v
    }
    H["nextClick"] = X
  end
  local function L(r)
    local c = H["click"]
    local m = type(mousemoveabs) == "function" and mousemoveabs or setcursorpos
    if type(m) ~= "function" then
      H["stop"]("cursor movement unavailable")
      return
    end
    if c["stage"] < 2 then
      local S = c["stage"] == 1 and 1 or 0
      local U, v = pcall(m, c["x"] + S, c["y"] + S)
      if not U or v == false then
        H["stop"]("could not aim at appraisal option")
        return
      end
      c["stage"], H["nextClick"] = c["stage"] + 1, r + .12
    else
      H["held"], H["pressedAt"] = true, r
      local m, S = pcall(mouse1press)
      if not m or S == false then
        H["stop"]("could not press appraisal option")
        return
      end
      if c["bill"] then
        H["pending"] = {["coins"] = c["coins"], ["modifiers"] = c["modifiers"], ["untilAt"] = r + 3}
        H["status"] = "waiting for appraisal result"
      else
        H["talks"] = H["talks"] + 1
        H["status"] = "asking for an appraisal"
      end
      H["click"], H["nextClick"] = nil, r + H["pressHold"] + (c["bill"] and H["delay"] or .8)
      if H["talks"] > 40 then
        H["stop"]("stopped: appraiser did not answer")
      end
    end
  end
  local function Z(r)
    if p["running"] then
      H["stop"]("stopped: Auto Fish is on")
      return
    end
    if not t() then
      P()
      H["click"] = nil
      H["status"] = "paused - Roblox not focused"
      return
    end
    local c = a()
    if not c then
      P()
      H["click"] = nil
      H["goneAt"] = H["goneAt"] or r
      H["status"] = "waiting for held fish"
      if r - H["goneAt"] >= 2 then
        H["stop"]("stopped: no fish in your hand")
      end
      return
    end
    H["goneAt"] = nil
    local m = H["identity"]
    if c["name"] ~= m["name"] or c["serial"] ~= "" and (m["serial"] ~= "" and c["serial"] ~= m["serial"]) then
      H["stop"]("stopped: you switched fish")
      return
    end
    if m["serial"] == "" then
      m["serial"] = c["serial"]
    end
    local U = N()
    if H["pending"] then
      local m = H["pending"]
      local S = U and (m["coins"] and U < m["coins"])
      local v = c["modifiers"] ~= m["modifiers"]
      if S or v and (not U or not m["coins"] or r >= m["untilAt"]) then
        H["count"], H["runCount"] = H["count"] + 1, H["runCount"] + 1
        if S then
          H["lastCost"] = m["coins"] - U
          H["spent"] = H["spent"] + H["lastCost"]
        else
          H["spentKnown"] = false
        end
        H["pending"], H["misses"], H["talks"] = nil, 0, 0
        H["settleUntil"] = r + 1.5
        H["settleFrom"] = m["modifiers"]
        H["nextClick"] = math["max"](H["nextClick"], r + H["delay"])
      elseif r < m["untilAt"] then
        return
      else
        H["pending"], H["misses"] = nil, H["misses"] + 1
        H["forceTalk"] = H["misses"] >= 2
      end
    end
    local v, X = y(c)
    if v == "stop" then
      H["stop"](X, X:find("HIT", 1, true) ~= nil)
      return
    end
    if H["settleUntil"] then
      if c["modifiers"] == H["settleFrom"] and r < H["settleUntil"] then
        H["status"] = "waiting for modifiers to settle"
        return
      end
      H["settleUntil"] = nil
    end
    if H["held"] or r < H["nextClick"] then
      return
    end
    if not H["unlimited"] and H["runCount"] >= H["maxRolls"] then
      H["stop"]("stopped: maximum rolls reached")
      return
    end
    if H["reserve"] > 0 and not U then
      H["stop"]("stopped: cannot verify C$ reserve")
      return
    end
    if U and (U <= H["reserve"] or H["lastCost"] and U - H["lastCost"] < H["reserve"]) then
      H["stop"]("stopped: keeping your C$ reserve")
      return
    end
    if H["click"] then
      L(r)
      return
    end
    local n = g()
    if not n then
      H["stop"]("stopped: character unavailable")
      return
    end
    local D
    if H["autoTeleport"] then
      local H = J(Workspace, "world")
      local r = J(J(H, "npcs"), "Appraiser")
      local c = J(r, "HumanoidRootPart")
      local m, U = pcall(
        function()
          return c and c["Position"]
        end
      )
      if m then
        D = U
      end
    end
    if H["autoTeleport"] and not D then
      Hn["toPos"](447.6, 153.5, 206.9)
      H["status"], H["nextClick"] = "going to the Moosewood appraiser", r + 1
      H["talks"] = H["talks"] + 1
    elseif H["autoTeleport"] and (n["Position"] - D)["Magnitude"] > 12 then
      Hn["toPos"](D["X"] - 5, D["Y"] + 2, D["Z"])
      H["status"], H["nextClick"] = "standing at the appraiser", r + .8
      H["talks"] = H["talks"] + 1
    else
      local m = Q()
      local S, v
      if not H["forceTalk"] then
        for H, r in ipairs({"appraise it again", "yes"; "appraise this"}) do
          for H, c in ipairs(m) do
            if c["node"]["Visible"] ~= false and (c["text"]:find(r, 1, true) and (r ~= "yes" or #m <= 3)) then
              S, v = c, r ~= "appraise this"
              break
            end
          end
          if S then
            break
          end
        end
      end
      if S then
        R(S, #m, v, c, U, r)
      else
        H["forceTalk"] = false
        T(69, 60)
        H["talks"] = H["talks"] + 1
        H["status"], H["nextClick"] = "talking to the appraiser", r + 1.2
      end
    end
    if H["talks"] > 40 then
      H["stop"]("stopped: appraiser did not answer")
    end
  end
  function H.step(r, c)
    if H["dead"] then
      return
    end
    if c and (not H["autoToggle"] and C(115)) then
      H["setEnabled"](not H["enabled"])
    end
    if H["held"] and (r - H["pressedAt"] >= H["pressHold"] or not H["enabled"] or p["running"] or not t()) then
      P()
    end
    if H["enabled"] and r >= H["nextPoll"] then
      H["nextPoll"] = r + .05
      local c, m = pcall(Z, r)
      if not c then
        H["stop"]("appraisal error: " .. tostring(m):sub(1, 100))
      end
    end
    H["updateStatus"](r)
  end
end
do
  local r = {
    ["enabled"] = false,
    ["status"] = "off";
    ["queue"] = {};
    ["nextAt"] = nil,
    ["nextTick"] = 0,
    ["runSeconds"] = 0;
    ["lastTick"] = tick(),
    ["lastRunning"] = p["running"],
    ["postedOn"] = false;
    ["caughtAtLast"] = 0;
    ["nextSendAt"] = 0,
    ["sending"] = false,
    ["disconnectSent"] = false
  }
  FischMacro["webhook"] = r
  local v = getLocalPlayer()
  local X = r
  local A = {}
  function A.coins()
    local H, r = pcall(
      function()
        local H = workspace:FindFirstChild("PlayerStats")
        local r = H and H:FindFirstChild(v["Name"])
        local c = r and r:FindFirstChild("T")
        local m = c and c:FindFirstChild(v["Name"])
        local S = m and m:FindFirstChild("Stats")
        local U = S and S:FindFirstChild("coins")
        return U and tonumber(U["Value"])
      end
    )
    if H and r then
      return r
    end
    local c = v:FindFirstChild("leaderstats")
    local m = c and c:FindFirstChild("C$")
    local S = m and tonumber(m["Value"])
    if S and S < 0 then
      S = S + 4294967296
    end
    return S
  end
  local function Y(H)
    if type(H) ~= "number" then
      return "?"
    end
    local r = tostring(math["floor"](math["abs"](H) + .5))
    local c = r:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return (H < 0 and "-" or "") .. c
  end
  local function b(H)
    if type(H) ~= "number" then
      return "?"
    end
    return (H >= 0 and "+" or "") .. Y(H)
  end
  local function a()
    local H = {}
    pcall(
      function()
        local r = v:FindFirstChild("leaderstats")
        local c = r and r:FindFirstChild("Level")
        H["level"] = c and tonumber(c["Value"])
        H["coins"] = A["coins"]()
      end
    )
    pcall(
      function()
        local r = workspace:FindFirstChild("PlayerStats")
        local c = r and r:FindFirstChild(v["Name"])
        local m = c and c:FindFirstChild("T")
        local S = m and m:FindFirstChild(v["Name"])
        local U = S and S:FindFirstChild("Stats")
        local function X(H)
          local r = U and U:FindFirstChild(H)
          return r and tonumber(r["Value"])
        end
        H["total"] = X("tracker_fishcaught")
        H["xp"] = X("xp")
        H["shiny"] = X("tracker_shinycaught")
        H["sparkling"] = X("tracker_sparklingcaught")
        H["mutations"] = X("tracker_mutationcaught")
        H["perfect"] = X("tracker_perfectcatches")
      end
    )
    return H
  end
  local function N(H, r)
    local c = X["base"]
    if not c or type(H[r]) ~= "number" or type(c[r]) ~= "number" then
      return nil
    end
    return H[r] - c[r]
  end
  local function V(H, r)
    local c = string["format"]("https://thumbnails.roblox.com/v1/users/%s?userIds=%d&size=%s&format=Png&isCircular=false", H, v["UserId"], r)
    local S, U = pcall(
      function()
        return game:HttpGet(c)
      end
    )
    if not S or type(U) ~= "string" then
      return nil
    end
    local X, n = pcall(
      function()
        return HttpService:JSONDecode(U)
      end
    )
    local D = X and (type(n) == "table" and (type(n["data"]) == "table" and n["data"][1]))
    return type(D) == "table" and (D["state"] == "Completed" and D["imageUrl"]) or nil
  end
  local function y()
    if X["avatarTried"] then
      return
    end
    X["avatarTried"] = true
    X["headshot"] = V("avatar-headshot", "150x150")
    X["avatar"] = V("avatar", "420x420")
  end
  local function P(H)
    H = math["max"](0, math["floor"](H))
    return string["format"]("%02d:%02d:%02d", math["floor"](H / 3600), math["floor"](H / 60) % 60, H % 60)
  end
  local function B(H, r)
    return table["concat"](
      {
        "# FischHub webhook settings",
        "# Edit in Notepad, save, then click reload webhook.txt in the menu.",
        "",
        "# Discord webhook URL:",
        "webhook_url = " .. (H or "");
        "",
        "# Your Discord user ID (digits only). Leave blank for no disconnect ping:";
        "discord_user_id = " .. (r or "");
        ""
      },
      "\n"
    )
  end
  function r.reload()
    r["url"], r["userId"] = nil, nil
    if type(isfile) == "function" and (not isfile("webhook.txt") and type(writefile) == "function") then
      pcall(writefile, "webhook.txt", B())
    end
    local H, c = pcall(readfile, "webhook.txt")
    local m = H and (type(c) == "string" and c:gsub("^\239\187\191", "")) or ""
    if H and (type(c) == "string" and m:match("^%s*$")) then
      m = B()
      if type(writefile) == "function" then
        pcall(writefile, "webhook.txt", m)
      end
    end
    local S, U, v = "", "", false
    for H in (m .. "\n"):gmatch("([^\n]*)\n") do
      H = H:match("^%s*(.-)%s*$")
      if H ~= "" and (H:sub(1, 1) ~= "#" and H:sub(1, 1) ~= ";") then
        local r, c = H:match("^([%w_]+)%s*=%s*(.-)%s*$")
        if r == "webhook_url" then
          S, v = c, true
        elseif r == "discord_user_id" then
          U, v = c, true
        elseif H:match("^https://") then
          S = H
        end
      end
    end
    if U ~= "" and not U:match("^%d+$") then
      r["status"] = "discord_user_id in webhook.txt must contain digits only"
      return false
    end
    local X, n = S:match("^https://([^/]+)(/api/.*)$")
    local D = n and (n:match("^/api/webhooks/%d+/[%w_%-]+%??[^%s]*$") or n:match("^/api/v%d+/webhooks/%d+/[%w_%-]+%??[^%s]*$"))
    if not X or not (X == "discord.com" or X == "discordapp.com" or X == "canary.discord.com" or X == "ptb.discord.com") or not D then
      r["url"] = nil
      r["status"] = "enter a Discord webhook URL in webhook.txt, then reload"
      return false
    end
    r["url"] = S
    r["userId"] = U ~= "" and U or nil
    if not v and type(writefile) == "function" then
      pcall(writefile, "webhook.txt", B(S, U))
    end
    r["status"] = "webhook.txt loaded"
    return true
  end
  function r.enqueue(H, c, m)
    if not r["enabled"] then
      r["status"] = "enable webhook first"
      return false
    end
    if #r["queue"] >= 8 then
      return false
    end
    for r, m in ipairs(r["queue"]) do
      if m["kind"] == c and m["reason"] == H then
        return false
      end
    end
    local S = {["reason"] = H, ["kind"] = c, ["detail"] = m, ["at"] = tick(); ["on"] = p["running"]}
    if c == "alert" or c == "test" then
      table["insert"](r["queue"], 1, S)
    else
      r["queue"][#r["queue"] + 1] = S
    end
    return true
  end
  function r.setEnabled(H)
    r["enabled"] = H == true
    r["queue"], r["pending"], r["forceAt"] = {}, nil, nil
    r["lastRunning"], r["postedOn"], r["lastTick"] = p["running"], p["running"], tick()
    if not r["enabled"] then
      r["nextAt"] = nil
      r["status"] = "off"
      return
    end
    r["reload"]()
    r["base"] = r["base"] or a()
    r["nextAt"] = tick() + math["max"](1, tonumber(Settings["webhook_minutes"]) or 10) * 60
  end
  function r.worldConditions()
    local r = {}
    local c = J(getService("ReplicatedStorage"), "world")
    local function m(H, r)
      if type(H) ~= "string" then
        return nil
      end
      H = H:gsub("<[^>]+>", ""):match("^[^\r\n]*") or ""
      H = H:lower():gsub("^%s+", ""):gsub("%s+$", "")
      H = H:gsub("^" .. r .. "%s*:%s*", "")
      if H == "" or H == "nil" or H:match("^" .. r .. "%d*$") or H:find("failed to fetch", 1, true) then
        return nil
      end
      if r == "cycle" and (H ~= "day" and H ~= "night") then
        return nil
      end
      return H
    end
    for H, S in ipairs({"cycle", "weather"; "season"}) do
      local U = J(c, S)
      local v, X = pcall(
        function()
          return U and U["Value"]
        end
      )
      if v then
        r[S] = m(X, S)
      end
    end
    local S, U = pcall(
      function()
        return getService("Lighting"):GetAttribute("MinutesAfterMidnight")
      end
    )
    U = S and tonumber(U) or nil
    if U and (U >= 0 and U < 1440) then
      r["cycle"] = U >= 360 and U < 1080 and "day" or "night"
    end
    local v = J(J(J(O(), "hud"), "safezone"), "worldstatuses")
    for H, c in ipairs(Q(v)) do
      local S = tostring(c["Name"] or ""):lower()
      for H, U in ipairs({"cycle"; "weather"; "season"}) do
        if not r[U] and (S == U or S:match("^" .. U .. "%d+$")) then
          local H = J(c, "tooltip")
          if not H then
            local r, m = pcall(
              function()
                return c:GetDescendants()
              end
            )
            if r and type(m) == "table" then
              for r, c in ipairs(m) do
                if c["Name"] == "tooltip" then
                  H = c
                  break
                end
              end
            end
          end
          r[U] = m(w(H or c), U)
        end
      end
    end
    return r
  end
  function r.activeEffects()
    local c = J(J(O(), "hud"), "safezone")
    if not c then
      return nil, nil
    end
    local m, U, v, X = {}, {}, {}, {}
    local function n(H)
      local r, c = pcall(
        function()
          return H["Visible"]
        end
      )
      return not (r and c == false)
    end
    local function D(H)
      return w(H):gsub("<[^>]+>", ""):gsub("[%c]", " "):match("^%s*(.-)%s*$")
    end
    local function A(H)
      local r = H:lower():gsub("%s+", " ")
      if r == "all seasons" or r == "miso's aura" or r == "miso\226\128\153s aura" then
        return true
      end
      for H, c in ipairs({"lure"; "lucky"; "divine", "exalted"}) do
        if r == c or r:match("^" .. c .. "[%s%+%-]*[ivx%d]+$") then
          return true
        end
      end
      return false
    end
    local function Y(H)
      local r, c, m, S = {H}, 1, nil, 0
      while c <= #r and c <= 60 do
        local H = r[c]
        c = c + 1
        if n(H) then
          local c = H["ClassName"]
          if c == "TextLabel" or c == "TextButton" then
            local r = D(H)
            if A(r) then
              S = S + 1
            end
            if r:match("^%d+:%d%d:%d%d:%d%d$") or r:match("^%d+:%d%d:%d%d$") or r:match("^%d+:%d%d$") then
              m = m or r
            end
          end
          for H, c in ipairs(Q(H)) do
            if #r < 60 then
              r[#r + 1] = c
            end
          end
        end
      end
      if S == 1 then
        return m
      end
    end
    local b, a = {{["node"] = c; ["depth"] = 0}}, 1
    while a <= #b and a <= 2500 do
      local H = b[a]
      a = a + 1
      local r = H["node"]
      if n(r) then
        local S = r["ClassName"]
        if S == "TextLabel" or S == "TextButton" then
          local H = D(r)
          if A(H) then
            local S, U = nil, r
            for H = 1, 3, 1 do
              U = U and U["Parent"]
              if not U or U == c then
                break
              end
              S = Y(U)
              if S then
                break
              end
            end
            local X = H .. (S and " - " .. S or "")
            if not v[X:lower()] and #m < 25 then
              v[X:lower()] = true
              m[#m + 1] = X
            end
          end
        end
        if H["depth"] < 12 then
          for r, c in ipairs(Q(r)) do
            if #b < 2500 then
              b[#b + 1] = {["node"] = c; ["depth"] = H["depth"] + 1}
            end
          end
        end
      end
    end
    local N = r["worldConditions"]()
    local function V(H)
      if type(H) ~= "string" then
        return
      end
      H = H:gsub("<[^>]+>", ""):match("^%s*(.-)%s*$")
      local r = H:lower()
      local c = r:find("aurora", 1, true) or r:find("eclipse", 1, true) or r:find("blue moon", 1, true)
      if r == "" or r == "clear" or r == "none" or r == "nil" or r == "false" or r == "no event" or r == "both" or r:find("rbxasset", 1, true) or r:find("name unavailable", 1, true) or r == "weather" or r == "weather status" or r == "event" or r:find("failed to fetch", 1, true) or r == "day" or r == "night" or r == "spring" or r == "summer" or r == "autumn" or r == "fall" or r == "winter" or r == "foggy" or r == "rain" or r == "rainy" or r == "windy" or not c and r == N["weather"] or r:match("^weather%d*$") or r:match("^event%d*$") then
        return
      end
      if not X[r] and #U < 25 then
        X[r] = true
        U[#U + 1] = H
      end
    end
    if N["weather"] and (N["weather"]:find("aurora", 1, true) or N["weather"]:find("eclipse", 1, true) or N["weather"]:find("blue moon", 1, true)) then
      V(N["weather"])
    end
    local y = J(getService("ReplicatedStorage"), "world")
    local P = J(y, "event")
    if P then
      local H, r = pcall(
        function()
          return P["Value"]
        end
      )
      if H then
        V(r)
      end
    end
    local function B(H)
      local r, c = pcall(
        function()
          return H:GetAttribute("CurrentText")
        end
      )
      if r and (type(c) == "string" and (c ~= "" and not c:lower():find("failed to fetch", 1, true))) then
        return c:gsub("<[bB][rR]%s*/?>", "\n"):gsub("<[^>]+>", ""):match("^%s*([^\r\n]+)") or ""
      end
      return D(H)
    end
    if not r["weatherModulesTried"] then
      r["weatherModulesTried"] = true
      pcall(
        function()
          local c = J(getService("ReplicatedStorage"), "shared")
          local m = J(c, "modules")
          local S = J(m, "SharedWeather")
          local U = J(J(m, "library"), "weathers")
          if S then
            r["weatherApi"] = require(S)
          end
          if U then
            r["weatherLibrary"] = require(U)
          end
        end
      )
    end
    if r["weatherApi"] and type(r["weatherApi"]["GetAllActive"]) == "function" then
      local H, c = pcall(
        function()
          return r["weatherApi"]:GetAllActive()
        end
      )
      if not H then
        H, c = pcall(
          function()
            return r["weatherApi"]["GetAllActive"]()
          end
        )
      end
      if H and type(c) == "table" then
        for H, c in pairs(c) do
          local m = type(c) == "string" and c or (type(H) == "string" and H or nil)
          local S = m and (r["weatherLibrary"] and r["weatherLibrary"][m])
          V(type(S) == "table" and (S["DisplayName"] or S["Name"] or m) or m)
        end
      end
    end
    for H, r in ipairs({"clientWeather"; "admin_event", "AdminEventText"}) do
      local c = J(y, r)
      if c and c["ClassName"] == "StringValue" then
        local H, r = pcall(
          function()
            return c["Value"]
          end
        )
        if H then
          V(r)
        end
      end
    end
    local q = J(Workspace, "world")
    local s = {}
    for H, r in pairs({y, J(q, "events"), J(q, "weather")}) do
      s[#s + 1] = r
    end
    for H, r in ipairs(s) do
      local c, m = Q(r), 1
      while m <= #c and m <= 300 do
        local H = c[m]
        m = m + 1
        local r = tostring(H["Name"] or ""):lower()
        local S = not r:find("cycle_", 1, true) and (r:find("weather", 1, true) or r:find("event", 1, true) or r:find("aurora", 1, true) or r:find("rainbow", 1, true) or r:find("tropical", 1, true) or r:find("meteor", 1, true) or r:find("blizzard", 1, true) or r:find("absolute", 1, true) and r:find("dark", 1, true))
        if S then
          local r, c = pcall(
            function()
              return H["Value"]
            end
          )
          if r and H["ClassName"] == "StringValue" then
            V(c)
          elseif r and (H["ClassName"] == "BoolValue" and c == true) then
            V(tostring(H["Name"]):gsub("[_%-]", " "):gsub("[Aa]ctive$", ""))
          end
        end
        for H, r in ipairs(Q(H)) do
          if #c < 300 then
            c[#c + 1] = r
          end
        end
      end
    end
    for H, r in ipairs(
      {
        {"meteor_active", "Meteor"};
        {"blizzard_active"; "Blizzard"},
        {"absolute_darkness_active", "Absolute Darkness"};
        {"absoluteDarkness_active", "Absolute Darkness"};
        {"absoluteDarknessActive"; "Absolute Darkness"}
      }
    ) do
      local c = J(y, r[1])
      local m, S = pcall(
        function()
          return c and c["Value"]
        end
      )
      if m and S == true then
        V(r[2])
      end
    end
    for H, r in ipairs(
      {
        {"AbsoluteDarkness"; "Absolute Darkness"},
        {"DepthsAbsoluteDarkness"; "Absolute Darkness"};
        {"NectarBloom"; "Nectar Bloom"},
        {"BrineStorm", "Brine Storm"},
        {"DripstoneCollapse", "Dripstone Collapse"};
        {"PowerBurst"; "Power Burst"},
        {"Earthquake", "Earthquake"};
        {"Eruption"; "Eruption"},
        {"Blizzard", "Blizzard"},
        {"Avalanche", "Avalanche"};
        {"ZeusStorm", "Zeus Storm"},
        {"PoseidonWrath", "Poseidon Wrath"};
        {"WarSurge", "War Surge"},
        {"SolarChorus", "Solar Chorus"};
        {"StormFlood", "Storm Flood"},
        {"SoulScourge", "Soul Scourge"},
        {"WispHaunt", "Wisp Haunt"},
        {"DustStorm"; "Dust Storm"},
        {"TorrentialRain", "Torrential Rain"}
      }
    ) do
      local c, m = pcall(
        function()
          local H = Workspace:GetAttribute(r[1])
          if H == nil then
            H = Workspace:GetAttribute(r[1] .. "Active")
          end
          return H
        end
      )
      if c then
        local H = tonumber(m)
        if H and H >= 1000000000000 then
          H = H / 1000
        end
        local c, U = pcall(
          function()
            return Workspace:GetServerTimeNow()
          end
        )
        if not c or type(U) ~= "number" then
          U = os["time"]()
        end
        if m == true or type(m) == "string" and m:lower() == "true" or H and (H > 0 and (H < 100000000 or H > U)) then
          V(r[2])
        end
      end
    end
    local g = J(c, "worldstatuses")
    local R = false
    for H, r in ipairs(Q(g)) do
      if tostring(r["Name"] or ""):lower():match("^weather%d+$") and n(r) then
        local H = J(r, "tooltip")
        local c = H and B(H):lower() or ""
        if N["weather"] and c == N["weather"] then
          R = true
        end
      end
    end
    for H, r in ipairs(Q(g)) do
      local c = tostring(r["Name"] or ""):lower()
      if n(r) and (c:match("^weather%d*$") or c:find("event", 1, true)) then
        local H, m = {r}, 1
        local S = false
        while m <= #H and m <= 60 do
          local r = H[m]
          m = m + 1
          local U = r["ClassName"]
          if U == "TextLabel" or U == "TextButton" then
            local H = B(r):gsub("^[Ww]eather%s*:%s*", ""):gsub("^[Ee]vent%s*:%s*", "")
            local m = H:lower()
            if tostring(r["Name"] or ""):lower() == "tooltip" and m:find("failed to fetch", 1, true) then
              S = true
            end
            if c:find("event", 1, true) or R or m:find("aurora", 1, true) or m:find("eclipse", 1, true) or m:find("blue moon", 1, true) then
              V(H)
            end
          end
          for r, c in ipairs(Q(r)) do
            if #H < 60 then
              H[#H + 1] = c
            end
          end
        end
        if S and c:find("adminevent", 1, true) then
          V("Admin Event")
        elseif S and (c:find("event", 1, true) or R) then
          V("unidentified effect (" .. c .. "; tooltip unreadable)")
        end
      end
    end
    return m, U
  end
  function r.footer()
    local H, c = "out at sea", 160000
    local m = R()
    if m then
      for r, S in pairs(Hn["locations"]) do
        local U, v, X = m["X"] - S["X"], m["Y"] - S["Y"], m["Z"] - S["Z"]
        local n = U * U + v * v + X * X
        if n < c then
          H, c = "near " .. r:lower(), n
        end
      end
    end
    local S = r["worldConditions"]()
    local U = {
      H,
      S["cycle"] or "unknown time";
      S["weather"] or "unknown weather",
      S["season"] or "unknown season"
    }
    local v, X = pcall(os["date"], "%m/%d/%Y %I:%M %p")
    if v and type(X) == "string" then
      X = X:gsub("^0", ""):gsub("/0", "/"):gsub(" 0", " ")
      U[#U + 1] = X
    end
    return {["text"] = table["concat"](U, " \194\183 ")}
  end
  function r.report(H, c)
    local m = a()
    r["base"] = r["base"] or m
    local S = p["caught"] or 0
    local U = p["running"] and "Auto Fish is running" or "Auto Fish is stopped"
    local X = {
      ["auto fish started"] = "Started";
      ["auto fish stopped"] = "Stopped";
      ["update"] = "Session update";
      ["test"] = "Test report";
      ["disconnected"] = "Disconnected"
    }
    U = "**" .. (X[H] or "Session report") .. "** \194\183 " .. U
    if c then
      U = U .. "\n" .. tostring(c)
    end
    local D = {
      ["title"] = "Fisch Macro - WR@ITH",
      ["description"] = U:sub(1, 2000);
      ["color"] = H == "disconnected" and 15158332 or (p["running"] and 3066993 or 9807270);
      ["author"] = {["name"] = tostring(v and v["Name"] or "player"); ["icon_url"] = r["headshot"]};
      ["footer"] = r["footer"](),
      ["fields"] = {
        {
          ["name"] = "Caught",
          ["value"] = Y(S) .. " (" .. b(S - r["caughtAtLast"]) .. ")",
          ["inline"] = true
        };
        {
          ["name"] = "Catch rate";
          ["value"] = r["runSeconds"] >= 60 and string["format"]("%.1f / hr", S / (r["runSeconds"] / 3600)) or "Calculating";
          ["inline"] = true
        };
        {["name"] = "Fishing time", ["value"] = P(r["runSeconds"]), ["inline"] = true},
        {["name"] = "C$"; ["value"] = Y(m["coins"]) .. " (" .. b(N(m, "coins")) .. ")", ["inline"] = true},
        {
          ["name"] = "Level";
          ["value"] = Y(m["level"]) .. " (" .. b(N(m, "level")) .. ")",
          ["inline"] = true
        };
        {
          ["name"] = "Rod",
          ["value"] = tostring(p["rod"] ~= "" and p["rod"] or "None equipped");
          ["inline"] = true
        }
      }
    }
    local A, V, y = pcall(r["activeEffects"])
    local function B(H, r)
      local c = (not A or r == nil) and "Unavailable" or (#r > 0 and "\226\128\162 " .. table["concat"](r, "\n\226\128\162 ") or "None detected")
      D["fields"][#D["fields"] + 1] = {["name"] = H, ["value"] = tostring(c):sub(1, 1024), ["inline"] = false}
    end
    B("Active Boosts", V)
    B("World Effects", y)
    if r["avatar"] then
      D["thumbnail"] = {["url"] = r["avatar"]}
    end
    D["footer"]["icon_url"] = "https://cdn.discordapp.com/attachments/1497093425709973538/1573729294537203732/FischLogo.png?ex=6b03111e&is=6b01bf9e&hm=240eb4fce435af4b371febc4817600517ee872b93ede6a729d497ef21edbfee0&"
    if (p["lost"] or 0) + (p["timeouts"] or 0) > 0 then
      D["fields"][#D["fields"] + 1] = {
        ["name"] = "Missed";
        ["value"] = tostring(p["lost"] or 0) .. " lost / " .. tostring(p["timeouts"] or 0) .. " timed out";
        ["inline"] = true
      }
    end
    local w = {}
    for H, r in ipairs({"shiny", "sparkling"; "mutations"; "perfect"}) do
      local c = N(m, r)
      if c and c > 0 then
        w[#w + 1] = b(c) .. " " .. r
      end
    end
    if #w > 0 then
      D["fields"][#D["fields"] + 1] = {["name"] = "Bonuses"; ["value"] = table["concat"](w, " \194\183 "); ["inline"] = false}
    end
    if FischMacro["appraiser"] and FischMacro["appraiser"]["enabled"] then
      D["fields"][#D["fields"] + 1] = {
        ["name"] = "Appraiser";
        ["value"] = tostring(FischMacro["appraiser"]["status"]) .. " \194\183 " .. tostring(FischMacro["appraiser"]["count"] or 0) .. " rolls",
        ["inline"] = false
      }
    end
    local q = {["username"] = "FischHub", ["embeds"] = {D}}
    local J = r["userId"]
    if J and H == "disconnected" then
      q["content"] = "<@" .. J .. ">"
      q["allowed_mentions"] = {["users"] = {J}}
    end
    return q
  end
  function r.send(H)
    if r["sending"] or FischMacro["dead"] or not r["enabled"] then
      return false
    end
    if not r["reload"]() then
      r["nextSendAt"] = tick() + 5
      return false
    end
    r["sending"] = true
    local c, S, U = pcall(
      function()
        if false and Settings["webhook_avatar"] then -- avatar fetch disabled (offline)
          y()
        end
        local c = r["url"]:gsub("([?&])wait=[^&]*", "%1wait=true")
        if not c:find("[?&]wait=") then
          c = c .. (c:find("?", 1, true) and "&" or "?") .. "wait=true"
        end
        local S = HttpService:JSONEncode(r["report"](H["reason"], H["detail"]))
        local U, v = pcall(
          function()
            return game:HttpPost(c, S, "application/json")
          end
        )
        if not U then
          return false
        end
        local X, n = pcall(
          function()
            return HttpService:JSONDecode(v)
          end
        )
        if X and (type(n) == "table" and n["id"]) then
          return true
        end
        if X and (type(n) == "table" and tonumber(n["retry_after"])) then
          return false, math["max"](2, tonumber(n["retry_after"]))
        end
        return false
      end
    )
    r["sending"] = false
    r["nextSendAt"] = tick() + (c and (S and 2) or math["max"](60, tonumber(U) or 0))
    if c and S then
      if H["kind"] == "update" then
        r["caughtAtLast"] = p["caught"] or 0
      end
      if H["kind"] == "update" or H["kind"] == "event" then
        r["postedOn"] = H["on"]
        r["nextAt"] = tick() + math["max"](1, tonumber(Settings["webhook_minutes"]) or 10) * 60
      end
      r["status"] = "sent: " .. H["reason"]
      return true
    end
    r["status"] = "send failed; check webhook.txt and Matcha HTTP access (retry in 60s)"
    return false
  end
  local function q()
    local r = getService("CoreGui")
    local c = J(J(J(r, "RobloxPromptGui"), "promptOverlay"), "ErrorPrompt")
    if not c or c["Visible"] == false then
      return nil
    end
    local m, S = "Disconnected", "Roblox connection closed"
    for H, r in ipairs(c:GetDescendants()) do
      if r["ClassName"] == "TextLabel" then
        if r["Name"] == "ErrorTitle" then
          m = tostring(r["Text"] or m)
        elseif r["Name"] == "ErrorMessage" then
          S = tostring(r["Text"] or S)
        end
      end
    end
    return m .. ": " .. S
  end
  function r.step()
    if FischMacro["dead"] or not r["enabled"] or r["sending"] or tick() < r["nextTick"] then
      return
    end
    local H = tick()
    r["nextTick"] = H + 1
    if r["lastRunning"] then
      r["runSeconds"] = r["runSeconds"] + math["max"](0, H - r["lastTick"])
    end
    r["lastTick"] = H
    if p["running"] ~= r["lastRunning"] then
      r["lastRunning"] = p["running"]
      for H = #r["queue"], 1, -1 do
        local c = r["queue"][H]["kind"]
        if c == "event" or c == "update" then
          table["remove"](r["queue"], H)
        end
      end
      r["nextAt"] = H + math["max"](1, tonumber(Settings["webhook_minutes"]) or 10) * 60
      if Settings["webhook_events"] then
        r["pending"] = {
          ["reason"] = p["running"] and "auto fish started" or "auto fish stopped",
          ["on"] = p["running"];
          ["at"] = H
        }
      end
    end
    if Settings["webhook_disconnect"] then
      local H, c = pcall(q)
      if H and (c and not r["disconnectSent"]) then
        r["disconnectSent"] = r["enqueue"]("disconnected", "alert", c)
      elseif H and not c then
        r["disconnectSent"] = false
      end
    end
    if r["pending"] and H >= r["pending"]["at"] then
      if r["pending"]["on"] ~= r["postedOn"] then
        r["enqueue"](r["pending"]["reason"], "event")
      end
      r["pending"] = nil
    end
    if Settings["webhook_updates"] and (p["running"] and not r["pending"]) then
      r["nextAt"] = r["nextAt"] or H + math["max"](1, tonumber(Settings["webhook_minutes"]) or 10) * 60
      if H >= r["nextAt"] then
        r["enqueue"]("update", "update")
        r["nextAt"] = H + math["max"](1, tonumber(Settings["webhook_minutes"]) or 10) * 60
      end
    else
      r["nextAt"] = nil
    end
    local c = r["queue"][1]
    if not c or H < r["nextSendAt"] then
      return
    end
    local m = not p["running"] or p["phase"] ~= "FISHING" and (p["phase"] ~= "SHAKE" and p["phase"] ~= "CASTING")
    if c["kind"] == "update" and (not m and H - c["at"] < 60) then
      return
    end
    if r["send"](c) then
      table["remove"](r["queue"], 1)
    end
  end
  FischMacro["track"](
    RunService["Heartbeat"]:Connect(
      function()
        local H = pcall(r["step"])
        if not H then
          r["sending"] = false
          r["nextTick"] = tick() + 5
          r["status"] = "report error; retrying"
        end
        if r["label"] and (FischMacro["winIsVisible"]() and (not FischMacro["uiDragging"]() and tick() >= (r["labelAt"] or 0))) then
          r["labelAt"] = tick() + 1
          local H = r["status"]
          if H ~= r["labelText"] then
            pcall(
              function()
                r["label"]:SetText(H)
              end
            )
            r["labelText"] = H
          end
        end
      end
    )
  )
end
do
  local H = {
    ["enabled"] = false;
    ["objects"] = {},
    ["parts"] = {},
    ["positions"] = {},
    ["rows"] = {},
    ["seconds"] = 0;
    ["lastAt"] = tick(),
    ["wasRunning"] = p["running"];
    ["caught"] = p["caught"] or 0;
    ["lastFish"] = "--",
    ["nextAt"] = 0
  }
  FischMacro["statusOverlay"] = H
  local r, m = Color3["fromRGB"](151, 128, 232), Color3["fromRGB"](211, 212, 217)
  local S = Color3["fromRGB"](115, 119, 128)
  local v, X, A, Y = 24, 160, 352, 326
  local b = {
    ["accent"] = r,
    ["text"] = m,
    ["sub"] = m,
    ["mute"] = S;
    ["win"] = Color3["fromRGB"](17, 13, 18),
    ["side"] = Color3["fromRGB"](21, 17, 22);
    ["card"] = Color3["fromRGB"](27, 22, 28),
    ["line"] = Color3["fromRGB"](52, 45, 54);
    ["box"] = Color3["fromRGB"](40, 35, 41)
  }
  local function a(H)
    return f and (f["C"] and f["C"][H]) or b[H] or m
  end
  local function N(r, c)
    local m = FischMacro["draw"](r)
    m["Color"], m["Visible"] = a(c), false
    H["z"] = (H["z"] or 20) + 1
    m["ZIndex"] = r == "Text" and H["z"] + 200 or H["z"]
    H["objects"][#H["objects"] + 1] = m
    H["parts"][#H["parts"] + 1] = {["drawing"] = m, ["role"] = c; ["kind"] = r}
    return m
  end
  local function V(r, c, m, S, U)
    local n = N("Square", U)
    n["Filled"], n["Position"], n["Size"] = true, Vector2["new"](r, c), Vector2["new"](m, S)
    H["positions"][n] = {["x"] = r - v, ["y"] = c - X}
    return n
  end
  local function y(r, c, m, S)
    local U = N("Circle", S)
    U["Filled"], U["Position"], U["Radius"] = true, Vector2["new"](r, c), m
    H["positions"][U] = {["x"] = r - v; ["y"] = c - X}
    pcall(
      function()
        U["NumSides"] = 24
      end
    )
    return U
  end
  local function P(r, c, m, S)
    local U = N("Text", S)
    U["Position"], U["Text"] = Vector2["new"](r, c), m
    H["positions"][U] = {["x"] = r - v; ["y"] = c - X}
    local n = pcall(
      function()
        U["Size"] = 13
      end
    )
    if not n then
      assert(
        pcall(
          function()
            U["FontSize"] = 13
          end
        ),
        "overlay text size unavailable"
      )
    end
    U["Center"], U["Outline"] = false, false
    pcall(
      function()
        U["Font"] = f and f["FontObj"] or Drawing["Fonts"]["UI"]
      end
    )
    return U
  end
  local function B()
    local r = f and f["_sv"] or 0
    if H["styleLibrary"] == f and H["styleVersion"] == r then
      return
    end
    H["styleLibrary"], H["styleVersion"] = f, r
    H["textSize"] = math["max"](10, math["min"](20, tonumber(f and f["TextSize"]) or 13))
    local c = H["textSize"]
    for H, r in ipairs(H["parts"]) do
      local m = r["drawing"]
      m["Color"] = a(r["role"])
      if r["kind"] == "Text" then
        local H = f and f["_sizeMode"]
        local r = H == 1 and pcall(
          function()
            m["FontSize"] = c
          end
        ) or H == 3 and pcall(
          function()
            m["Size"] = Vector2["new"](c, c)
          end
        ) or pcall(
          function()
            m["Size"] = c
          end
        )
        if not r then
          pcall(
            function()
              m["FontSize"] = c
            end
          )
        end
        pcall(
          function()
            m["Font"] = f and f["FontObj"] or Drawing["Fonts"]["UI"]
          end
        )
        m["Outline"] = f and f["TextOutline"] == true or false
      else
        m["Transparency"] = tonumber(f and f["Opacity"]) or 1
      end
    end
    for H, r in ipairs(H["rows"]) do
      r["lastText"] = nil
      r["dotRole"] = nil
    end
  end
  local function w()
    if H["built"] then
      return
    end
    V(v - 1, X - 1, A + 2, Y + 2, "line")
    V(v, X, A, Y, "win")
    V(v, X, A, 36, "side")
    V(v, X, A, 2, "accent")
    P(v + 34, X + 11, "Fisch Macro", "text")
    P(v + 140, X + 11, "session", "mute")
    V(v, X + 36, A, 1, "line")
    V(v + 11, X + 49, A - 22, 249, "line")
    V(v + 12, X + 50, A - 24, 247, "card")
    P(v + 34, X + 57, "macro status", "sub")
    V(v + 22, X + 79, A - 44, 1, "line")
    for r, c in ipairs({"Macro"; "Phase"; "Rod", "Instant", "Caught"; "Lost", "Failures"; "Runtime"; "Last"}) do
      local m = X + 87 + (r - 1) * 22
      H["rows"][r] = {
        ["dot"] = y(v + 24, m + 7, 2, "mute"),
        ["label"] = P(v + 34, m, c:lower(), "mute");
        ["value"] = P(v + 140, m, "--", "text"),
        ["y"] = m,
        ["name"] = c:lower()
      }
    end
    V(v + 12, X + 310, A - 24, 4, "box")
    H["fill"] = V(v + 12, X + 310, 0, 4, "accent")
    H["styleVersion"] = nil
    B()
    H["built"] = true
  end
  local function J()
    H["dragging"], H["shown"] = false, false
    for H, r in ipairs(H["objects"]) do
      r["Visible"] = false
    end
  end
  local function Q(r, c)
    local m, S = r - v, c - X
    if m == 0 and S == 0 then
      return
    end
    for m, S in ipairs(H["objects"]) do
      local U = H["positions"][S]
      S["Position"] = Vector2["new"](r + U["x"], c + U["y"])
    end
    for H, r in ipairs(H["rows"]) do
      r["y"] = r["y"] + S
    end
    v, X = r, c
  end
  local function O()
    if not H["enabled"] or not H["built"] then
      return
    end
    if type(ismouse1pressed) ~= "function" then
      return
    end
    local r = ismouse1pressed() == true
    local c = r and not H["mouseDown"]
    H["mouseDown"] = r
    if not r or not t() then
      if H["dragging"] and H["pendX"] then
        Q(H["pendX"], H["pendY"])
      end
      H["dragging"], H["pendX"] = false, nil
      return
    end
    local m = H["mouse"]
    if not m then
      local r = getLocalPlayer()
      m = r and r:GetMouse()
      H["mouse"] = m
    end
    local S, n = m and m["X"], m and m["Y"]
    if not q(S) or not q(n) then
      H["mouse"], H["dragging"] = nil, false
      return
    end
    if c and (S >= v and (S <= v + A and (n >= X and n <= X + 36))) then
      H["dragging"], H["dragX"], H["dragY"] = true, S - v, n - X
    end
    if not H["dragging"] then
      return
    end
    local D, Y = math["max"](0, S - H["dragX"]), math["max"](0, n - H["dragY"])
    H["pendX"], H["pendY"] = D, Y
    local b = os["clock"]()
    if b - (H["moveAt"] or 0) < .016 then
      return
    end
    H["moveAt"] = b
    H["pendX"] = nil
    Q(D, Y)
  end
  function H.setEnabled(r)
    H["enabled"], Settings["status_overlay"] = r == true, r == true
    if H["enabled"] then
      local r, c = pcall(w)
      if not r then
        H["enabled"], Settings["status_overlay"], H["built"] = false, false, false
        H["lastError"] = tostring(c)
        local r = {}
        for H, c in ipairs(H["objects"]) do
          r[c] = true
          pcall(
            function()
              c["Visible"] = false
              c:Remove()
            end
          )
        end
        for H = #FischMacro["drawings"], 1, -1 do
          if r[FischMacro["drawings"][H]] then
            table["remove"](FischMacro["drawings"], H)
          end
        end
        H["objects"], H["parts"], H["positions"], H["rows"] = {}, {}, {}, {}
        notify("status overlay failed: " .. H["lastError"], "", 6)
        return
      end
      H["nextAt"] = 0
    else
      J()
    end
  end
  function H.reset()
    H["seconds"], H["lastAt"], H["caught"] = 0, tick(), p["caught"] or 0
    H["lastFish"] = "--"
    p["lastFishName"] = nil
    if FischMacro["catchInfo"] then
      FischMacro["catchInfo"]["pending"], FischMacro["catchInfo"]["announcement"] = nil, nil
    end
  end
  local function s(r)
    B()
    local c = p["caught"] or 0
    H["lastFish"] = p["lastFishName"] or H["lastFish"]
    H["caught"] = c
    local m = p["running"] and (I[p["phase"]] or tostring(p["phase"])) or "idle"
    m = m:sub(1, 1):upper() .. m:sub(2)
    local S = math["floor"](H["seconds"])
    local U = {
      p["running"] and "ON" or "OFF",
      m;
      p["rod"] ~= "" and p["rod"] or "--";
      Sn["status"](),
      tostring(c);
      tostring(p["lost"] or 0);
      tostring(p["timeouts"] or 0),
      string["format"]("%02d:%02d:%02d", math["floor"](S / 3600), math["floor"](S / 60) % 60, S % 60),
      H["lastFish"]
    }
    if not H["shown"] then
      for H, r in ipairs(H["objects"]) do
        r["Visible"] = true
      end
      H["shown"] = true
      H["fillW"], H["fillVis"] = nil, nil
    end
    for r, c in ipairs(H["rows"]) do
      local m = tostring(U[r])
      local S = (H["textSize"] or 13) * .54
      local X = v + 140
      local n = v + A - 24 - X
      local D = math["max"](4, math["floor"](n / S))
      if #m > D then
        m = m:sub(1, D - 3) .. "..."
      end
      if c["lastText"] ~= m then
        c["value"]["Text"] = m
        c["value"]["Position"] = Vector2["new"](X, c["y"])
        c["lastText"] = m
      end
      local Y = r == 4 and Sn["enabled"] and "accent" or "mute"
      if c["dotRole"] ~= Y then
        c["dot"]["Color"] = a(Y)
        c["dotRole"] = Y
      end
    end
    local X = p["running"] and (p["phase"] == "FISHING" and tonumber(p["maxProgress"])) or 0
    local n = math["floor"]((A - 24) * math["max"](0, math["min"](1, (X or 0) / 100)))
    if H["fillW"] ~= n then
      H["fill"]["Size"] = Vector2["new"](n, 4)
      H["fillW"] = n
    end
    local D = (X or 0) > 0
    if H["fillVis"] ~= D then
      H["fill"]["Visible"] = D
      H["fillVis"] = D
    end
  end
  FischMacro["track"](
    RunService["RenderStepped"]:Connect(
      function()
        if FischMacro["dead"] then
          return
        end
        local r = tick()
        if H["wasRunning"] then
          H["seconds"] = H["seconds"] + math["max"](0, r - H["lastAt"])
        end
        H["lastAt"], H["wasRunning"] = r, p["running"]
        local c = pcall(O)
        if not c then
          H["dragging"] = false
        end
        if not H["enabled"] or H["dragging"] or r < H["nextAt"] then
          return
        end
        H["nextAt"] = r + .2
        local m, S = pcall(s, r)
        if not m then
          H["lastError"] = tostring(S)
        end
      end
    )
  )
end
do
  --[[ bundled zero-inspired UI; no network ]]
  local H = [==[
local VERSION = "1.0.24"

do
    local old = rawget(_G, "main")
    if type(old) == "table" and not old._dead then
        if old.Version == VERSION and type(old.CreateWindow) == "function" and not rawget(_G, "ZEROUI_RELOAD") then return old end
        pcall(function() old:Unload() end)
    end
end

local floor, max, min = math.floor, math.max, math.min
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function now() return tick() end

local Library = {
    Version = VERSION, Windows = {}, Flags = {},
    CustomThemes = {},
    Settings = { cursorOffset = { 0, 0 } },
    Opacity = 1, TextOutline = false, TextSize = 13, SizeDelta = 0, FontName = "UI",
    PresetName = "zero pink",
    _sv = 1, _objs = {}, _conns = {}, _toasts = {}, _unloadFns = {}, _dead = false,
}
_G.main = Library

local function svc(name)
    for _ = 1, 40 do
        local ok, s = pcall(function() return game:GetService(name) or game[name] end)
        if ok and s then return s end
        wait(0.1)
    end
end
local RunService  = svc("RunService")
local Players     = svc("Players")
local HttpService = svc("HttpService")
local lp = Players and Players.LocalPlayer

local function C3(c) return Color3.fromRGB(floor(c[1] + .5), floor(c[2] + .5), floor(c[3] + .5)) end
local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
local function hex2rgb(h)
    h = string.gsub(tostring(h or ""), "#", "")
    if #h == 6 then
        local r, g, b = tonumber(string.sub(h, 1, 2), 16), tonumber(string.sub(h, 3, 4), 16), tonumber(string.sub(h, 5, 6), 16)
        if r and g and b then return { r, g, b } end
    end
end
local function rgb2hex(c) return string.format("#%02X%02X%02X", floor(c[1] + .5), floor(c[2] + .5), floor(c[3] + .5)) end
local function hsv2rgb(h, s, v)
    h = (h % 1) * 6
    local i = floor(h)
    local f = h - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local r, g, b
    if i == 0 then r, g, b = v, t, p elseif i == 1 then r, g, b = q, v, p elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v elseif i == 4 then r, g, b = t, p, v else r, g, b = v, p, q end
    return { r * 255, g * 255, b * 255 }
end
local function rgb2hsv(c)
    local r, g, b = c[1] / 255, c[2] / 255, c[3] / 255
    local mx, mn = max(r, g, b), min(r, g, b)
    local d = mx - mn
    local h = 0
    if d > 0 then
        if mx == r then h = ((g - b) / d) % 6 elseif mx == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
        h = h / 6
    end
    return h, (mx == 0) and 0 or d / mx, mx
end
local function toRGB(v)
    if type(v) == "string" then return hex2rgb(v) end
    if type(v) == "table" and v[1] and v[2] and v[3] then return { v[1], v[2], v[3] } end
    if type(v) == "table" and v.r and v.g and v.b then return { v.r, v.g, v.b } end
    local ok, r, g, b = pcall(function() return v.R, v.G, v.B end)
    if ok and type(r) == "number" then return { r * 255, g * 255, b * 255 } end
end

local PRESET_ORDER = { "zero pink", "monochrome", "graphite", "deep sea", "rose noir", "terminal",
                       "ultraviolet", "obsidian", "nordic", "sakura", "amber" }
local function P(a, bg, grp, top, bor, txt) return { accent = a, background = bg, group = grp, topbar = top, border = bor, text = txt } end
local PRESETS = {
    ["zero pink"]   = P({ 255, 92, 138 }, { 17, 13, 18 }, { 27, 22, 28 }, { 21, 17, 22 }, { 52, 45, 54 }, { 236, 232, 237 }),
    monochrome      = P({ 220, 220, 220 }, { 14, 14, 14 }, { 22, 22, 22 }, { 18, 18, 18 }, { 48, 48, 48 }, { 232, 232, 232 }),
    graphite        = P({ 130, 170, 255 }, { 20, 21, 24 }, { 29, 31, 35 }, { 24, 25, 29 }, { 54, 57, 63 }, { 226, 229, 235 }),
    ["deep sea"]    = P({ 60, 200, 220 }, { 9, 16, 24 }, { 15, 26, 38 }, { 11, 20, 31 }, { 30, 52, 72 }, { 218, 236, 244 }),
    ["rose noir"]   = P({ 232, 96, 124 }, { 14, 10, 12 }, { 24, 17, 20 }, { 18, 13, 15 }, { 56, 38, 44 }, { 240, 226, 230 }),
    terminal        = P({ 90, 255, 120 }, { 6, 10, 7 }, { 12, 18, 13 }, { 8, 13, 9 }, { 28, 52, 32 }, { 190, 245, 200 }),
    ultraviolet     = P({ 170, 110, 255 }, { 15, 11, 24 }, { 24, 18, 38 }, { 19, 14, 31 }, { 52, 40, 82 }, { 230, 222, 248 }),
    obsidian        = P({ 255, 255, 255 }, { 8, 8, 10 }, { 16, 16, 19 }, { 11, 11, 14 }, { 38, 38, 44 }, { 238, 238, 242 }),
    nordic          = P({ 136, 192, 208 }, { 36, 41, 51 }, { 46, 52, 64 }, { 41, 46, 57 }, { 67, 76, 94 }, { 229, 233, 240 }),
    sakura          = P({ 255, 150, 190 }, { 30, 22, 27 }, { 41, 31, 37 }, { 35, 26, 31 }, { 74, 56, 66 }, { 250, 232, 240 }),
    amber           = P({ 255, 176, 40 }, { 16, 12, 6 }, { 26, 20, 10 }, { 20, 15, 8 }, { 62, 48, 24 }, { 248, 236, 210 }),
}
local ROLE_LIST = { "accent", "background", "group", "topbar", "border", "text" }

Library.Roles = {}
for k, v in pairs(PRESETS["zero pink"]) do Library.Roles[k] = { v[1], v[2], v[3] } end

function Library:_derive()
    local r = self.Roles
    local R = { win = r.background, side = r.topbar, card = r.group, line = r.border, text = r.text, accent = r.accent }
    R.box    = mix(r.group, r.text, .09)
    R.hover  = mix(r.topbar, r.text, .06)
    R.active = mix(r.topbar, r.text, .11)
    R.sub    = mix(r.text, r.background, .22)
    R.mute   = mix(r.text, r.background, .52)
    self.R, self.C = R, {}
    for k, v in pairs(R) do self.C[k] = C3(v) end
    self._sv = self._sv + 1
    for _, w in ipairs(self.Windows) do w._dirty = true end
end
Library:_derive()

local FADE = { win = true, side = true, card = true, box = true, line = true, hover = true, active = true }
local DIM  = { text = "mute", sub = "mute", accent = "mute" }

local function wrapText(s, n)
    local lines = {}
    for para in string.gmatch(tostring(s or "") .. "\n", "(.-)\n") do
        local cur = ""
        for word in string.gmatch(para, "%S+") do
            if #cur > 0 and #cur + #word + 1 > n then lines[#lines + 1] = cur; cur = word
            else cur = (#cur > 0) and (cur .. " " .. word) or word end
        end
        if #cur > 0 then lines[#lines + 1] = cur end
    end
    return lines
end
local function termsOf(q)
    local t = {}
    for w in string.gmatch(string.lower(q or ""), "%S+") do t[#t + 1] = w end
    return t
end
local function hasAll(s, terms)
    for _, t in ipairs(terms) do if not string.find(s, t, 1, true) then return false end end
    return true
end
local function inRect(mx, my, x, y, w, h) return mx >= x and mx <= x + w and my >= y and my <= y + h end
local function tw(s, size) return #tostring(s) * (size + Library.SizeDelta) * 0.54 end
local function copy(t) local c = {}; for k, v in pairs(t or {}) do c[k] = v end return c end
local function warnOnce(tag, msg)
    Library._warned = Library._warned or {}
    if not Library._warned[tag] then Library._warned[tag] = true; warn("[ZeroUI] " .. msg) end
end
local function setp(o, k, v)
    local ok, err = pcall(function() o[k] = v end)
    if not ok then warnOnce(k, "property '" .. tostring(k) .. "' not supported: " .. tostring(err)) end
    return ok
end
local function setTextSize(o, s)
    local m = Library._sizeMode
    if m == 1 then return pcall(function() o.FontSize = s end)
    elseif m == 2 then return pcall(function() o.Size = s end)
    elseif m == 3 then return pcall(function() o.Size = Vector2.new(s, s) end) end
    if pcall(function() o.FontSize = s end) then Library._sizeMode = 1
    elseif pcall(function() o.Size = s end) then Library._sizeMode = 2
    elseif pcall(function() o.Size = Vector2.new(s, s) end) then Library._sizeMode = 3 end
end
local function fmtNum(v, step)
    local dec = 0
    if step and step < 1 then dec = #(string.match(tostring(step), "%.(%d+)") or "") end
    if dec == 0 then return tostring(floor(v + .5)) end
    return string.format("%." .. dec .. "f", v)
end

local KEYMAP = {}
for c = 0x41, 0x5A do KEYMAP[string.char(c)] = c end
for c = 0x30, 0x39 do KEYMAP[string.char(c)] = c end
for i = 1, 24 do KEYMAP["F" .. i] = 0x70 + i - 1 end
for i = 0, 9 do KEYMAP["NUM" .. i] = 0x60 + i end
for k, v in pairs({ LSHIFT = 0xA0, RSHIFT = 0xA1, LCTRL = 0xA2, RCTRL = 0xA3, LALT = 0xA4, RALT = 0xA5,
    SPACE = 0x20, TAB = 0x09, INS = 0x2D, DEL = 0x2E, HOME = 0x24, END = 0x23, PGUP = 0x21, PGDN = 0x22,
    LEFT = 0x25, UP = 0x26, RIGHT = 0x27, DOWN = 0x28, CAPS = 0x14, MB3 = 0x04, MB4 = 0x05, MB5 = 0x06 }) do KEYMAP[k] = v end
local KEYORDER = {}
for k in pairs(KEYMAP) do KEYORDER[#KEYORDER + 1] = k end
table.sort(KEYORDER)

local function keyDown(name)
    if name == "MB2" then return ismouse2pressed and ismouse2pressed() or false end
    local vk = KEYMAP[name]
    return vk and iskeypressed(vk) or false
end


local TYPE = {}
for c = 0x41, 0x5A do TYPE[#TYPE + 1] = { c, string.char(c + 32), string.char(c) } end
local SHIFTNUM = { ")", "!", "@", "#", "$", "%", "^", "&", "*", "(" }
for c = 0x30, 0x39 do TYPE[#TYPE + 1] = { c, string.char(c), SHIFTNUM[c - 0x2F] } end
for c = 0x60, 0x69 do TYPE[#TYPE + 1] = { c, tostring(c - 0x60), tostring(c - 0x60) } end
for _, e in ipairs({ { 0x20, " ", " " }, { 0xBE, ".", ">" }, { 0xBC, ",", "<" }, { 0xBF, "/", "?" }, { 0xBD, "-", "_" },
    { 0xBB, "=", "+" }, { 0xBA, ";", ":" }, { 0xC0, "`", "~" }, { 0xDB, "[", "{" }, { 0xDD, "]", "}" }, { 0xDC, "\\", "|" },
    { 0xDE, "'", "\"" }, { 0x6E, ".", "." }, { 0x6D, "-", "-" } }) do TYPE[#TYPE + 1] = e end

local Holder = {}
Holder.__index = Holder

local function newHolder(win, z)
    return setmetatable({ win = win, parts = {}, x = 0, y = 0, shown = false, vis = false, zb = z or 0 }, Holder)
end

local function mkObj(kind, z)
    local o = Drawing.new(kind)
    Library._objs[#Library._objs + 1] = o
    setp(o, "ZIndex", z)
    o.Visible = false
    return o
end

function Holder:_add(p)
    p.row = self.curRow
    self.parts[#self.parts + 1] = p
    return p
end
function Holder:rect(x, y, w, h, role, z, color)
    local o = mkObj("Square", z + self.zb)
    setp(o, "Filled", true)
    return self:_add({ o = o, kind = "rect", x = x, y = y, w = w, h = h, role = role, color = color, fade = FADE[role] })
end
function Holder:text(x, y, s, size, role, z, opts)
    local o = mkObj("Text", z + self.zb)
    setp(o, "Text", s)
    opts = opts or {}
    local p = self:_add({ o = o, kind = "text", x = x, y = y, s = s, size = size, role = role,
                          cx = opts.center and x or nil, right = opts.right })
    if p.cx then
        if opts.center and setp(o, "Center", true) then p.native, p.x = true, p.cx
        else p.x = p.cx - tw(s, size) / 2 end
    end
    if opts.right then p.x = opts.right - tw(s, size) end
    return p
end
function Holder:circle(x, y, r, role, z, filled)
    local o = mkObj("Circle", z + self.zb)
    setp(o, "NumSides", 24); setp(o, "Thickness", 1); setp(o, "Filled", filled and true or false); setp(o, "Radius", r)
    return self:_add({ o = o, kind = "circle", x = x, y = y, r = r, role = role })
end
function Holder:line(x1, y1, x2, y2, role, z)
    local o = mkObj("Line", z + self.zb)
    setp(o, "Thickness", 1)
    return self:_add({ o = o, kind = "line", x = x1, y = y1, x2 = x2, y2 = y2, role = role })
end
function Holder:image(x, y, w, h, z, data)
    local o = mkObj("Image", z + self.zb)
    setp(o, "Data", data); setp(o, "Size", Vector2.new(w, h)); setp(o, "Rounding", w / 2)
    return self:_add({ o = o, kind = "image", x = x, y = y, w = w, h = h })
end
function Holder:setText(p, s)
    s = tostring(s)
    if p.s == s then return end
    p.s = s
    p.o.Text = s
    if p.right then p.x = p.right - tw(s, p.size) end
    if p.cx and not p.native then p.x = p.cx - tw(s, p.size) / 2 end
    if self.win then self.win._dirty = true end
end
function Holder:destroy()
    for _, p in ipairs(self.parts) do pcall(function() p.o:Remove() end) end
    self.parts = {}
    self.shown, self.vis = false, false
end

local function restyle(p, S)
    local o, L = p.o, Library
    if p.kind == "text" then
        setTextSize(o, floor((p.size + L.SizeDelta) * S + .5))
        if L.FontObj ~= nil then setp(o, "Font", L.FontObj) end
        setp(o, "Outline", L.TextOutline)
        if p.cx and not p.native then p.x = p.cx - tw(p.s, p.size) / 2 end
        if p.right then p.x = p.right - tw(p.s, p.size) end
    elseif p.kind == "circle" then
        setp(o, "Radius", p.r * S)
    elseif p.kind == "image" then
        setp(o, "Size", Vector2.new(p.w * S, p.h * S))
        setp(o, "Rounding", p.w / 2 * S)
    elseif p.fade then
        setp(o, "Transparency", L.Opacity)
    end
    p.sv = L._sv
end

function Holder:sync()
    local L = Library
    if not self.shown then
        if self.vis then
            for _, p in ipairs(self.parts) do if p.vis then p.o.Visible = false; p.vis = false end end
            self.vis = false
        end
        return
    end
    self.vis = true
    local ct, cb, sv = self.clipTop, self.clipBot, L._sv
    local win = self.win
    local S = (win and win.scale) or 1
    local ox, oy = 0, 0
    if win then ox, oy = win.x, win.y end
    for _, p in ipairs(self.parts) do
        local o, row = p.o, p.row
        local show = p.on ~= false
        local ry, dim = 0, false
        if row then
            if not row.vis or row.group.collapsed then show = false end
            ry, dim = row.y or 0, row.disabled
        end
        if show then
            if p.sv ~= sv then restyle(p, S) end
            local rl = p.role
            local col = p.color or L.C[(dim and DIM[rl]) or rl]
            if p.cc ~= col then o.Color = col; p.cc = col end
            local sx = self.group and self.win.cardW / self.group.cw or 1
            local ax, ay = self.x + p.x * sx, self.y + ry + p.y
            if p.kind == "rect" then
                local top, bot = ay, ay + p.h
                if ct then top = max(top, ct); bot = min(bot, cb) end
                if bot - top < 1 then show = false
                else
                    o.Position = Vector2.new(ox + (ax - ox) * S, oy + (top - oy) * S)
                    o.Size = Vector2.new(p.w * sx * S, (bot - top) * S)
                end
            elseif p.kind == "line" then
                local ay2 = self.y + ry + p.y2
                if ct and (min(ay, ay2) < ct or max(ay, ay2) > cb) then show = false end
                o.From = Vector2.new(ox + (ax - ox) * S, oy + (ay - oy) * S)
                o.To = Vector2.new(ox + (self.x + p.x2 * sx - ox) * S, oy + (ay2 - oy) * S)
            elseif p.kind == "circle" then
                if ct and (ay - p.r < ct or ay + p.r > cb) then show = false end
                o.Position = Vector2.new(ox + (ax - ox) * S, oy + (ay - oy) * S)
            else
                -- Keep each text anchor vertically centered as the global font size changes.
                if p.kind == "text" then ay = ay - L.SizeDelta / 2 end
                local h = (p.kind == "text") and (p.size + L.SizeDelta + 4) or (p.h or 0)
                if ct and (ay < ct or ay + h > cb) then show = false end
                if p.native then ay = ay + (p.size + L.SizeDelta) / 4 end
                -- Minecraft's pixel glyphs sit higher within their text area.
                if p.cx and L.FontName == "Minecraft" then ay = ay + 2 end
                o.Position = Vector2.new(ox + (ax - ox) * S, oy + (ay - oy) * S)
            end
        end
        if p.vis ~= show then o.Visible = show; p.vis = show end
    end
end

local Handle = {}
Handle.__index = Handle

function Handle:Get() return self.value end
function Handle:Set(v, silent)
    if self._coerce then v = self._coerce(self, v) end
    if v == nil then return self end
    if self._same and self._same(self.value, v) then return self end
    self.value = v
    self._apply(self, v)
    if not silent then self:_fire() end
    return self
end
function Handle:_fire()
    if self.callback then
        local ok, err = pcall(self.callback, self._cbv and self._cbv(self) or self.value, self)
        if not ok then warn("[ZeroUI] callback '" .. tostring(self.flag or self.text) .. "': " .. tostring(err)) end
    end
    for _, fn in ipairs(self.listeners) do pcall(fn, self._cbv and self._cbv(self) or self.value, self) end
    self.win:_changed(self)
end
function Handle:OnChanged(fn) self.listeners[#self.listeners + 1] = fn; return self end
function Handle:SetText(t)
    self.text = tostring(t)
    if self.labelPart then self.group.holder:setText(self.labelPart, self.text) end
    return self
end
function Handle:SetVisible(b)
    self.row.userHidden = not b
    self.win:_updateDeps(); self.win._dirty = true
    return self
end
function Handle:SetEnabled(b)
    self.row.forceDisabled = not b
    self.win:_updateDeps(); self.win._dirty = true
    return self
end
function Handle:Reset()
    if self.default ~= nil then self:Set(self.default) end
    return self
end

function Library:_closePopup()
    local p = self._popup
    if not p then return end
    self._popup = nil
    p.dead = true
    if self._focus and self._focus.pop == p then self._focus = nil end
    p.holder:destroy()
    if p.win then p.win._dirty = true end
end

local function popupBase(win, ax, ay, w, h)
    local vw, vh = win:_vp()
    ax = clamp(ax, 4, max(4, vw - w - 4))
    if ay + h > vh - 4 then ay = max(4, vh - h - 4) end
    local hd = newHolder(win, 100)
    hd.x, hd.y, hd.shown = ax, ay, true
    hd:rect(-1, -1, w + 2, h + 2, "line", 1)
    hd:rect(0, 0, w, h, "card", 2)
    return hd, ax, ay
end

function Library:_openDropdown(h, ax, ay, w)
    local win = h.win
    local vals = h.values
    local n = #vals
    local ITEM, MAXV, SEARCH_H = 22, 10, 30
    local searchable = n > 6
    local visN = min(n, MAXV)
    local top = searchable and SEARCH_H or 0
    local height = top + visN * ITEM + 4
    local oy = ay
    if oy + height > select(2, win:_vp()) - 4 then oy = ay - height - 28 end
    local hd, px, py = popupBase(win, ax, oy, w, height)
    local pop = { win = win, holder = hd, owner = h, x = px, y = py, w = w, h = height, offset = 0, query = "", caret = true }
    local list = vals

    local sTxt
    if searchable then
        hd:rect(6, 5, w - 12, 22, "line", 3)
        hd:rect(7, 6, w - 14, 20, "box", 4)
        sTxt = hd:text(13, 9, "", 13, "mute", 5)
    end
    local sbTrack = hd:rect(w - 6, top + 3, 3, visN * ITEM, "line", 4); sbTrack.on = false
    local sbThumb = hd:rect(w - 6, top + 3, 3, 20, "mute", 5); sbThumb.on = false
    local emptyTxt = hd:text(10, top + 5, "no matches", 13, "mute", 5); emptyTxt.on = false

    local slots = {}
    for i = 1, visN do
        local y = top + 2 + (i - 1) * ITEM
        local hov = hd:rect(2, y, w - 4, ITEM, "hover", 3); hov.on = false
        local mark = hd:rect(w - 16, y + 7, 8, 8, "accent", 4); mark.on = false
        local txt = hd:text(10, y + 3, "", 13, "sub", 5)
        slots[i] = { hov = hov, mark = mark, txt = txt }
    end
    local hoverIdx
    local function selected(v)
        if h.multi then return h.value[v] == true end
        return h.value == v
    end
    local function maxOffset() return max(0, #list - visN) end

    function pop.refilter()
        local q = string.lower(pop.query or "")
        if q == "" then list = vals
        else
            local pre, mid = {}, {}
            for _, v in ipairs(vals) do
                local l = string.lower(tostring(v))
                local at = string.find(l, q, 1, true)
                if at == 1 then pre[#pre + 1] = v elseif at then mid[#mid + 1] = v end
            end
            for _, v in ipairs(mid) do pre[#pre + 1] = v end
            list = pre
        end
        pop.offset = clamp(pop.offset, 0, maxOffset())
        hoverIdx = nil
    end

    function pop.update()
        if pop.dead then return end
        if sTxt then
            if pop.query == "" and not (Library._focus and Library._focus.pop == pop) then
                hd:setText(sTxt, "search..."); sTxt.role = "mute"
            else
                hd:setText(sTxt, pop.query .. (pop.caret and "|" or " ")); sTxt.role = "text"
            end
        end
        for i = 1, visN do
            local v = list[pop.offset + i]
            local s = slots[i]
            if v ~= nil then
                local str = tostring(v)
                local maxc = floor((w - 38) / (13 * 0.54))
                if #str > maxc then str = string.sub(str, 1, maxc - 1) .. "." end
                hd:setText(s.txt, str)
                s.txt.on = true
                s.txt.role = selected(v) and "accent" or ((hoverIdx == i) and "text" or "sub")
                s.mark.on = h.multi and selected(v)
                s.hov.on = hoverIdx == i
            else
                s.txt.on, s.mark.on, s.hov.on = false, false, false
            end
        end
        emptyTxt.on = #list == 0
        local mo = maxOffset()
        if mo > 0 then
            local trackH = visN * ITEM
            local thumbH = max(18, floor(trackH * visN / #list))
            sbTrack.on, sbThumb.on = true, true
            sbThumb.h = thumbH
            sbThumb.y = top + 3 + floor((trackH - thumbH) * (pop.offset / mo))
        else
            sbTrack.on, sbThumb.on = false, false
        end
        hd:sync()
    end

    function pop.idxAt(mx, my)
        if not inRect(mx, my, px, py + top, w, height - top) then return nil end
        local i = floor((my - py - top - 2) / ITEM) + 1
        if i >= 1 and i <= visN and list[pop.offset + i] ~= nil then return i end
    end
    function pop.hover(mx, my)
        local i = pop.idxAt(mx, my)
        if i ~= hoverIdx then hoverIdx = i; pop.update() end
    end

    local function pick(v)
        if h.multi then
            local nv = copy(h.value)
            if nv[v] then nv[v] = nil else nv[v] = true end
            h:Set(nv)
            pop.update()
        else
            h:Set(v)
            Library:_closePopup()
        end
    end

    local function focusSearch()
        if not searchable then return end
        Library:_focusInput({
            pop = pop, win = win, buf = pop.query, max = 24,
            change = function(q)
                pop.query = q
                pop.offset = 0
                pop.refilter()
                pop.update()
            end,
            repaint = function(c) pop.caret = c and true or false; pop.update() end,
            leave = function(vk)
                if vk == 0x0D then
                    local v = (hoverIdx and list[pop.offset + hoverIdx]) or list[1]
                    if v ~= nil then pick(v) end
                    return h.multi == true
                end
                Library:_closePopup()
            end,
        })
    end

    function pop.press(mx, my)
        if not inRect(mx, my, px, py, w, height) then return false end
        if searchable and my < py + top then
            if not (Library._focus and Library._focus.pop == pop) then focusSearch() end
            return true
        end
        if maxOffset() > 0 and mx >= px + w - 12 then
            local trackH = visN * ITEM
            local function seek(y)
                local f = clamp((y - (py + top + 3)) / trackH, 0, 1)
                pop.offset = floor(f * maxOffset() + .5)
                pop.update()
            end
            Library._drag = { win = win, fn = function(_, y, phase) if phase ~= "release" then seek(y) end end }
            seek(my)
            return true
        end
        local i = pop.idxAt(mx, my)
        if i then pick(list[pop.offset + i]) end
        return true
    end

    function pop.scroll(dir)
        if maxOffset() <= 0 then return end
        pop.offset = clamp(pop.offset + dir * 3, 0, maxOffset())
        pop.update()
    end

    self._popup = pop
    pop.refilter()
    pop.update()
    focusSearch()
end

function Library:_openColor(h, ax, ay)
    local win = h.win
    local W, H = 210, 134
    local hd, px, py = popupBase(win, ax, ay, W, H)
    local pop = { win = win, holder = hd, owner = h, x = px, y = py, w = W, h = H }
    local HS, SS = 38, 19
    local hue, sat, val = h.hsv[1], h.hsv[2], h.hsv[3]
    local hueSeg, satSeg, valSeg = {}, {}, {}
    for i = 1, HS do hueSeg[i] = hd:rect(10 + (i - 1) * 5, 10, 5, 14, nil, 3, C3(hsv2rgb((i - .5) / HS, 1, 1))) end
    for i = 1, SS do satSeg[i] = hd:rect(10 + (i - 1) * 10, 40, 10, 14, nil, 3, C3({ 0, 0, 0 })) end
    for i = 1, SS do valSeg[i] = hd:rect(10 + (i - 1) * 10, 70, 10, 14, nil, 3, C3({ 0, 0, 0 })) end
    local hm = hd:rect(10, 8, 2, 18, "text", 5)
    local sm = hd:rect(10, 38, 2, 18, "text", 5)
    local vm = hd:rect(10, 68, 2, 18, "text", 5)
    hd:text(10, 27, "hue", 10, "mute", 4); hd:text(10, 57, "saturation", 10, "mute", 4); hd:text(10, 87, "value", 10, "mute", 4)
    local prevBox = hd:rect(10, 104, 44, 22, nil, 4, C3({ 255, 255, 255 }))
    hd:rect(9, 103, 46, 24, "line", 3)
    local hexTxt = hd:text(62, 108, "", 13, "text", 4)

    local function repaint()
        for i = 1, SS do
            satSeg[i].color = C3(hsv2rgb(hue, (i - 1) / (SS - 1), 1))
            valSeg[i].color = C3(hsv2rgb(hue, sat, (i - 1) / (SS - 1)))
            satSeg[i].cc, valSeg[i].cc = nil, nil
        end
        local rgb = hsv2rgb(hue, sat, val)
        prevBox.color = C3(rgb); prevBox.cc = nil
        hm.x = 10 + hue * 188
        sm.x = 10 + sat * 188
        vm.x = 10 + val * 188
        hd:setText(hexTxt, rgb2hex(rgb))
        hd:sync()
    end
    local function commit()
        h:SetHSV(hue, sat, val)
    end
    local active
    local function drag(mx)
        local f = clamp((mx - (px + 10)) / 190, 0, 1)
        if active == "hue" then hue = min(f, .9999) elseif active == "sat" then sat = f elseif active == "val" then val = f end
        repaint(); commit()
    end
    function pop.press(mx, my)
        if not inRect(mx, my, px, py, W, H) then return false end
        for key, by in pairs({ hue = 10, sat = 40, val = 70 }) do
            if my >= py + by - 4 and my <= py + by + 18 and mx >= px + 6 and mx <= px + 204 then
                active = key
                Library._drag = { fn = function(x, _, phase) if phase ~= "release" then drag(x) end end, win = win }
                drag(mx)
                return true
            end
        end
        return true
    end
    function pop.hover() end
    function pop.scroll() end
    function pop.update() hd:sync() end
    self._popup = pop
    repaint()
end

function Library:_viewport()
    local vw, vh = 1920, 1080
    pcall(function()
        local v = game.Workspace.CurrentCamera.ViewportSize
        if v.X > 0 then vw, vh = v.X, v.Y end
    end)
    return vw, vh
end

function Library:Notify(a, dur)
    local o = type(a) == "table" and a or { text = tostring(a), duration = dur }
    local text = tostring(o.text or "")
    local title = o.title and tostring(o.title) or nil
    local life = o.duration or dur or 3
    if o.key then
        for _, t in ipairs(self._toasts) do
            if t.key == o.key then
                t.dead = now(); t.expire = now() + life
                t.hd.parts[#t.hd.parts].s = nil
                t.hd:setText(t.txt, text)
                return
            end
        end
    end
    local w = clamp(max(tw(text, 13), title and tw(title, 13) or 0) + 28, 160, 340)
    local h = title and 46 or 30
    local hd = newHolder(nil, 200)
    hd:rect(-1, -1, w + 2, h + 2, "line", 1)
    hd:rect(0, 0, w, h, "card", 2)
    hd:rect(0, 0, 3, h, "accent", 3)
    local tt = title and hd:text(12, 5, title, 13, "accent", 4)
    local txt = hd:text(12, title and 24 or 8, text, 13, "text", 4)
    hd.w, hd.h = w, h
    hd.shown = true
    self._toasts[#self._toasts + 1] = { hd = hd, txt = txt, key = o.key, expire = now() + life, w = w, h = h }
    self._toastDirty = true
end

function Library:_stepToasts(t)
    local vw = self:_viewport()
    local y, any = 20, false
    for i = #self._toasts, 1, -1 do
        local ts = self._toasts[i]
        if t >= ts.expire then
            ts.hd:destroy(); table.remove(self._toasts, i); any = true
        end
    end
    if #self._toasts > 0 and (any or self._toastDirty) then
        for _, ts in ipairs(self._toasts) do
            ts.hd.x, ts.hd.y = vw - ts.w - 16, y
            ts.hd:sync()
            y = y + ts.h + 8
        end
        self._toastDirty = false
    end
end

function Library:_overlays()
    return { { key = "wm", hd = self._wm }, { key = "kl", hd = self._kl } }
end
function Library:_pressOverlay(mx, my)
    for _, ov in ipairs(self:_overlays()) do
        local hd = ov.hd
        if hd and hd.shown and hd.bg2 then
            if inRect(mx, my, hd.x, hd.y, hd.bg2.w, hd.bg2.h) then
                local dx, dy = mx - hd.x, my - hd.y
                self:_blur()
                self:_closePopup()
                self._drag = { fn = function(x, y, phase)
                    if phase ~= "drag" then return end
                    local vw, vh = self:_viewport()
                    hd.x = clamp(x - dx, 0, max(0, vw - hd.bg2.w))
                    hd.y = clamp(y - dy, 0, max(0, vh - hd.bg2.h))
                    self["_" .. ov.key .. "Pos"] = { x = hd.x, y = hd.y }
                    hd:sync()
                end }
                return true
            end
        end
    end
    return false
end

function Library:SetWatermark(text)
    self._wmText = tostring(text or "")
    self:_ensureWM()
end
function Library:SetWatermarkVisible(b)
    self._wmVisible = b and true or false
    self:_ensureWM()
end
function Library:_ensureWM()
    if self._wmVisible == nil then self._wmVisible = true end
    if not self._wm then
        local hd = newHolder(nil, 190)
        hd.x, hd.y = 12, 12
        if self._wmPos then hd.x, hd.y = self._wmPos.x, self._wmPos.y end
        hd.bg1 = hd:rect(-1, -1, 202, 26, "line", 1)
        hd.bg2 = hd:rect(0, 0, 200, 24, "card", 2)
        hd:rect(0, 0, 200, 2, "accent", 3)
        hd.txt = hd:text(8, 5, "", 13, "text", 4)
        self._wm = hd
    end
    self._wm.shown = self._wmVisible and not self._dead
    self._wmNext = 0
    if not self._wm.shown then self._wm:sync() end
end
function Library:_stepWM(t)
    local hd = self._wm
    if not hd or not hd.shown or t < (self._wmNext or 0) then return end
    self._wmNext = t + 0.5
    local parts = { self._wmText ~= "" and self._wmText or "zero ui" }
    local ok, ping = pcall(function() return GetPingValue() end)
    if ok and type(ping) == "number" then parts[#parts + 1] = floor(ping) .. "ms" end
    local ok2, tm = pcall(function() return os.date("%H:%M:%S") end)
    if ok2 and tm then parts[#parts + 1] = tm end
    local s = table.concat(parts, "  |  ")
    hd:setText(hd.txt, s)
    local w = tw(s, 13) + 16
    hd.bg1.w, hd.bg2.w = w + 2, w
    hd.parts[3].w = w
    hd:sync()
end

function Library:SetKeybindList(b)
    self._klVisible = b and true or false
    if not self._kl then
        local hd = newHolder(nil, 190)
        hd.x, hd.y = 12, 120
        if self._klPos then hd.x, hd.y = self._klPos.x, self._klPos.y end
        hd.bg1 = hd:rect(-1, -1, 162, 26, "line", 1)
        hd.bg2 = hd:rect(0, 0, 160, 24, "card", 2)
        hd:rect(0, 0, 160, 2, "accent", 3)
        hd:text(8, 5, "keybinds", 13, "accent", 4)
        hd.lines = {}
        for i = 1, 14 do hd.lines[i] = hd:text(8, 8 + i * 17, "", 12, "sub", 4); hd.lines[i].on = false end
        self._kl = hd
    end
    self._kl.shown = self._klVisible and not self._dead
    self._klNext = 0
    if not self._kl.shown then self._kl:sync() end
end
function Library:_stepKL(t)
    local hd = self._kl
    if not hd or not hd.shown or t < (self._klNext or 0) then return end
    self._klNext = t + 0.2
    local n = 0
    for _, win in ipairs(self.Windows) do
        for _, h in ipairs(win.flagOrder) do
            if h.kind == "keybind" and h.key and h.list ~= false and n < 14 then
                n = n + 1
                local ln = hd.lines[n]
                local name = h.bindName or h.text or h.flag or "bind"
                hd:setText(ln, "[" .. h.key .. "] " .. name)
                ln.on = true
                ln.role = h.state and "accent" or "mute"
            end
        end
    end
    for i = n + 1, 14 do hd.lines[i].on = false end
    local hh = 30 + n * 17
    hd.bg1.h, hd.bg2.h = hh + 2, hh
    hd:sync()
end

function Library:SetTheme(name)
    local p = PRESETS[name] or (type(name) == "string" and self.CustomThemes[name]) or nil
    if type(name) == "table" then p = name end
    if not p then return self end
    for _, k in ipairs(ROLE_LIST) do
        local c = toRGB(p[k])
        if c then self.Roles[k] = c end
    end
    if type(name) == "string" then self.PresetName = name end
    self:_derive()
    if self._onTheme then pcall(self._onTheme) end
    return self
end
function Library:SetThemeColor(role, color)
    local c = toRGB(color)
    if c and self.Roles[role] then self.Roles[role] = c; self:_derive() end
    return self
end
function Library:SetFont(name, size)
    if name and Drawing.Fonts and Drawing.Fonts[name] ~= nil then
        self.FontName, self.FontObj = name, Drawing.Fonts[name]
    end
    if size then self.TextSize = size; self.SizeDelta = size - 13 end
    self._sv = self._sv + 1
    for _, w in ipairs(self.Windows) do w._dirty = true end
    return self
end
function Library:SetOpacity(a)
    self.Opacity = clamp(a, .3, 1)
    self._sv = self._sv + 1
    return self
end
function Library:SetTextOutline(b)
    self.TextOutline = b and true or false
    self._sv = self._sv + 1
    return self
end
function Library:OnUnload(fn) self._unloadFns[#self._unloadFns + 1] = fn end

function Library:FontNames()
    local t = {}
    pcall(function() for k in pairs(Drawing.Fonts) do t[#t + 1] = k end end)
    table.sort(t)
    return t
end

local Window, Tab, Group = {}, {}, {}
Window.__index, Tab.__index, Group.__index = Window, Tab, Group

local SW = 165
local TOP = 64
local CLIP_T, CLIP_B = 56, 8

function Library:CreateWindow(o)
    o = o or {}
    local id = tostring(o.id or o.title or "zero_hub")
    for i = #self.Windows, 1, -1 do
        if self.Windows[i].id == id then self.Windows[i]:Destroy() end
    end
    local size = o.size or { 822, 640 }
    local vw, vh = self:_viewport()
    local sc = o.scale
    if sc == nil and o.autoScale ~= false then sc = min(vw / 1920, vh / 1080) end
    local fit = min(3, max(0.5, min(vw / size[1], vh / size[2])))
    sc = clamp(floor((sc or 1) * 20 + .5) / 20, 0.5, fit)
    local win = setmetatable({
        id = id, title = o.title or "zero hub", subtitle = o.subtitle or "",
        W = size[1], H = size[2], baseW = size[1], baseH = size[2], columns = clamp(o.columns or 2, 1, 3),
        scale = sc, defaultScale = sc,
        toggleKey = o.toggleKey or "RSHIFT", configFile = o.config, folder = o.folder,
        visible = o.visible ~= false, onUnload = o.onUnload,
        captureInput = o.captureInput,
        sections = {}, tabs = {}, flags = {}, flagOrder = {}, query = "", scroll = 0,
        _dirty = true, _pendingLoad = (o.autoload ~= false) and (o.config ~= nil or o.folder ~= nil),
        collapsedGroups = {}, _prevKey = false,
    }, Window)

    win.x = o.x or max(0, floor((vw - win.W * sc) / 2))
    win.y = o.y or max(0, floor((vh - win.H * sc) / 2))
    win.cardGap = 14
    win.contentX = SW + 14
    win.cardW = floor((win.W - win.contentX - 18 - (win.columns - 1) * win.cardGap) / win.columns)

    local W, H = win.W, win.H
    local ch = newHolder(win, 0)
    win.chrome = ch
    ch:rect(0, 0, W, H, "line", 0)
    ch:rect(1, 1, W - 2, H - 2, "win", 1)
    ch:rect(1, 1, SW, H - 2, "side", 2)
    ch:rect(SW + 1, 1, 1, H - 2, "line", 2)
    win.titleP = ch:text(16, 16, win.title, 17, "text", 6)
    win.subP = ch:text(16, 40, win.subtitle, 12, "mute", 6)
    win.crumbSec = ch:text(179, 17, "", 15, "accent", 6)
    win.crumbSep = ch:text(240, 17, ">", 15, "mute", 6)
    win.crumbPage = ch:text(256, 17, "", 15, "text", 6)
    win.searchBorder = ch:rect(W - 131, 10, 115, 30, "line", 3)
    ch:rect(W - 130, 11, 113, 28, "box", 4)
    ch:circle(W - 112, 24, 5, "mute", 5, false)
    ch:line(W - 108, 28, W - 104, 32, "mute", 5)
    win.searchTxt = ch:text(W - 98, 17, "search...", 13, "mute", 5)
    win.noResults = ch:text(win.contentX, TOP + 8, "no results.", 13, "mute", 6); win.noResults.on = false
    win.sbTrack = ch:rect(W - 12, TOP, 5, 100, "box", 4); win.sbTrack.on = false
    win.sbThumb = ch:rect(W - 12, TOP, 5, 30, "mute", 5); win.sbThumb.on = false
    win.grip = {}
    for i = 1, 3 do
        local d = i * 4
        win.grip[i] = ch:line(W - 5 - d, H - 5, W - 5, H - 5 - d, "mute", 9)
    end
    if o.user ~= false then
        ch:rect(14, H - 62, SW - 28, 1, "line", 5)
        ch:circle(34, H - 32, 15, "box", 5, true)
        local uname = "player"
        pcall(function() uname = lp.Name end)
        win.uname = uname
        win.unameP = ch:text(60, H - 40, string.sub(uname, 1, 2) .. string.rep("*", 9), 13, "text", 6)
    end

    self.Windows[#self.Windows + 1] = win
    self:_ensureLoop()
    if o.user ~= false and o.avatar ~= false then win:_loadAvatar() end
    return win
end

function Window:_loadAvatar()
    task.spawn(function()
        local ok, err = pcall(function()
            local id
            pcall(function() id = lp.UserId end)
            if not id or id == 0 then
                local body = HttpService:JSONEncode({ usernames = { self.uname }, excludeBannedUsers = true })
                id = HttpService:JSONDecode(game:HttpPost("https://users.roblox.com/v1/usernames/users", body, "application/json")).data[1].id
            end
            assert(id, "no user id")
            local url
            for _ = 1, 6 do
                local d = HttpService:JSONDecode(game:HttpGet("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
                    .. tostring(id) .. "&size=48x48&format=Png&isCircular=true")).data
                d = d and d[1]
                if d and d.state == "Completed" and d.imageUrl then url = d.imageUrl break end
                wait(0.5)
            end
            assert(url, "thumbnail not ready")
            local bin = game:HttpGet(url)
            if self._dead then return end
            self.chrome:image(19, self.H - 47, 30, 30, 7, bin)
            self._dirty = true
        end)
        if not ok then warnOnce("avatar", "avatar: " .. tostring(err)) end
    end)
end

function Window:_section(name)
    name = name or "general"
    for _, s in ipairs(self.sections) do if s.name == name then return s end end
    local s = { name = name, tabs = {}, collapsed = false }
    local hd = newHolder(self, 0)
    hd:text(16, 4, name, 12, "mute", 6)
    s.chevDown = { hd:line(SW - 26, 5, SW - 22, 9, "mute", 6), hd:line(SW - 22, 9, SW - 18, 5, "mute", 6) }
    s.chevRight = { hd:line(SW - 24, 3, SW - 20, 7, "mute", 6), hd:line(SW - 20, 7, SW - 24, 11, "mute", 6) }
    for _, p in ipairs(s.chevRight) do p.on = false end
    s.h = hd
    self.sections[#self.sections + 1] = s
    return s
end

function Window:AddSection(name)
    self:_section(name)
    self._dirty = true
    return self
end

function Window:AddTab(name, section)
    name = tostring(name)
    local sec = self:_section(section)
    local tab = setmetatable({ win = self, name = name, section = sec, groups = {}, nextCol = 1 }, Tab)
    local it = newHolder(self, 0)
    tab.hover = it:rect(8, 0, SW - 16, 32, "hover", 4); tab.hover.on = false
    tab.act   = it:rect(8, 0, SW - 16, 32, "active", 4); tab.act.on = false
    tab.bar   = it:rect(2, 4, 3, 24, "accent", 5); tab.bar.on = false
    tab.icon  = it:circle(24, 16, 6, "mute", 6, false)
    it:circle(24, 16, 1.5, "mute", 6, true)
    tab.lbl   = it:text(42, 8, name, 14, "sub", 6)
    tab.item = it
    sec.tabs[#sec.tabs + 1] = tab
    self.tabs[#self.tabs + 1] = tab
    if not self.active then self.active = tab end
    self._dirty = true
    return tab
end

function Window:SelectTab(t)
    if type(t) == "string" then
        for _, tab in ipairs(self.tabs) do if tab.name == t then t = tab break end end
    end
    if type(t) ~= "table" then return self end
    Library:_closePopup()
    self.active, self.query, self.scroll = t, "", 0
    self._dirty = true
    if self.configFile then self._saveAt = now() + .75 end
    return self
end
function Tab:Select() self.win:SelectTab(self) return self end

function Tab:AddGroup(title, col, opts)
    opts = opts or {}
    local win = self.win
    if col == "left" or col == nil then col = (col == nil) and self.nextCol or 1 elseif col == "right" then col = 2 end
    col = clamp(col, 1, win.columns)
    self.nextCol = (col % win.columns) + 1
    local g = setmetatable({ tab = self, win = win, title = tostring(title), col = col, rows = {}, cw = win.cardW,
        collapsed = opts.collapsed == true }, Group)
    local hd = newHolder(win, 0)
    g.holder = hd
    hd.group = g
    g.bg = hd:rect(0, 0, g.cw, 100, "card", 3)
    hd:circle(24, 18, 7, "accent", 5, false)
    hd:circle(24, 18, 2, "accent", 5, true)
    hd:text(44, 9, g.title, 15, "text", 6)
    g.tag = hd:text(g.cw - 120, 11, "", 12, "mute", 6); g.tag.on = false
    local cx, cy = g.cw - 22, 18
    g.chevDown  = { hd:line(cx - 5, cy - 2, cx, cy + 3, "mute", 6), hd:line(cx, cy + 3, cx + 5, cy - 2, "mute", 6) }
    g.chevRight = { hd:line(cx - 2, cy - 5, cx + 3, cy, "mute", 6), hd:line(cx + 3, cy, cx - 2, cy + 5, "mute", 6) }
    self.groups[#self.groups + 1] = g
    win._dirty = true
    return g
end
function Tab:AddLeftGroup(t, o) return self:AddGroup(t, 1, o) end
function Tab:AddRightGroup(t, o) return self:AddGroup(t, 2, o) end
function Group:SetCollapsed(b) self.collapsed = b and true or false; self.win._dirty = true; return self end
function Group:Toggle() return self:SetCollapsed(not self.collapsed) end
function Group:SetTitle(t) self.title = tostring(t); return self end

function Window:GetValue(flag)
    local h = self.flags[flag]
    return h and h:Get() or nil
end
function Window:SetValue(flag, v, silent)
    local h = self.flags[flag]
    if h then h:Set(v, silent) end
    return self
end
Window.Flags = nil

function Window:_changed(h)
    self._dirty = true
    self:_updateDeps()
    if self.configFile and not self._loading then self._saveAt = now() + .75 end
end

function Window:_updateDeps()
    for _, tab in ipairs(self.tabs) do
        for _, g in ipairs(tab.groups) do
            for _, row in ipairs(g.rows) do
                local ok = true
                local d = row.dep
                if d ~= nil then
                    local fn = false
                    if type(d) == "function" then
                        local s, r = pcall(d); ok = s and r and true or false
                    elseif type(d) == "table" and d.kind then
                        ok = d.value and true or false
                    elseif type(d) == "table" and d[1] then
                        ok = d[1].value == d[2]
                    end
                end
                row.depHidden = (not ok) and row.hideDisabled or false
                row.disabled = (not ok) or row.forceDisabled or false
                row.userHiddenEff = row.userHidden or row.depHidden
            end
        end
    end
end

function Group:_row(h, kw, o)
    local row = { group = self, h = h, y = 0, vis = true, hits = {}, kw = string.lower(kw or ""),
                  userHidden = false, dep = o and o.depends, hideDisabled = o and o.hideDisabled }
    self.rows[#self.rows + 1] = row
    self.holder.curRow = row
    return row
end
function Group:_endRow() self.holder.curRow = nil end

local function descOf(o) return o.desc or o.tooltip end
local function descLines(g, o)
    local d = descOf(o)
    if type(d) == "table" then d = d.text end
    return wrapText(d, floor((g.cw - 28) / (12 * 0.54)))
end
local function addDesc(g, lines, y)
    for i, l in ipairs(lines) do g.holder:text(14, y + (i - 1) * 14, l, 12, "mute", 6) end
end

local function newHandle(g, row, kind, o)
    local h = setmetatable({ win = g.win, group = g, row = row, kind = kind, flag = o.flag, text = o.text,
        listeners = {}, callback = o.callback, save = o.save ~= false, default = o.default }, Handle)
    row.handle = h
    if o.flag then
        g.win.flags[o.flag] = h
        Library.Flags[o.flag] = h
        g.win.flagOrder[#g.win.flagOrder + 1] = h
    else
        g.win.flagOrder[#g.win.flagOrder + 1] = h
        h.save = false
    end
    return h
end

local function bw_(s, size) return #tostring(s) * (size + Library.SizeDelta) * 0.45 end
local function badgeOf(g, o, x, y)
    local b = o.badge
    if not b then return 0 end
    local txt, role = b, "accent"
    if type(b) == "table" then txt = b.text or "!" else
        if b == "!" then txt, role = "[!]", "accent" elseif b == "?" then txt = "[?]" elseif b == "p" then txt = "[p]" end
    end
    g.holder:text(x, y, txt, 12, role, 6)
    return tw(txt, 12) + 4
end

local function inlineKeybind(h, o)
    local g, row = h.group, h.row
    g.holder.curRow = row
    local right = h._inlineRight or (g.cw - 14)
    local w = 46
    local x = right - w
    local box = g.holder:rect(x, 3, w, 18, "line", 4)
    local fill = g.holder:rect(x + 1, 4, w - 2, 16, "box", 5)
    local lab = g.holder:text(x + w / 2, 8, "", 12, "sub", 6, { center = true })
    g.holder.curRow = nil
    h._inlineRight = x - 6
    h._inlineLeft = x
    local kb = Library:_makeKeybind(g, row, o, { box = box, fill = fill, lab = lab, x = x, y = 3, w = w, h = 18 }, h)
    table.insert(row.hits, 1, kb._hit)
    return kb
end

local function inlineColor(h, o)
    local g, row = h.group, h.row
    g.holder.curRow = row
    local right = h._inlineRight or (g.cw - 14)
    local w = 28
    local x = right - w
    local box = g.holder:rect(x, 4, w, 16, "line", 4)
    local sw = g.holder:rect(x + 1, 5, w - 2, 14, nil, 5, C3({ 255, 255, 255 }))
    g.holder.curRow = nil
    h._inlineRight = x - 6
    h._inlineLeft = x
    local c = Library:_makeColor(g, row, o, sw, { x = x, y = 4, w = w, h = 16 })
    table.insert(row.hits, 1, c._hit)
    return c
end

function Group:AddToggle(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = (#lines > 0) and (28 + #lines * 14 + 10) or 32
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    hd:rect(14, 1, 20, 20, "line", 4)
    hd:rect(15, 2, 18, 18, "box", 5)
    local mark = hd:rect(19, 6, 10, 10, "accent", 6)
    local lab = hd:text(44, 2, tostring(o.text or ""), 14, "text", 6)
    badgeOf(g, o, 44 + bw_(o.text or "", 14) + 2, 4)
    addDesc(g, lines, 28)
    g:_endRow()
    local h = newHandle(g, row, "toggle", o)
    h.labelPart = lab
    h.value = o.default == true
    mark.on = h.value
    h._coerce = function(_, v) return v and true or false end
    h._same = function(a, b) return a == b end
    h._apply = function(self, v) mark.on = v; self.win._dirty = true end
    h._hit = { x = 0, y = 0, w = g.cw, h = 24, fn = function(mx, my, phase)
        if phase ~= "press" then return end
        local left = h._inlineLeft
        if left then
            local ax = hd.x
            if mx >= ax + left - 4 then return end
        end
        h:Set(not h.value)
    end }
    row.hits[1] = h._hit
    h.AddKeybind = function(self, ko) return inlineKeybind(self, ko or {}) end
    h.AddColor = function(self, co) return inlineColor(self, co or {}) end
    return h
end

function Group:AddSlider(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = 46 + #lines * 14 + ((#lines > 0) and 8 or 4)
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local tracks = g.cw - 28
    local lab = hd:text(14, 1, tostring(o.text or ""), 14, "text", 6)
    badgeOf(g, o, 14 + bw_(o.text or "", 14) + 2, 3)
    local valP = hd:text(0, 1, "", 14, "mute", 6, { right = g.cw - 14 })
    hd:rect(14, 26, tracks, 6, "box", 4)
    local fill = hd:rect(14, 26, 10, 6, "accent", 5)
    local knob = hd:circle(14, 29, 7, "text", 7, true)
    addDesc(g, lines, 42)
    g:_endRow()
    local mn, mx, step = o.min or 0, o.max or 100, o.step or 1
    local suffix = o.suffix or ""
    local h = newHandle(g, row, "slider", o)
    h.labelPart = lab
    h.value = clamp(o.default or mn, mn, mx)
    h._coerce = function(_, v)
        v = tonumber(v)
        if not v then return nil end
        v = clamp(v, mn, mx)
        return mn + floor((v - mn) / step + .5) * step
    end
    h._same = function(a, b) return a == b end
    h._apply = function(self, v)
        local f = (mx > mn) and clamp((v - mn) / (mx - mn), 0, 1) or 0
        fill.w = max(1, tracks * f)
        knob.x = 14 + tracks * f
        hd:setText(valP, fmtNum(v, step) .. suffix)
        self.win._dirty = true
    end
    h:_apply(h.value)
    local function setFromX(mxp)
        local f = clamp((mxp - (hd.x + 14)) / tracks, 0, 1)
        h:Set(mn + f * (mx - mn))
    end
    h._hit = { x = 8, y = 18, w = g.cw - 16, h = 24, drag = true, fn = function(mxp, _, phase)
        if phase == "release" then return end
        setFromX(mxp)
    end }
    row.hits[1] = h._hit
    local function showTyping(buf, caret)
        if buf == nil then
            valP.role = "mute"
            hd:setText(valP, fmtNum(h.value, step) .. suffix)
        else
            valP.role = "accent"
            hd:setText(valP, buf .. (caret and "|" or " "))
        end
        h.win._dirty = true
    end
    h._numHit = { x = g.cw - 14 - 96, y = 0, w = 96, h = 17, fn = function(_, _, phase)
        if phase ~= "press" then return end
        local fcs
        fcs = {
            h = h, buf = "", max = 10, numeric = true, win = g.win,
            change = function(b) showTyping(b, true) end,
            repaint = function(caret) if Library._focus == fcs then showTyping(fcs.buf, caret) end end,
            leave = function(vk) if vk == 0x1B then fcs.cancel = true end end,   -- esc = cancel
            commit = function(b)
                local n = (not fcs.cancel) and tonumber(b) or nil
                if n then h:Set(n) end
                showTyping(nil)
            end,
        }
        Library:_focusInput(fcs)
        showTyping("", true)
    end }
    row.hits[2] = h._numHit
    return h
end

function Group:AddDropdown(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = 56 + #lines * 14 + ((#lines > 0) and 6 or 0)
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local lab = hd:text(14, 1, tostring(o.text or ""), 14, "text", 6)
    badgeOf(g, o, 14 + bw_(o.text or "", 14) + 2, 3)
    local bw = g.cw - 28
    hd:rect(14, 22, bw, 26, "line", 4)
    hd:rect(15, 23, bw - 2, 24, "box", 5)
    local valP = hd:text(22, 28.5, "", 13, "text", 6)
    local cx = g.cw - 28
    local cd = { hd:line(cx - 4, 32, cx, 36, "mute", 6), hd:line(cx, 36, cx + 4, 32, "mute", 6) }
    addDesc(g, lines, 54)
    g:_endRow()
    local h = newHandle(g, row, "dropdown", o)
    h.labelPart = lab
    h.values = copy(o.values or {})
    h.multi = o.multi == true
    local function show(self)
        local s
        if self.multi then
            local t = {}
            for _, v in ipairs(self.values) do if self.value[v] then t[#t + 1] = tostring(v) end end
            s = (#t > 0) and table.concat(t, ", ") or "none"
        else s = tostring(self.value == nil and "none" or self.value) end
        local maxc = floor((bw - 40) / (13 * 0.54))
        if #s > maxc then s = string.sub(s, 1, maxc - 1) .. "." end
        hd:setText(valP, s)
    end
    if h.multi then
        h.value = {}
        local d = o.default
        if type(d) == "table" then
            for k, v in pairs(d) do if type(k) == "number" then h.value[v] = true elseif v then h.value[k] = true end end
        end
        h._coerce = function(_, v)
            if type(v) ~= "table" then return nil end
            local m = {}
            for k, x in pairs(v) do if type(k) == "number" then m[x] = true elseif x then m[k] = true end end
            return m
        end
        h._ser = function(self) local t = {}; for _, v in ipairs(self.values) do if self.value[v] then t[#t + 1] = v end end return t end
    else
        h.value = o.default
        if h.value == nil and o.allowNone ~= true then h.value = h.values[1] end
        h._coerce = function(_, v) return v end
        h._same = function(a, b) return a == b end
    end
    h._apply = function(self) show(self); self.win._dirty = true end
    show(h)
    h.SetValues = function(self, vals)
        self.values = copy(vals)
        if not self.multi and self.value ~= nil then
            local found = false
            for _, v in ipairs(self.values) do if v == self.value then found = true end end
            if not found then self:Set(self.values[1]) end
        end
        show(self)
        return self
    end
    h._hit = { x = 14, y = 22, w = bw, h = 26, fn = function(mxp, myp, phase)
        if phase ~= "press" then return end
        local t = now()
        if Library._closedOwner == h and t - (Library._closedAt or 0) < 0.25 then return end
        if #h.values == 0 then return end
        Library:_closePopup()
        local sx = g.win.cardW / g.cw
        Library:_openDropdown(h, hd.x + 14 * sx, hd.y + row.y + 50, bw * sx)
    end }
    row.hits[1] = h._hit
    return h
end

function Library:_makeColor(g, row, o, swatch, rect)
    local h = setmetatable({ win = g.win, group = g, row = row, kind = "color", flag = o.flag, text = o.text,
        listeners = {}, callback = o.callback, save = o.save ~= false, default = o.default }, Handle)
    if o.flag then g.win.flags[o.flag] = h; Library.Flags[o.flag] = h; g.win.flagOrder[#g.win.flagOrder + 1] = h
    else h.save = false end
    local rgb = toRGB(o.default) or { 255, 255, 255 }
    local hh, ss, vv = rgb2hsv(rgb)
    h.hsv = { hh, ss, vv }
    h.rgb = rgb
    h.value = C3(rgb)
    h._coerce = function(_, v) local c = toRGB(v); if not c then return nil end return c end
    h._same = nil
    h._apply = function(self, c)
        self.rgb = c
        local a, b, d = rgb2hsv(c)
        self.hsv = { a, b, d }
        self.value = C3(c)
        swatch.color = self.value; swatch.cc = nil
        self.win._dirty = true
    end
    h:_apply(rgb)
    h._ser = function(self) return rgb2hex(self.rgb) end
    h._de = function(self, v) return hex2rgb(v) end
    h.GetRGB = function(self) return self.rgb[1], self.rgb[2], self.rgb[3] end
    h.GetHex = function(self) return rgb2hex(self.rgb) end
    h.SetHSV = function(self, a, b, d)
        local c = hsv2rgb(a, b, d)
        self.hsv = { a, b, d }
        self.rgb = c
        self.value = C3(c)
        swatch.color = self.value; swatch.cc = nil
        self.win._dirty = true
        self:_fire()
    end
    h.Set = function(self, v, silent)
        local c = toRGB(v)
        if not c then return self end
        self:_apply(c)
        if not silent then self:_fire() end
        return self
    end
    h._hit = { x = rect.x - 4, y = rect.y - 2, w = rect.w + 8, h = rect.h + 4, fn = function(mx, my, phase)
        if phase ~= "press" then return end
        if Library._closedOwner == h and now() - (Library._closedAt or 0) < 0.25 then return end
        Library:_closePopup()
        local hd = g.holder
        Library:_openColor(h, hd.x + rect.x * (g.win.cardW / g.cw) - 160, hd.y + row.y + rect.y + rect.h + 4)
    end }
    return h
end

function Group:AddColor(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = (#lines > 0) and (28 + #lines * 14 + 10) or 32
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local lab = hd:text(14, 2, tostring(o.text or ""), 14, "text", 6)
    badgeOf(g, o, 14 + bw_(o.text or "", 14) + 2, 4)
    hd:rect(g.cw - 14 - 34, 2, 34, 18, "line", 4)
    local sw = hd:rect(g.cw - 14 - 33, 3, 32, 16, nil, 5, C3({ 255, 255, 255 }))
    addDesc(g, lines, 28)
    g:_endRow()
    local c = Library:_makeColor(g, row, o, sw, { x = g.cw - 14 - 34, y = 2, w = 34, h = 18 })
    c.labelPart = lab
    row.handle = c
    row.hits[1] = c._hit
    return c
end

function Group:AddTextbox(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = 56 + #lines * 14 + ((#lines > 0) and 6 or 0)
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local lab = hd:text(14, 1, tostring(o.text or ""), 14, "text", 6)
    local bw = g.cw - 28
    local border = hd:rect(14, 22, bw, 26, "line", 4)
    hd:rect(15, 23, bw - 2, 24, "box", 5)
    local valP = hd:text(22, 28, "", 13, "text", 6)
    addDesc(g, lines, 54)
    g:_endRow()
    local h = newHandle(g, row, "textbox", o)
    h.labelPart = lab
    h.value = tostring(o.default or "")
    local maxc = floor((bw - 20) / (13 * 0.54))
    local function show(self, caret)
        local s = self.value
        if s == "" and not caret then
            hd:setText(valP, tostring(o.placeholder or "")); valP.role = "mute"
        else
            local t = s
            if #t > maxc - 1 then t = string.sub(t, -(maxc - 1)) end
            hd:setText(valP, t .. (caret and "|" or "")); valP.role = "text"
        end
        border.role = caret and "accent" or "line"
    end
    h._coerce = function(_, v)
        v = tostring(v or "")
        if o.maxLength then v = string.sub(v, 1, o.maxLength) end
        return v
    end
    h._same = function(a, b) return a == b end
    h._apply = function(self) show(self, Library._focus and Library._focus.h == self and Library._blink) end
    show(h)
    h._hit = { x = 14, y = 22, w = bw, h = 26, fn = function(mx, my, phase)
        if phase ~= "press" then return end
        Library:_focusInput({
            h = h, buf = h.value, max = o.maxLength or 60, numeric = o.numeric, win = g.win,
            change = function(s)
                h.value = s
                if o.live then h:_fire() end
                show(h, true)
            end,
            commit = function(s)
                local before = h.value
                h.value = (o.numeric and tonumber(s)) and s or s
                show(h, false)
                h:_fire()
            end,
            repaint = function(caret) show(h, caret) end,
        })
    end }
    row.hits[1] = h._hit
    return h
end
function Library:_makeKeybind(g, row, o, ui, toggleH)
    local win = g.win
    local h = setmetatable({ win = win, group = g, row = row, kind = "keybind", flag = o.flag, text = o.text,
        listeners = {}, callback = o.callback, save = o.save ~= false, default = o.default, list = o.list,
        notify = o.notify, onClick = o.onClick, sync = o.sync ~= false, toggle = toggleH,
        bindName = o.text or (toggleH and toggleH.text) or o.flag }, Handle)
    if o.flag then win.flags[o.flag] = h; self.Flags[o.flag] = h; win.flagOrder[#win.flagOrder + 1] = h
    else h.save = false; win.flagOrder[#win.flagOrder + 1] = h end
    h.mode = o.mode or "toggle"
    h.key = o.default and string.upper(tostring(o.default)) or nil
    if h.key and not (KEYMAP[h.key] or h.key == "MB2") then h.key = nil end
    h.state = (h.mode == "always")
    local function label(self)
        local s = self.key and tostring(self.key) or "none"
        if self.listening then s = "..." end
        local maxc = floor((ui.w - 6) / (12 * 0.54))
        if #s > maxc then s = string.sub(s, 1, maxc) end
        g.holder:setText(ui.lab, s)
        ui.lab.role = self.listening and "accent" or (self.key and "text" or "mute")
        ui.box.role = self.listening and "accent" or "line"
    end
    h.value = h.key
    h._same = nil
    h._coerce = function(_, v) return v end
    h._apply = function(self, v) self.key = (v and v ~= "") and string.upper(tostring(v)) or nil; self.value = self.key; label(self) end
    h._cbv = function(self) return self.state end
    h._ser = function(self) return { key = self.key or "", mode = self.mode } end
    h._de = function(self, v)
        if type(v) == "table" then self.mode = v.mode or self.mode; return (v.key ~= "") and v.key or nil end
        return v
    end
    h.GetKey = function(self) return self.key end
    h.GetState = function(self) return self.state end
    h.SetMode = function(self, m) if m == "toggle" or m == "hold" or m == "always" then self.mode = m end return self end
    h.OnClick = function(self, fn) self.onClick = fn return self end
    h.Get = function(self) return self.key end
    h.Set = function(self, v, silent)
        if v ~= nil and v ~= "" then
            v = string.upper(tostring(v))
            if not (KEYMAP[v] or v == "MB2") then return self end
        end
        self:_apply(v)
        if not silent then self.win:_changed(self) end
        return self
    end
    label(h)
    h._label = label
    h._hit = { x = ui.x - 3, y = ui.y - 2, w = ui.w + 6, h = ui.h + 4, fn = function(mx, my, phase)
        if phase ~= "press" then return end
        Library:_closePopup()
        Library:_listenKey(h)
    end, right = function()
        local nxt = { toggle = "hold", hold = "always", always = "toggle" }
        h.mode = nxt[h.mode] or "toggle"
        Library:Notify({ text = (h.bindName or "bind") .. " mode: " .. h.mode, duration = 2, key = "mode_" .. tostring(h.flag or h) })
        win:_changed(h)
        h._prev = nil
    end }
    return h
end

function Group:AddKeybind(o)
    local g, hd = self, self.holder
    o = o or {}
    local lines = descLines(g, o)
    local rh = (#lines > 0) and (28 + #lines * 14 + 10) or 32
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local lab = hd:text(14, 2, tostring(o.text or ""), 14, "text", 6)
    local w = 46
    local x = g.cw - 14 - w
    local box = hd:rect(x, 3, w, 18, "line", 4)
    local fill = hd:rect(x + 1, 4, w - 2, 16, "box", 5)
    local kl = hd:text(x + w / 2, 8, "", 12, "sub", 6, { center = true })
    addDesc(g, lines, 28)
    g:_endRow()
    local h = Library:_makeKeybind(g, row, o, { box = box, fill = fill, lab = kl, x = x, y = 3, w = w, h = 18 }, nil)
    h.labelPart = lab
    row.handle = h
    row.hits[1] = h._hit
    return h
end

function Group:AddButton(o)
    local g, hd = self, self.holder
    local lines = descLines(g, o)
    local rh = 38 + #lines * 14 + ((#lines > 0) and 6 or 0)
    local row = g:_row(rh, (o.text or "") .. " " .. (descOf(o) or ""), o)
    local bw = g.cw - 28
    local border = hd:rect(14, 2, bw, 28, "line", 4)
    hd:rect(15, 3, bw - 2, 26, "box", 5)
    local lab = hd:text(14 + bw / 2, 11, tostring(o.text or ""), 13, "text", 6, { center = true })
    addDesc(g, lines, 36)
    g:_endRow()
    local h = newHandle(g, row, "button", o)
    h.labelPart = lab
    h.save = false
    h.value = nil
    h._apply = function() end
    h.Get = function() return nil end
    h.Set = function(self) return self end
    local label = tostring(o.text or "")
    h._hit = { x = 14, y = 2, w = bw, h = 28, fn = function(mx, my, phase)
        if phase ~= "press" then return end
        if o.confirm and not h._armed then
            h._armed = now()
            hd:setText(lab, "click again to confirm")
            border.role = "accent"
            return
        end
        h._armed = nil
        hd:setText(lab, h.text or label)
        border.role = "line"
        h:_fire()
        if o.onClick then pcall(o.onClick, h) end
    end }
    h.step = function(self, t)
        if self._armed and t - self._armed > 2.5 then
            self._armed = nil
            hd:setText(lab, self.text or label)
            border.role = "line"
            self.win._dirty = true
        end
    end
    row.hits[1] = h._hit
    h.SetText = function(self, t) self.text = tostring(t); hd:setText(lab, self.text) return self end
    return h
end

function Group:AddLabel(o)
    if type(o) == "string" then o = { text = o } end
    local g, hd = self, self.holder
    local lines = wrapText(o.text, floor((g.cw - 28) / (13 * 0.54)))
    if #lines == 0 then lines = { "" } end
    local row = g:_row(#lines * 15 + 8, o.text, o)
    local parts = {}
    for i, l in ipairs(lines) do parts[i] = hd:text(14, 2 + (i - 1) * 15, l, 13, o.dim and "mute" or "sub", 6) end
    g:_endRow()
    local h = newHandle(g, row, "label", o)
    h.save = false
    h.Get = function() return nil end
    h.Set = function(self) return self end
    h.SetText = function(self, t)
        self.text = tostring(t)
        local ls = wrapText(self.text, floor((g.cw - 28) / (13 * 0.54)))
        if #ls == 0 then ls = { "" } end
        for i = #parts + 1, #ls do
            hd.curRow = row
            parts[i] = hd:text(14, 2 + (i - 1) * 15, ls[i], 13, o.dim and "mute" or "sub", 6)
            hd.curRow = nil
        end
        local want = #ls * 15 + 8
        if row.h ~= want then row.h = want; if g.win then g.win._dirty = true end end
        for i, p in ipairs(parts) do hd:setText(p, ls[i] or "") end
        return self
    end
    return h
end

function Group:AddDivider()
    local g, hd = self, self.holder
    local row = g:_row(14, "", {})
    hd:rect(14, 6, g.cw - 28, 1, "line", 4)
    g:_endRow()
    local h = newHandle(g, row, "divider", {})
    h.Get = function() return nil end
    return h
end
function Library:_blur()
    local f = self._focus
    if not f then return end
    self._focus = nil
    if f.commit then pcall(f.commit, f.buf) end
    if f.repaint then pcall(f.repaint, false) end
    if f.win then f.win._dirty = true end
end

function Library:_focusInput(f)
    self:_blur()
    self._focus = f
    self._keys = self._keys or {}
    for _, e in ipairs(TYPE) do self._keys[e[1]] = iskeypressed(e[1]) end
    for _, vk in ipairs({ 0x08, 0x0D, 0x1B }) do self._keys[vk] = iskeypressed(vk) end
    self._blink = true
    if f.repaint then f.repaint(true) end
end

function Library:_typeStep(t)
    local f = self._focus
    if not f then return end
    local shift = iskeypressed(0xA0) or iskeypressed(0xA1)
    local buf = f.buf
    for _, e in ipairs(TYPE) do
        local d = iskeypressed(e[1])
        if d and not self._keys[e[1]] and #buf < (f.max or 60) then
            local ch = shift and e[3] or e[2]
            if not f.numeric or string.find(ch, "[%d%.%-]") then buf = buf .. ch end
        end
        self._keys[e[1]] = d
    end
    local bs = iskeypressed(0x08)
    if bs then
        if not self._keys[0x08] then buf = string.sub(buf, 1, -2); self._bsNext = t + .4
        elseif t >= (self._bsNext or 0) then buf = string.sub(buf, 1, -2); self._bsNext = t + .05 end
    end
    self._keys[0x08] = bs
    local leave, leaveVk = false, nil
    for _, vk in ipairs({ 0x0D, 0x1B }) do
        local d = iskeypressed(vk)
        if d and not self._keys[vk] then leave = true; leaveVk = vk end
        self._keys[vk] = d
    end
    if buf ~= f.buf then
        f.buf = buf
        if f.change then pcall(f.change, buf) end
    end
    local b = (floor(t * 2) % 2) == 0
    if b ~= self._blink then
        self._blink = b
        if f.repaint then f.repaint(b) end
    end
    if leave then
        local keep = false
        if f.leave then local ok, r = pcall(f.leave, leaveVk); keep = ok and r == true end
        if not keep and self._focus == f then self:_blur() end
    end
end

function Library:_listenKey(h)
    self:_blur()
    self._listen = h
    h.listening = true
    h._label(h)
    h.win._dirty = true
    self._lkeys = {}
    for _, name in ipairs(KEYORDER) do self._lkeys[name] = keyDown(name) end
    self._lkeys.MB2 = keyDown("MB2")
    self._lkeys.ESC, self._lkeys.BS = iskeypressed(0x1B), iskeypressed(0x08)
end

function Library:_listenStep()
    local h = self._listen
    if not h then return end
    local esc, bs = iskeypressed(0x1B), iskeypressed(0x08)
    local done, newKey = false, nil
    if esc and not self._lkeys.ESC then done = true
    elseif bs and not self._lkeys.BS then done, newKey = true, "" end
    self._lkeys.ESC, self._lkeys.BS = esc, bs
    if not done then
        for _, name in ipairs(KEYORDER) do
            local d = keyDown(name)
            if d and not self._lkeys[name] then done, newKey = true, name end
            self._lkeys[name] = d
        end
    end
    if done then
        self._listen = nil
        h.listening = false
        if newKey ~= nil then h:Set(newKey) else h._label(h) end
        h._prev = keyDown(h.key or "")
        h.win._dirty = true
    end
end

local function capOK(win)
    local c = win and win.captureInput
    if c == nil or c == true then return true end
    if c == false then return false end
    if type(c) == "function" then
        local ok, v = pcall(c, win)
        if not ok then win.captureInput = nil; return true end
        return v == nil or (v and true or false)
    end
    return true
end

function Library:_wantBlock()
    local f = self._focus
    if f then return capOK(f.win or self.Windows[1]) end
    if self._listen then return capOK(self._listen.win) end
    local d = self._drag
    if d then return capOK(d.win) end
    if self._overUI then return capOK(self._overWin or self.Windows[1]) end
    return false
end

function Library:_gameInput(force)
    if not setrobloxinput then return end
    local on = true
    if not self._dead then on = not self:_wantBlock() end
    if force or self._inputSent ~= on then
        if self._inputSent == nil and (on and not force) then return end   -- never blocked yet: leave the game alone
        self._inputSent = on
        pcall(setrobloxinput, on)
    end
end
function Library:_pollBinds(t, active, regainedFocus)
    if self._focus or self._listen then return end
    for _, win in ipairs(self.Windows) do
        for _, h in ipairs(win.flagOrder) do
            if h.kind == "keybind" and h.key then
                local pressed = keyDown(h.key)
                if regainedFocus and pressed then h._waitRelease = true end
                if not pressed then h._waitRelease = false end
                local d = active and pressed and not h._waitRelease
                local prev = h._prev
                if regainedFocus then prev = pressed end
                if prev == nil then prev = d end
                if h.mode == "always" then
                    if not h.state then
                        h.state = true
                        if h.toggle and h.sync then h.toggle:Set(true) end
                        h:_fire()
                    end
                elseif h.mode == "hold" then
                    if d ~= h.state then
                        h.state = d
                        if h.toggle and h.sync then h.toggle:Set(d) end
                        h:_fire()
                    end
                else
                    if d and not prev then
                        if h.toggle and h.sync then
                            h.toggle:Set(not h.toggle.value)
                            h.state = h.toggle.value
                        else
                            h.state = not h.state
                        end
                        if h.onClick then pcall(h.onClick, h) end
                        h:_fire()
                        if h.notify ~= false then
                            local nm = h.bindName or "bind"
                            local txt = (h.toggle or h.onClick == nil) and (nm .. ": " .. (h.state and "on" or "off")) or nm
                            Library:Notify({ text = txt, duration = 2, key = "kb_" .. tostring(h.flag or h) })
                        end
                    end
                end
                h._prev = pressed
            end
        end
    end
end

function Window:_groupsInView()
    local terms = termsOf(self.query)
    if #terms == 0 then
        local t = self.active
        local list = {}
        if t then
            for _, g in ipairs(t.groups) do
                g._tag = nil
                for _, r in ipairs(g.rows) do r.sHidden = false end
                list[#list + 1] = g
            end
        end
        return list, false, terms
    end
    local qn = table.concat(terms, " ")
    local list = {}
    for _, tab in ipairs(self.tabs) do
        local tabHit = string.sub(string.lower(tab.name), 1, #qn) == qn
                    or (tab.section.name ~= "" and string.sub(string.lower(tab.section.name), 1, #qn) == qn)
        for _, g in ipairs(tab.groups) do
            local gHit = tabHit or hasAll(string.lower(g.title), terms)
            local any = false
            for _, r in ipairs(g.rows) do
                local hit = gHit or (r.kw ~= "" and hasAll(string.lower(g.title) .. " " .. r.kw, terms))
                r.sHidden = not hit
                if hit then any = true end
            end
            if any then g._tag = tab.name; list[#list + 1] = g end
        end
    end
    return list, true, terms
end

function Window:_layout()
    local L = Library
    local vis = self.visible
    local terms = termsOf(self.query)
    local searching = #terms > 0

    local sideBottom = max(75, self.H - (self.unameP and 70 or 8))
    local sideHeight = 0
    for _, sec in ipairs(self.sections) do
        sideHeight = sideHeight + 36 + (sec.collapsed and 0 or #sec.tabs * 32)
    end
    self._sideMax = max(0, 74 + sideHeight - sideBottom)
    self._sideScroll = clamp(self._sideScroll or 0, 0, self._sideMax)
    local y = 74 - self._sideScroll
    local lastSec
    for _, sec in ipairs(self.sections) do
        sec.h.shown = vis
        sec.h.x, sec.h.y = self.x, self.y + y
        sec.h.clipTop, sec.h.clipBot = self.y + 74, self.y + sideBottom
        sec.sy = y
        for _, p in ipairs(sec.chevDown) do p.on = not sec.collapsed end
        for _, p in ipairs(sec.chevRight) do p.on = sec.collapsed end
        y = y + 30
        for _, tab in ipairs(sec.tabs) do
            local it = tab.item
            it.clipTop, it.clipBot = self.y + 74, self.y + sideBottom
            if sec.collapsed then it.shown = false
            else
                it.shown, it.x, it.y, tab.sy = vis, self.x, self.y + y, y
                y = y + 32
            end
            local a = (tab == self.active) and not searching
            local m = searching and (string.sub(string.lower(tab.name), 1, #table.concat(terms, " ")) == table.concat(terms, " "))
            tab.act.on, tab.bar.on = a, a
            tab.icon.role = (a or m) and "accent" or "mute"
            tab.lbl.role = (a or m) and "text" or ((searching) and "mute" or "sub")
            tab.hover.on = (tab == self._hoverTab) and not a and not searching
        end
        y = y + 6
    end

    local lead, tail
    if searching then
        lead, tail = "search", string.sub(self.query, 1, 24)
    else
        lead = self.active and self.active.section.name or ""
        tail = self.active and self.active.name or ""
    end
    self.chrome:setText(self.crumbSec, lead)
    self.chrome:setText(self.crumbPage, tail)
    self.crumbSep.x = 179 + tw(lead, 15) + 8
    self.crumbPage.x = self.crumbSep.x + 16

    local list, isSearch = self:_groupsInView()
    local inList = {}
    local colY = {}
    for i = 1, self.columns do colY[i] = TOP end
    for _, g in ipairs(list) do
        inList[g] = true
        local cy = 44
        for _, r in ipairs(g.rows) do
            r.vis = (not r.userHidden) and (not r.depHidden) and (not r.sHidden)
            if r.vis then r.y = cy; cy = cy + r.h end
        end
        g.dh = g.collapsed and 36 or (cy + 2)
        local col = g.col
        if isSearch then
            col = 1
            for i = 2, self.columns do if colY[i] < colY[col] then col = i end end
        end
        g.dcol, g.ry = col, colY[col]
        colY[col] = colY[col] + g.dh + 14
    end
    local content = 0
    for i = 1, self.columns do content = max(content, colY[i]) end
    content = content - 14
    local view = (self.H - CLIP_B) - TOP
    local maxScroll = max(0, content - TOP - view)
    self.scroll = clamp(self.scroll, 0, maxScroll)

    for _, tab in ipairs(self.tabs) do
        for _, g in ipairs(tab.groups) do
            local hd = g.holder
            hd.shown = vis and inList[g] == true
            if inList[g] then
                g.bg.h = g.dh
                for _, p in ipairs(g.chevDown) do p.on = not g.collapsed end
                for _, p in ipairs(g.chevRight) do p.on = g.collapsed end
                g.tag.on = isSearch and g._tag ~= nil
                if g.tag.on then
                    self.chrome.win = self.chrome.win
                    hd:setText(g.tag, g._tag)
                    g.tag.x = g.cw - 44 - tw(g._tag, 12)
                end
                hd.x = self.x + self.contentX + (g.dcol - 1) * (self.cardW + self.cardGap)
                hd.y = self.y + g.ry - self.scroll
                hd.clipTop, hd.clipBot = self.y + CLIP_T, self.y + self.H - CLIP_B
            end
        end
    end
    self.view = list
    self.chrome.x, self.chrome.y, self.chrome.shown = self.x, self.y, vis
    self.noResults.on = isSearch and #list == 0

    self.sb = { max = maxScroll, trackY = TOP, trackH = view, thumbH = 0, thumbY = TOP }
    if maxScroll > 0 then
        local thumbH = max(28, floor(view * view / (content - TOP)))
        local thumbY = TOP + floor((view - thumbH) * (self.scroll / maxScroll))
        self.sb.thumbH, self.sb.thumbY = thumbH, thumbY
        self.sbTrack.y, self.sbTrack.h = TOP, view
        self.sbThumb.y, self.sbThumb.h = thumbY, thumbH
        self.sbTrack.on, self.sbThumb.on = true, true
    else
        self.sbTrack.on, self.sbThumb.on = false, false
    end

    local focus = L._focus
    local sf = focus and focus.search == self
    local s = self.query
    if #s > 12 then s = string.sub(s, -12) end
    if s == "" and not sf then
        self.chrome:setText(self.searchTxt, "search..."); self.searchTxt.role = "mute"
    else
        self.chrome:setText(self.searchTxt, s .. ((sf and L._blink) and "|" or " ")); self.searchTxt.role = "text"
    end
    self.searchBorder.role = sf and "accent" or "line"

    local gr = (self._gripHot or self._resizing) and "accent" or "mute"
    for _, p in ipairs(self.grip or {}) do p.role = gr end
end

function Window:Refresh()
    self:_layout()
    self.chrome:sync()
    for _, sec in ipairs(self.sections) do
        sec.h:sync()
        for _, tab in ipairs(sec.tabs) do tab.item:sync() end
    end
    for _, tab in ipairs(self.tabs) do
        for _, g in ipairs(tab.groups) do g.holder:sync() end
    end
    self._dirty = false
end

function Window:_contains(mx, my)
    return self.visible and inRect(mx, my, self.x, self.y, self.W * self.scale, self.H * self.scale)
end

-- screen (raw mouse) -> the unscaled layout space everything else uses
function Window:_toLogical(mx, my)
    local S = self.scale
    return self.x + (mx - self.x) / S, self.y + (my - self.y) / S
end
-- screen size expressed in logical units (for popup clamping)
function Window:_vp()
    local vw, vh = Library:_viewport()
    local S = self.scale
    return self.x + (vw - self.x) / S, self.y + (vh - self.y) / S
end
function Library:_maxScale(win)
    local vw, vh = self:_viewport()
    return clamp(min(vw / win.W, vh / win.H), 0.5, 3)
end

-- keep = true: don't nudge the window back on-screen (used while dragging the grip)
function Window:SetScale(s, keep)
    s = tonumber(s)
    if not s then return self end
    s = clamp(floor(s * 20 + .5) / 20, 0.5, Library:_maxScale(self))
    if s == self.scale then return self end
    Library:_closePopup()
    self.scale = s
    if not keep then
        local vw, vh = Library:_viewport()
        if self.x + self.W * s > vw then self.x = max(0, vw - self.W * s) end
        if self.y + self.H * s > vh then self.y = max(0, vh - self.H * s) end
    end
    Library._sv = Library._sv + 1          -- forces every part to restyle at the new size
    self._dirty = true
    if self.configFile then self._saveAt = now() + .75 end
    return self
end
function Window:GetScale() return self.scale end

function Window:_resize(w, h)
    w, h = max(self.baseW, floor(w + .5)), max(260, floor(h + .5))
    if w == self.W and h == self.H then return end
    local oldW, oldH = self.W, self.H
    local dx, dy = w - oldW, h - oldH
    for _, p in ipairs(self.chrome.parts) do
        if p.kind == "rect" then
            if p.x == 0 and p.y == 0 and p.w == oldW and p.h == oldH then p.w, p.h = w, h
            elseif p.x == 1 and p.y == 1 and p.w == oldW - 2 and p.h == oldH - 2 then p.w, p.h = w - 2, h - 2
            elseif p.y == 1 and p.h == oldH - 2 and (p.x == 1 or p.x == SW + 1) then p.h = h - 2
            else
                if p.x >= oldW - 140 then p.x = p.x + dx end
                if p.y >= oldH - 70 then p.y = p.y + dy end
            end
        elseif p.kind == "line" then
            if p.x >= oldW - 140 then p.x, p.x2 = p.x + dx, p.x2 + dx end
            if p.y >= oldH - 70 then p.y, p.y2 = p.y + dy, p.y2 + dy end
        else
            if p.x >= oldW - 140 then p.x = p.x + dx end
            if p.y >= oldH - 70 then p.y = p.y + dy end
        end
    end
    self.W, self.H = w, h
    self.cardW = floor((w - self.contentX - 18 - (self.columns - 1) * self.cardGap) / self.columns)
    self._dirty = true
    if self.configFile then self._saveAt = now() + .75 end
end

function Window:_startResize(rmx, rmy)
    local L = Library
    L:_closePopup(); L:_blur()
    local startX, startY, startW, startH = rmx, rmy, self.W, self.H
    self._resizing = true
    self._dirty = true
    L._drag = { win = self, raw = true, fn = function(x, y, phase)
        if phase == "release" then
            self._resizing = false
            self._dirty = true
            return
        end
        local vw, vh = L:_viewport()
        local w = min(startW + (x - startX) / self.scale, max(self.baseW, (vw - self.x) / self.scale))
        local h = min(startH + (y - startY) / self.scale, max(260, (vh - self.y) / self.scale))
        self:_resize(w, h)
    end }
end

function Window:SetShowUsername(b)
    self.showName = b and true or false
    if not self.unameP then return self end
    local n = tostring(self.uname or "player")
    local s
    if self.showName then
        s = (#n > 13) and (string.sub(n, 1, 12) .. ".") or n
    else
        s = string.sub(n, 1, 2) .. string.rep("*", 9)
    end
    self.chrome:setText(self.unameP, s)
    return self
end

function Window:_setQuery(q)
    Library:_closePopup()
    self.query, self.scroll = q, 0
    self._dirty = true
end

function Window:_scrollTo(my)
    local sb = self.sb
    if not sb or sb.max <= 0 then return end
    local span = sb.trackH - sb.thumbH
    if span <= 0 then return end
    local f = (my - self._sdrag.dy - (self.y + sb.trackY)) / span
    self.scroll = floor(clamp(f, 0, 1) * sb.max + .5)
    self._dirty = true
end

function Window:_press(mx, my, rmx, rmy)    -- mx/my logical, rmx/rmy raw screen
    local L = Library
    if inRect(mx, my, self.x + self.W - 22, self.y + self.H - 22, 20, 20) then
        self:_startResize(rmx or mx, rmy or my)
        return true
    end
    if inRect(mx, my, self.x + self.W - 131, self.y + 10, 115, 30) then
        L:_focusInput({
            search = self, win = self, buf = self.query, max = 24,
            change = function(s) self:_setQuery(s) end,
            repaint = function() self._dirty = true end,
        })
        self._dirty = true
        return true
    end
    if mx >= self.x and mx <= self.x + SW and (my < self.y + 74 or my > self.y + max(75, self.H - (self.unameP and 70 or 8))) then return true end
    for _, sec in ipairs(self.sections) do
        if inRect(mx, my, self.x + 8, self.y + sec.sy, SW - 16, 24) then
            sec.collapsed = not sec.collapsed
            self._dirty = true
            return true
        end
        if not sec.collapsed then
            for _, tab in ipairs(sec.tabs) do
                if inRect(mx, my, self.x + 8, self.y + tab.sy, SW - 16, 32) then
                    self:SelectTab(tab)
                    return true
                end
            end
        end
    end
    local sb = self.sb
    if sb and sb.max > 0 and inRect(mx, my, self.x + self.W - 18, self.y + sb.trackY, 16, sb.trackH) then
        local top = self.y + sb.thumbY
        if my >= top and my <= top + sb.thumbH then self._sdrag = { dy = my - top }
        else self._sdrag = { dy = sb.thumbH / 2 }; self:_scrollTo(my) end
        L._drag = { win = self, fn = function(_, y, phase) if phase ~= "release" then self:_scrollTo(y) end end }
        return true
    end
    if my >= self.y + CLIP_T and my <= self.y + self.H - CLIP_B then
        for _, g in ipairs(self.view or {}) do
            local hd = g.holder
            if inRect(mx, my, hd.x, hd.y, self.cardW, g.dh) then
                local gx = hd.x + (mx - hd.x) * g.cw / self.cardW
                if my <= hd.y + 36 then
                    g.collapsed = not g.collapsed
                    self.collapsedGroups[g.tab.name .. "/" .. g.title] = g.collapsed
                    if self.configFile then self._saveAt = now() + .75 end
                    self._dirty = true
                    return true
                end
                if not g.collapsed then
                    for _, row in ipairs(g.rows) do
                        if row.vis and not row.disabled then
                            for _, ht in ipairs(row.hits) do
                                if inRect(gx, my, hd.x + ht.x, hd.y + row.y + ht.y, ht.w, ht.h) then
                                    ht.fn(gx, my, "press")
                                    if ht.drag then L._drag = { win = self, fn = function(x, y, phase)
                                        ht.fn(hd.x + (x - hd.x) * g.cw / self.cardW, y, phase)
                                    end } end
                                    self._dirty = true
                                    return true
                                end
                            end
                        end
                    end
                end
                return true
            end
        end
    end
    if inRect(mx, my, self.x, self.y, self.W - 140, 56) then
        local dx, dy = (rmx or mx) - self.x, (rmy or my) - self.y
        L._drag = { win = self, raw = true, fn = function(x, y, phase)
            if phase == "drag" then
                self.x, self.y = x - dx, y - dy
                self._dirty = true
            end
        end }
        L:_closePopup()
        return true
    end
    return true
end

function Window:_rpress(mx, my)
    if my < self.y + CLIP_T or my > self.y + self.H - CLIP_B then return end
    for _, g in ipairs(self.view or {}) do
        local hd = g.holder
        if not g.collapsed and inRect(mx, my, hd.x, hd.y, self.cardW, g.dh) then
            local gx = hd.x + (mx - hd.x) * g.cw / self.cardW
            for _, row in ipairs(g.rows) do
                if row.vis then
                    for _, ht in ipairs(row.hits) do
                        if ht.right and inRect(gx, my, hd.x + ht.x, hd.y + row.y + ht.y, ht.w, ht.h) then ht.right() return end
                    end
                end
            end
        end
    end
end

function Window:Show() self.visible = true; self._dirty = true; return self end
function Window:Hide()
    self.visible = false
    Library:_closePopup(); Library:_blur()
    self._dirty = true
    return self
end
function Window:Toggle() if self.visible then return self:Hide() end return self:Show() end
function Window:IsVisible() return self.visible end
function Window:SetTitle(t, s)
    self.chrome:setText(self.titleP, tostring(t))
    if s then self.chrome:setText(self.subP, tostring(s)) end
    return self
end

local function ensureFolder(path)
    local acc = ""
    for part in string.gmatch(path, "[^/\\]+") do
        acc = (acc == "") and part or (acc .. "/" .. part)
        pcall(function() if not isfolder(acc) then makefolder(acc) end end)
    end
end

function Window:_collect(withWindow)
    local flags = {}
    for _, h in ipairs(self.flagOrder) do
        if h.flag and h.save then
            local v
            if h._ser then v = h:_ser() else v = h.value end
            if v ~= nil then flags[h.flag] = v end
        end
    end
    local d = { flags = flags }
    if withWindow then
        d.window = { x = self.x, y = self.y, scale = self.scale, width = self.W, height = self.H, tab = self.active and self.active.name,
            collapsed = self.collapsedGroups, wm = Library._wmPos, kl = Library._klPos }
    end
    return d
end

function Window:_apply(d)
    if type(d) ~= "table" then return end
    self._loading = true
    for flag, v in pairs(d.flags or {}) do
        local h = self.flags[flag]
        if h and h.save then
            local val = v
            if h._de then val = h:_de(v) end
            if h.kind == "keybind" then
                h.mode = type(v) == "table" and v.mode or h.mode
                pcall(function() h:Set(val, true) end)
                h._prev = nil
                if h.flag then h:_fire() end
            else
                pcall(function() h:Set(val) end)
            end
        end
    end
    self._loading = false
    self:_updateDeps()
    self._dirty = true
end

local function encode(t) local ok, s = pcall(function() return HttpService:JSONEncode(t) end) return ok and s or nil end
local function decode(s) local ok, t = pcall(function() return HttpService:JSONDecode(s) end) return ok and t or nil end

function Window:SaveSettings()
    if not self.configFile then return self end
    local s = encode(self:_collect(true))
    if s then pcall(writefile, self.configFile, s) end
    return self
end

function Window:LoadSettings()
    self._pendingLoad = false
    if not self.configFile then return self end
    local ok, s = pcall(function() if isfile(self.configFile) then return readfile(self.configFile) end end)
    local d = ok and s and decode(s)
    if d then
        self:_apply(d)
        local w = d.window
        if type(w) == "table" then
            if type(w.scale) == "number" then self:SetScale(w.scale) end
            if type(w.width) == "number" and type(w.height) == "number" then self:_resize(w.width, w.height) end
            if type(w.x) == "number" and type(w.y) == "number" then
                local vw, vh = Library:_viewport()
                self.x = clamp(w.x, 0, max(0, vw - self.W * self.scale))
                self.y = clamp(w.y, 0, max(0, vh - self.H * self.scale))
            end
            for _, k in ipairs({ "wm", "kl" }) do
                local pp = w[k]
                if type(pp) == "table" and type(pp.x) == "number" and type(pp.y) == "number" then
                    Library["_" .. k .. "Pos"] = { x = pp.x, y = pp.y }
                    local hd = Library["_" .. k]
                    if hd then hd.x, hd.y = pp.x, pp.y; hd:sync() end
                end
            end
            if type(w.collapsed) == "table" then
                for _, tab in ipairs(self.tabs) do
                    for _, g in ipairs(tab.groups) do
                        local c = w.collapsed[tab.name .. "/" .. g.title]
                        if c ~= nil then g.collapsed = c; self.collapsedGroups[tab.name .. "/" .. g.title] = c end
                    end
                end
            end
            if w.tab then self:SelectTab(w.tab) end
        end
    end
    self._dirty = true
    return self
end

local function cfgPath(self, name) return (self.folder or "ZeroUI") .. "/" .. tostring(name) .. ".json" end
function Window:SaveConfig(name)
    if not name or name == "" then return false end
    ensureFolder(self.folder or "ZeroUI")
    local s = encode(self:_collect(false))
    if not s then return false end
    return pcall(writefile, cfgPath(self, name), s)
end
function Window:LoadConfig(name)
    local ok, s = pcall(function() local p = cfgPath(self, name); if isfile(p) then return readfile(p) end end)
    local d = ok and s and decode(s)
    if not d then return false end
    self:_apply(d)
    if self.configFile then self._saveAt = now() + .75 end
    return true
end
function Window:DeleteConfig(name)
    return pcall(function() delfile(cfgPath(self, name)) end)
end
function Window:ListConfigs()   
    local out = {}
    pcall(function()
        for _, p in ipairs(listfiles(self.folder or "ZeroUI")) do
            local n = string.match(string.gsub(p, "\\", "/"), "([^/]+)%.json$")
            -- theme store lives in the same folder: keep it out of the config list
            if n and n ~= "__themes" then out[#out + 1] = n end
        end
    end)
    table.sort(out)
    return out
end
function Window:SetAutoload(name)
    ensureFolder(self.folder or "ZeroUI")
    pcall(writefile, (self.folder or "ZeroUI") .. "/__autoload.txt", name or "")
    return self
end
function Window:GetAutoload()
    local ok, s = pcall(function()
        local p = (self.folder or "ZeroUI") .. "/__autoload.txt"
        if isfile(p) then return readfile(p) end
    end)
    if ok and s and s ~= "" then return s end
end

function Window:ResetAll()
    for _, h in ipairs(self.flagOrder) do
        if h.flag and h.default ~= nil and string.sub(h.flag, 1, 2) ~= "__" and h.kind ~= "keybind" and h.kind ~= "button" then
            pcall(function() h:Set(h.default) end)
        end
    end
    Library:Notify("settings reset to defaults", 3)
end

function Window:Destroy()
    Library:_closePopup()
    Library:_blur()
    self._dead = true
    self.chrome:destroy()
    for _, sec in ipairs(self.sections) do
        sec.h:destroy()
        for _, tab in ipairs(sec.tabs) do
            tab.item:destroy()
            for _, g in ipairs(tab.groups) do g.holder:destroy() end
        end
    end
    for i, w in ipairs(Library.Windows) do if w == self then table.remove(Library.Windows, i) break end end
    for _, h in ipairs(self.flagOrder) do if h.flag and Library.Flags[h.flag] == h then Library.Flags[h.flag] = nil end end
end

function Window:Unload()
    if self.configFile then self:SaveSettings() end
    if self.onUnload then pcall(self.onUnload) end
    self:Destroy()
    if #Library.Windows == 0 then Library:Unload() end
end

local function themePath(self) return (self.folder or "ZeroUI") .. "/__themes.json" end

function Window:_readThemes()
    local ok, s = pcall(function() local p = themePath(self); if isfile(p) then return readfile(p) end end)
    local d = ok and s and decode(s)
    return type(d) == "table" and d or {}
end
function Window:_writeThemes(all)
    ensureFolder(self.folder or "ZeroUI")
    local s = encode(all)
    if not s then return false end
    return (pcall(writefile, themePath(self), s))
end
function Window:_loadThemes()
    Library.CustomThemes = self:_readThemes()
end
function Window:ListThemes()
    local out = {}
    for n in pairs(Library.CustomThemes) do out[#out + 1] = n end
    table.sort(out)
    return out
end
function Window:SaveTheme(name)
    name = string.gsub(tostring(name or ""), "^%s+", "")
    name = string.gsub(name, "%s+$", "")
    if name == "" then return false, "type a theme name first" end
    if PRESETS[name] then return false, "that name is a built-in preset" end
    local t = {}
    for _, role in ipairs(ROLE_LIST) do t[role] = rgb2hex(Library.Roles[role]) end
    local all = self:_readThemes()
    all[name] = t
    if not self:_writeThemes(all) then return false, "could not write theme file" end
    Library.CustomThemes = all
    Library.PresetName = name
    return true, name
end
function Window:ApplyTheme(name)
    if not Library.CustomThemes[name] then return false end
    Library:SetTheme(name)
    return true
end
function Window:DeleteTheme(name)
    local all = self:_readThemes()
    if not all[name] then return false end
    all[name] = nil
    if not self:_writeThemes(all) then return false end
    Library.CustomThemes = all
    return true
end

function Window:AddSettingsTab(name, section)
    local win = self
    local tab = self:AddTab(name or "settings", section or "hub")

    win:_loadThemes()
    local function allPresets()
        local t = {}
        for _, n in ipairs(PRESET_ORDER) do t[#t + 1] = n end
        for _, n in ipairs(win:ListThemes()) do t[#t + 1] = n end
        return t
    end

    local ui = tab:AddGroup("interface", 1)
    local presetDD = ui:AddDropdown({ text = "preset", flag = "__preset", values = allPresets(), default = Library.PresetName,
        callback = function(v) Library:SetTheme(v) end })
    ui:AddSlider({ text = "opacity", flag = "__opacity", min = 30, max = 100, default = floor(Library.Opacity * 100), suffix = "%",
        callback = function(v) Library:SetOpacity(v / 100) end })
    ui:AddToggle({ text = "text outline", flag = "__outline", default = Library.TextOutline,
        callback = function(v) Library:SetTextOutline(v) end })
    local fonts = Library:FontNames()
    if #fonts > 0 then
        ui:AddDropdown({ text = "font", flag = "__font", values = fonts, default = Library.FontName,
            callback = function(v) Library:SetFont(v) end })
    end
    ui:AddSlider({ text = "font size", flag = "__fontsize", min = 10, max = 20, default = Library.TextSize,
        callback = function(v) Library:SetFont(nil, v) end })
    ui:AddToggle({ text = "watermark", flag = "__watermark", default = false,
        callback = function(v) Library:SetWatermarkVisible(v) end })
    ui:AddToggle({ text = "keybind list", flag = "__keylist", default = false,
        callback = function(v) Library:SetKeybindList(v) end })
    if win.unameP then
        ui:AddToggle({ text = "show username", flag = "__showname", default = false,
            desc = "unmask your name in the sidebar",
            callback = function(v) win:SetShowUsername(v) end })
    end

    local th = tab:AddGroup("theme colors", 1, { collapsed = true })
    local roleHandles = {}
    local labels = { accent = "accent", background = "background", group = "cards", topbar = "sidebar", border = "border", text = "text" }
    for _, role in ipairs(ROLE_LIST) do
        roleHandles[role] = th:AddColor({ text = labels[role], flag = "__c_" .. role, default = rgb2hex(Library.Roles[role]),
            callback = function(c)
                if win._themeSync then return end
                Library:SetThemeColor(role, c)
            end })
    end
    Library._onTheme = function()
        win._themeSync = true
        for role, h in pairs(roleHandles) do pcall(function() h:Set(rgb2hex(Library.Roles[role]), true) end) end
        pcall(function() presetDD:Set(Library.PresetName, true) end)
        win._themeSync = false
    end

    local ct = tab:AddGroup("custom themes", 1)
    local tName = ct:AddTextbox({ text = "theme name", flag = "__themename", placeholder = "type a name",
        save = false, maxLength = 24, desc = "tweak the colors above, name it, then save" })
    local tList = ct:AddDropdown({ text = "saved themes", flag = "__themelist", values = { "none" },
        default = "none", save = false })
    local function refreshThemes()
        local l = win:ListThemes()
        tList:SetValues(#l > 0 and l or { "none" })
        presetDD:SetValues(allPresets())
        pcall(function() presetDD:Set(Library.PresetName, true) end)
    end
    local function chosenTheme()
        local n = tName:Get()
        if n == "" then n = tList:Get() end
        if n == nil or n == "none" or n == "" then return nil end
        return n
    end
    ct:AddButton({ text = "save current colors", callback = function()
        local ok, res = win:SaveTheme(chosenTheme() or "")
        if ok then Library:Notify("saved theme: " .. res, 3); refreshThemes()
        else Library:Notify(tostring(res), 3) end
    end })
    ct:AddButton({ text = "apply", callback = function()
        local n = chosenTheme()
        if n and win:ApplyTheme(n) then Library:Notify("applied theme: " .. n, 3)
        else Library:Notify("no such theme", 3) end
    end })
    ct:AddButton({ text = "delete", confirm = true, callback = function()
        local n = chosenTheme()
        if n and win:DeleteTheme(n) then Library:Notify("deleted theme: " .. n, 3); refreshThemes()
        else Library:Notify("no such theme", 3) end
    end })
    refreshThemes()

    local menu = tab:AddGroup("menu", 2)
    menu:AddKeybind({ text = "menu key", flag = "__menukey", default = win.toggleKey, notify = false, list = false,
        callback = function() end })
    local mk = Library.Flags["__menukey"]
    if mk then
        mk.mode = "toggle"
        mk.onClick = nil
        mk:OnChanged(function() end)
        win._menuKeyHandle = mk
    end
    menu:AddSlider({ text = "cursor offset x", flag = "__curx", min = -80, max = 80, default = 0, suffix = "px",
        desc = "nudge if clicks land left or right of the pointer",
        callback = function(v) Library.Settings.cursorOffset[1] = v end })
    menu:AddSlider({ text = "cursor offset y", flag = "__cury", min = -80, max = 80, default = 0, suffix = "px",
        desc = "nudge if clicks land above or below the pointer",
        callback = function(v) Library.Settings.cursorOffset[2] = v end })
    menu:AddButton({ text = "reset menu size", callback = function()
        win:_resize(win.baseW, win.baseH)
        win:SetScale(win.defaultScale)
        local vw, vh = Library:_viewport()
        win.x = clamp(win.x, 0, max(0, vw - win.W * win.scale))
        win.y = clamp(win.y, 0, max(0, vh - win.H * win.scale))
        win._dirty = true
    end })
    menu:AddButton({ text = "reset hub settings", confirm = true, desc = "every toggle, slider and colour back to its default",
        callback = function() win:ResetAll() end })
    menu:AddButton({ text = "unload", confirm = true, callback = function() win:Unload() end })

    local cf = tab:AddGroup("configs", 2)
    local nameBox = cf:AddTextbox({ text = "config name", flag = "__cfgname", placeholder = "type a name", save = false, maxLength = 24 })
    local list = cf:AddDropdown({ text = "saved configs", flag = "__cfglist", values = { "none" }, default = "none", save = false })
    local function refresh()
        local l = win:ListConfigs()
        if #l == 0 then l = { "none" } end
        list:SetValues(l)
    end
    local function chosen()
        local n = nameBox:Get()
        if n == "" then n = list:Get() end
        if n == nil or n == "none" or n == "" then return nil end
        return n
    end
    cf:AddButton({ text = "save", callback = function()
        local n = nameBox:Get(); if n == "" then n = chosen() end
        if not n then Library:Notify("type a config name first", 3) return end
        if win:SaveConfig(n) then Library:Notify("saved config: " .. n, 3) else Library:Notify("could not save config", 3) end
        refresh()
    end })
    cf:AddButton({ text = "load", callback = function()
        local n = chosen()
        if n and win:LoadConfig(n) then Library:Notify("loaded config: " .. n, 3) else Library:Notify("no such config", 3) end
    end })
    cf:AddButton({ text = "delete", confirm = true, callback = function()
        local n = chosen()
        if n and win:DeleteConfig(n) then Library:Notify("deleted config: " .. n, 3); refresh() end
    end })
    cf:AddButton({ text = "set as autoload", callback = function()
        local n = chosen()
        if n then win:SetAutoload(n); Library:Notify("autoload: " .. n, 3) end
    end })
    cf:AddButton({ text = "refresh list", callback = refresh })
    refresh()
    return tab
end

function Library:_ensureLoop()
    if self._loop or not RunService then return end
    local prevDown, prevR, lastErr = false, false, nil
    local wasActive = true
    local warnedMouse = false
    self._loop = RunService.Heartbeat:Connect(function()
        local ok, err = pcall(function()
            local t = now()
            local active = not isrbxactive or isrbxactive()
            local regainedFocus = active and not wasActive
            wasActive = active
            for _, win in ipairs(self.Windows) do
                if win._pendingLoad then
                    win._pendingLoad = false
                    win:LoadSettings()
                    local an = win:GetAutoload()
                    if an then win:LoadConfig(an) end
                end
                local mkh = win._menuKeyHandle
                local keyName = mkh and mkh.key or win.toggleKey
                if mkh then win.toggleKey = keyName or win.toggleKey end
                local d = keyName and keyDown(keyName) or false
                if active and not regainedFocus and d and not win._prevKey and not self._focus and not self._listen then win:Toggle() end
                win._prevKey = d
            end

            if active then
                self:_listenStep()
                self:_typeStep(t)
            end
            self:_pollBinds(t, active, regainedFocus)

            for _, win in ipairs(self.Windows) do
                for _, h in ipairs(win.flagOrder) do if h.step then h:step(t) end end
            end

            local anyVisible = false
            for _, win in ipairs(self.Windows) do if win.visible then anyVisible = true end end

            self._overUI, self._overWin = false, nil
            if anyVisible and active then
                local mx, my = self:_mouse()
                if mx then
                    local down = ismouse1pressed()
                    local rdown = ismouse2pressed and ismouse2pressed() or false
                    local pop = self._popup
                    local pmx, pmy = mx, my
                    if pop and pop.win then pmx, pmy = pop.win:_toLogical(mx, my) end

                    if pop and pop.hover then pop.hover(pmx, pmy) end

                    -- PgUp/PgDn + arrow keys
                    local dir = 0
                    local pgU, pgD = iskeypressed(0x21), iskeypressed(0x22)
                    if pgU and not self._pgU then dir = dir - 2 end
                    if pgD and not self._pgD then dir = dir + 2 end
                    self._pgU, self._pgD = pgU, pgD
                    local keyStep = 0
                    if not pop and not self._focus and not self._listen then
                        if iskeypressed(0x26) then keyStep = keyStep - 12 end
                        if iskeypressed(0x28) then keyStep = keyStep + 12 end
                    end
                    if dir ~= 0 or keyStep ~= 0 then
                        if pop and inRect(pmx, pmy, pop.x, pop.y, pop.w, pop.h) then
                            if dir ~= 0 then pop.scroll(dir > 0 and 1 or -1) end
                        else
                            for i = #self.Windows, 1, -1 do
                                local win = self.Windows[i]
                                if win:_contains(mx, my) then
                                    if dir ~= 0 then self:_closePopup() end
                                    local lx = win:_toLogical(mx, my)
                                    if lx < win.x + SW then
                                        win._sideScroll = clamp((win._sideScroll or 0) + dir * 60 + keyStep, 0, win._sideMax or 0)
                                    else
                                        win.scroll = win.scroll + dir * 60 + keyStep
                                    end
                                    win._dirty = true
                                    break
                                end
                            end
                        end
                    end

                    if down and not prevDown then
                        local handled = false
                        if pop then
                            if pop.press(pmx, pmy) then handled = true
                            else
                                self._closedOwner, self._closedAt = pop.owner, now()
                                self:_closePopup()
                            end
                        end
                        if not handled and self:_pressOverlay(mx, my) then handled = true end
                        if not handled then
                            local f = self._focus
                            local hit
                            for i = #self.Windows, 1, -1 do
                                local win = self.Windows[i]
                                if win:_contains(mx, my) then hit = win break end
                            end
                            local hlx, hly
                            if hit then hlx, hly = hit:_toLogical(mx, my) end
                            if f and not (hit and f.search and inRect(hlx, hly, hit.x + hit.W - 131, hit.y + 10, 115, 30)) then self:_blur() end
                            if hit then
                                for i, w in ipairs(self.Windows) do if w == hit then table.remove(self.Windows, i) break end end
                                self.Windows[#self.Windows + 1] = hit
                                self._inPress = true
                                local okp, perr = pcall(hit._press, hit, hlx, hly, mx, my)
                                self._inPress = false
                                assert(okp, perr)
                            end
                        end
                    elseif down then
                        local d = self._drag
                        if d then
                            if d.win and not d.raw then
                                local lx, ly = d.win:_toLogical(mx, my)
                                d.fn(lx, ly, "drag")
                            else
                                d.fn(mx, my, "drag")
                            end
                        end
                    elseif prevDown then
                        local d = self._drag
                        self._drag = nil
                        if d then
                            if d.win and not d.raw then
                                local lx, ly = d.win:_toLogical(mx, my)
                                d.fn(lx, ly, "release")
                            else
                                d.fn(mx, my, "release")
                            end
                        end
                        for _, win in ipairs(self.Windows) do
                            if win._saveAt == nil and win.configFile then win._saveAt = t + .75 end
                        end
                    end
                    if rdown and not prevR then
                        for i = #self.Windows, 1, -1 do
                            local win = self.Windows[i]
                            if win:_contains(mx, my) then win:_rpress(win:_toLogical(mx, my)) break end
                        end
                    end
                    prevDown, prevR = down, rdown
                    for i = #self.Windows, 1, -1 do
                        local win = self.Windows[i]
                        if win:_contains(mx, my) then self._overUI, self._overWin = true, win break end
                    end
                    local pp = self._popup
                    if pp and pp.win then
                        local plx, ply = pp.win:_toLogical(mx, my)
                        if inRect(plx, ply, pp.x, pp.y, pp.w, pp.h) then
                            self._overUI = true
                            self._overWin = self._overWin or self.Windows[1]
                        end
                    end

                    if not down then
                        for _, win in ipairs(self.Windows) do
                            local hov, gripHot = nil, false
                            if win:_contains(mx, my) then
                                local lx, ly = win:_toLogical(mx, my)
                                gripHot = inRect(lx, ly, win.x + win.W - 22, win.y + win.H - 22, 20, 20)
                                for _, sec in ipairs(win.sections) do
                                    if not sec.collapsed then
                                        for _, tab in ipairs(sec.tabs) do
                                            if inRect(lx, ly, win.x + 8, win.y + (tab.sy or -99), SW - 16, 32) then hov = tab end
                                        end
                                    end
                                end
                            end
                            if hov ~= win._hoverTab or gripHot ~= win._gripHot then
                                win._hoverTab, win._gripHot = hov, gripHot
                                win._dirty = true
                            end
                        end
                    end
                elseif not warnedMouse then
                    warnedMouse = true
                    warn("[ZeroUI] no mouse position available - the menu draws but cannot be clicked")
                end
            end

            for _, win in ipairs(self.Windows) do
                if win._saveAt and t >= win._saveAt and not self._drag then
                    win._saveAt = nil
                    win:SaveSettings()
                end
                if win._dirty then win:Refresh() end
            end
            if self._popup then self._popup.update() end
            self:_gameInput(false)
            self:_stepToasts(t)
            self:_stepWM(t)
            self:_stepKL(t)
        end)
        if not ok and err ~= lastErr then
            lastErr = err
            warn("[ZeroUI] " .. tostring(err))
        end
    end)
    self._conns[#self._conns + 1] = self._loop
end

function Library:_mouse()
    local m = self._mouseObj
    if not m then
        if self._mouseRetry and now() < self._mouseRetry then return nil end
        self._mouseRetry = now() + .5
        local ok, mm = pcall(function() return lp:GetMouse() end)
        if ok and mm then
            m = mm
            self._mouseObj = mm
        else
            return nil
        end
    end
    local x, y = m.X, m.Y
    if type(x) ~= "number" or type(y) ~= "number" then self._mouseObj = nil return nil end
    local off = self.Settings.cursorOffset
    return x + (off[1] or 0), y + (off[2] or 0)
end

function Library:Unload()
    if self._dead then return end
    self._dead = true
    if self._inputSent == false then pcall(setrobloxinput, true) end
    self._inputSent = nil
    for _, fn in ipairs(self._unloadFns) do pcall(fn) end
    self:_closePopup()
    for i = #self.Windows, 1, -1 do pcall(function() self.Windows[i]:Destroy() end) end
    for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
    for _, ts in ipairs(self._toasts) do pcall(function() ts.hd:destroy() end) end
    if self._wm then self._wm:destroy() end
    if self._kl then self._kl:destroy() end
    for _, o in ipairs(self._objs) do pcall(function() o:Remove() end) end
    self._objs = {}
    if rawget(_G, "main") == self then _G.main = nil end
end

return Library

]==]
  local function r(H)
    return type(H) == "table" and (not H["_dead"] and type(H["CreateWindow"]) == "function")
  end
  local c = rawget(_G, "main")
  if not r(c) or not c["_fischRS"] then
    _G["main"] = nil
    local r = H
    if type(r) == "string" then
      r = r:gsub("RunService%.Heartbeat:Connect", "RunService.RenderStepped:Connect")
      rawset(_G, "ZEROUI_RELOAD", true)
      local H, c = pcall(
        function()
          local H = loadstring(r)
          H()
        end
      )
      rawset(_G, "ZEROUI_RELOAD", nil)
      local m = rawget(_G, "main")
      if type(m) == "table" then
        m["_fischRS"] = true
      end
    else
    end
    c = rawget(_G, "main")
  end
  if r(c) then
    f = c
  end
end
if f then
  if not f["_fischToastIdle"] and type(f["_stepToasts"]) == "function" then
    local H = f["_stepToasts"]
    f["_stepToasts"] = function(r, c)
      if type(r["_toasts"]) == "table" and #r["_toasts"] == 0 then
        return
      end
      return H(r, c)
    end
    f["_fischToastIdle"] = true
  end
  function f._stepKL(r, H)
    local c = r["_kl"]
    if not c or not c["shown"] or H < (r["_klNext"] or 0) then
      return
    end
    r["_klNext"] = H + .2
    local m = {}
    for H, r in ipairs(r["Windows"]) do
      for H, r in ipairs(r["flagOrder"]) do
        if r["kind"] == "keybind" and (r["key"] and r["list"] ~= false) then
          local H = tostring(r["key"]):upper():gsub(
            "%d+",
            function(H)
              return string["format"]("%08d", tonumber(H))
            end
          )
          m[#m + 1] = {["handle"] = r; ["key"] = H, ["order"] = #m + 1}
        end
      end
    end
    table["sort"](
      m,
      function(H, r)
        if H["key"] ~= r["key"] then
          return H["key"] < r["key"]
        end
        return H["order"] < r["order"]
      end
    )
    local S = math["min"](#m, #c["lines"])
    for H = 1, S, 1 do
      local r, S = m[H]["handle"], c["lines"][H]
      local U = r["bindName"] or r["text"] or r["flag"] or "bind"
      c:setText(S, "[" .. r["key"] .. "] " .. U)
      S["on"] = true
      local v = r["toggle"] and (r["sync"] and r["toggle"]["value"]) or not (r["toggle"] and r["sync"]) and r["state"]
      S["role"] = v and "accent" or "mute"
    end
    for H = S + 1, #c["lines"], 1 do
      c["lines"][H]["on"] = false
    end
    local U = 30 + S * 17
    c["bg1"]["h"], c["bg2"]["h"] = U + 2, U
    c:sync()
  end
  F = f:CreateWindow(
    {
      ["id"] = "fisch_macro";
      ["title"] = "Fisch Macro";
      ["subtitle"] = "matcha";
      ["size"] = {822, 640},
      ["columns"] = 2,
      ["avatar"] = false;
            ["toggleKey"] = "P";
      ["config"] = "fisch_macro.json";
      ["folder"] = "UI/fisch_macro",
      ["inputGuard"] = function()
        local H, r = Z["probe"]()
        return r
      end;
      ["captureInput"] = function()
        return not p["running"]
      end,
      ["onUnload"] = function()
        pcall(
          function()
            i(false)
          end
        )
        pcall(
          function()
            Sn["setEnabled"](false)
          end
        )
        pcall(
          function()
            FischMacro["unload"]()
          end
        )
      end
    }
  )
  FischMacro["lib"] = F
  do
    local H = F["Refresh"]
    local function r(H)
      if not H or not H["parts"] then
        return
      end
      for H, r in ipairs(H["parts"]) do
        r["cc"] = nil
      end
      for r = (H["_fischCachedParts"] or 0) + 1, #H["parts"], 1 do
        local c = H["parts"][r]
        local m, S, U, v = c["o"], {}, {}, {}
        c["o"] = setmetatable(
          {},
          {
            ["__index"] = function(H, r)
              if r == "__native" then
                return m
              end
              if r == "__drop" then
                return function(H)
                  S[H] = nil
                  U[H] = nil
                end
              end
              local c = S[r]
              if c ~= nil then
                return c
              end
              local X = m[r]
              if type(X) ~= "function" then
                return X
              end
              if not v[r] then
                v[r] = function(H, ...)
                  return X(m, ...)
                end
              end
              return v[r]
            end;
            ["__newindex"] = function(H, r, c)
              if r == "Color" then
                m[r] = c
                return
              end
              if S[r] == c then
                return
              end
              local v = r == "Position" or r == "Size" or r == "From" or r == "To"
              local X, n
              if v and (c ~= nil and type(c) ~= "number") then
                X, n = c["X"], c["Y"]
                local H = U[r]
                if H and (H[1] == X and H[2] == n) then
                  return
                end
              end
              m[r] = c
              S[r] = c
              U[r] = X and ({X; n}) or nil
            end
          }
        )
      end
      H["_fischCachedParts"] = #H["parts"]
    end
    if type(H) == "function" then
      F["Refresh"] = function(c)
        r(c["chrome"])
        for H, c in ipairs(c["sections"] or ({})) do
          r(c["h"])
          for H, c in ipairs(c["tabs"]) do
            r(c["item"])
          end
        end
        for H, c in ipairs(c["tabs"] or ({})) do
          for H, c in ipairs(c["groups"]) do
            r(c["holder"])
          end
        end
        return H(c)
      end
    end
  end
  do
    local H, r = F, f
    local c = H["Refresh"]
    local m
    if r["_fischMouseBase"] then
      r["_mouse"] = r["_fischMouseBase"]
      r["_fischMouseBase"] = nil
    end
    local function S(H)
      local r, c = pcall(
        function()
          return H["__native"]
        end
      )
      return r and c or H
    end
    local function U(H)
      pcall(
        function()
          local r = H["__drop"]
          if r then
            r("Position")
            r("From")
            r("To")
          end
        end
      )
    end
    local function v()
      if not H["chrome"] or not H["sections"] or not H["tabs"] then
        return nil
      end
      local c = {
        ["x"] = H["x"];
        ["y"] = H["y"],
        ["scale"] = H["scale"],
        ["style"] = r["_sv"];
        ["drawings"] = {},
        ["holders"] = {}
      }
      local function m(H)
        if not H or not H["shown"] then
          return
        end
        c["holders"][#c["holders"] + 1] = {["hd"] = H, ["x"] = H["x"]; ["y"] = H["y"]; ["top"] = H["clipTop"], ["bottom"] = H["clipBot"]}
        for H, r in ipairs(H["parts"] or ({})) do
          if r["vis"] then
            local H = {["object"] = r["o"]; ["native"] = S(r["o"]), ["line"] = r["kind"] == "line"}
            local m = H["line"] and r["o"]["From"] or r["o"]["Position"]
            if not m or not q(m["X"]) or not q(m["Y"]) then
              return false
            end
            H["x"], H["y"] = m["X"], m["Y"]
            if H["line"] then
              local c = r["o"]["To"]
              if not c or not q(c["X"]) or not q(c["Y"]) then
                return false
              end
              H["x2"], H["y2"] = c["X"], c["Y"]
            end
            c["drawings"][#c["drawings"] + 1] = H
          end
        end
        return true
      end
      if m(H["chrome"]) == false then
        return nil
      end
      for H, r in ipairs(H["sections"]) do
        if m(r["h"]) == false then
          return nil
        end
        for H, r in ipairs(r["tabs"]) do
          if m(r["item"]) == false then
            return nil
          end
        end
      end
      for H, r in ipairs(H["tabs"]) do
        for H, r in ipairs(r["groups"]) do
          if m(r["holder"]) == false then
            return nil
          end
        end
      end
      return c
    end
    if type(c) == "function" then
      local S
      local function X(H)
        return S and (H["visible"] and (H["scale"] == S["scale"] and (r["_sv"] == S["style"] and (H["W"] == S["width"] and (H["H"] == S["height"] and (H["active"] == S["tab"] and (H["scroll"] == S["scroll"] and (H["query"] == S["query"] and not H["_resizing"]))))))))
      end
      H["Refresh"] = function(H)
        local D = r["_drag"]
        if X(H) and (D and (D["win"] == H and (m or H["x"] ~= S["x"] or H["y"] ~= S["y"]))) then
          m = true
          FischMacro["menuDragging"] = true
          local r, c = H["x"] - S["x"], H["y"] - S["y"]
          if r == S["dx"] and c == S["dy"] then
            return
          end
          local U = os["clock"]()
          if U - (S["lastMoveAt"] or 0) < .016 then
            H["_dirty"] = true
            return
          end
          S["lastMoveAt"] = U
          local v = pcall(
            function()
              for H, m in ipairs(S["holders"]) do
                local S = m["hd"]
                S["x"], S["y"] = m["x"] + r, m["y"] + c
                if m["top"] then
                  S["clipTop"], S["clipBot"] = m["top"] + c, m["bottom"] + c
                end
              end
              for H, m in ipairs(S["drawings"]) do
                local S = m["native"]
                if m["line"] then
                  S["From"] = Vector2["new"](m["x"] + r, m["y"] + c)
                  S["To"] = Vector2["new"](m["x2"] + r, m["y2"] + c)
                else
                  S["Position"] = Vector2["new"](m["x"] + r, m["y"] + c)
                end
              end
            end
          )
          if v then
            S["dx"], S["dy"] = r, c
            H["_dirty"] = true
            return
          end
        end
        if m and S then
          for H, r in ipairs(S["drawings"]) do
            U(r["object"])
          end
        end
        m = nil
        FischMacro["menuDragging"] = false
        c(H)
        local A, Y = pcall(v)
        S = A and Y or nil
        if S then
          S["width"], S["height"], S["tab"] = H["W"], H["H"], H["active"]
          S["scroll"], S["query"] = H["scroll"], H["query"]
        end
      end
    end
  end
  local function H(H, r, c, m)
    return H:AddToggle(
      {
        ["text"] = c:lower();
        ["flag"] = r;
        ["default"] = Settings[r];
        ["callback"] = function(H)
          Settings[r] = H
          if m then
            m(H)
          end
        end
      }
    )
  end
  local function r(H, r, c, m, S, U, v)
    return H:AddSlider(
      {
        ["text"] = c:lower(),
        ["flag"] = r;
        ["default"] = Settings[r];
        ["step"] = 10 ^ (-(U or 0)),
        ["min"] = m,
        ["max"] = S,
        ["callback"] = function(H)
          Settings[r] = H
          if v then
            v(H)
          end
        end
      }
    )
  end
  local function S(H, r, c, m)
    return H:AddToggle(
      {
        ["text"] = c:lower(),
        ["flag"] = "eng_" .. r,
        ["default"] = Z["CONFIG"][r];
        ["callback"] = function(H)
          Z["CONFIG"][r] = H
          if m then
            m(H)
          end
        end
      }
    )
  end
  local function v(H, r, c, m, S, U, v)
    return H:AddSlider(
      {
        ["text"] = c:lower(),
        ["flag"] = "eng_" .. r,
        ["default"] = Z["CONFIG"][r],
        ["step"] = 10 ^ (-(U or 0));
        ["min"] = m;
        ["max"] = S;
        ["callback"] = function(H)
          Z["CONFIG"][r] = H
          if v then
            v(H)
          end
        end
      }
    )
  end
  local function X(H, r, c, m, S, U)
    return H:AddSlider(
      {
        ["text"] = c:lower();
        ["flag"] = "tune_" .. r,
        ["default"] = Z["TUNING"][r],
        ["step"] = 10 ^ (-(U or 0)),
        ["min"] = m,
        ["max"] = S;
        ["callback"] = function(H)
          Z["TUNING"][r] = H
        end
      }
    )
  end
  local A = {}
  A["main"] = F:AddTab("main", "fishing")
  A["appraiser"] = F:AddTab("appraiser", "fishing")
  A["cast"] = F:AddTab("cast", "fishing")
  A["reel"] = F:AddTab("reel", "fishing")
  A["minigames"] = F:AddTab("minigames", "fishing")
  A["esp"] = F:AddTab("esp", "world")
  A["teleport"] = F:AddTab("teleport", "world")
  A["treasure"] = F:AddTab("treasure", "world")
  A["accessories"] = F:AddTab("accessories", "world")
  A["hybrid"] = F:AddTab("hybrid", "world")
  A["webhook"] = F:AddTab("webhook", "hub")
  A["settings"] = F:AddSettingsTab("settings", "hub")
  do
    local c = A["webhook"]:AddGroup("webhook setup", 1)
    c:AddLabel({["text"] = "edit Matcha/workspace/webhook.txt in Notepad"})
    c:AddLabel({["text"] = "set webhook_url and discord_user_id; save and reload"})
    c:AddToggle(
      {
        ["text"] = "enable webhook",
        ["default"] = false;
        ["callback"] = function(H)
          FischMacro["webhook"]["setEnabled"](H)
        end
      }
    )
    c:AddButton(
      {
        ["text"] = "reload webhook.txt",
        ["callback"] = function()
          FischMacro["webhook"]["reload"]()
          notify(FischMacro["webhook"]["status"], "webhook", 4)
        end
      }
    )
    c:AddButton(
      {
        ["text"] = "send test report",
        ["callback"] = function()
          FischMacro["webhook"]["enqueue"]("test", "test")
        end
      }
    )
    FischMacro["webhook"]["label"] = c:AddLabel({["text"] = FischMacro["webhook"]["status"]})
    local m = A["webhook"]:AddGroup("reports", 2)
    H(m, "webhook_updates", "Periodic session reports")
    r(
      m,
      "webhook_minutes",
      "Update interval (minutes)",
      1,
      120,
      0,
      function()
        FischMacro["webhook"]["nextAt"] = nil
      end
    )
    H(m, "webhook_events", "Auto fish start / stop reports")
    H(m, "webhook_disconnect", "Disconnect alerts")
    H(m, "webhook_avatar", "Include Roblox avatar")
    m:AddLabel({["text"] = "disconnect ping user ID is read from webhook.txt"})
  end
  do
    local H, r, m = false, 0, nil
    local S = A["hybrid"]:AddGroup("hammyshork auto feed  (credits too cirus)", 1)
    S:AddToggle(
      {
        ["text"] = "feed";
        ["flag"] = "hybrid_auto_feed",
        ["default"] = false,
        ["save"] = false,
        ["callback"] = function(c)
          H = c and true or false
          r = tick() + .5
          m = nil
        end
      }
    )
    FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          if FischMacro["dead"] or not H then
            return
          end
          local c = tick()
          if c < r then
            return
          end
          r = c + .5
          local S, U = pcall(
            function()
              game["ReplicatedStorage"]["packages"]["Net"]["RE/Hammyshork/TryFeed"]:FireServer(nil)
            end
          )
          if S then
            m = nil
          elseif m ~= tostring(U) then
            m = tostring(U)
          end
        end
      )
    )
  end
  do
    local H = {"FishChow", "GuppiesBest"; "SplashSnacks"}
    local r, m = false, 300
    local S, U, v, X, D = 1, "buy", 0, nil, nil
    local Y = A["hybrid"]:AddGroup("auto bait (credits to b9ndage)", 2)
    Y:AddToggle(
      {
        ["text"] = "auto buy and use food",
        ["flag"] = "hybrid_aquarium_food",
        ["default"] = false,
        ["save"] = false,
        ["callback"] = function(H)
          r = H and true or false
          S, U, v, X, D = 1, "buy", tick(), nil, nil
        end
      }
    )
    Y:AddSlider(
      {
        ["text"] = "food cycle interval (minutes)",
        ["flag"] = "hybrid_food_interval";
        ["min"] = 1;
        ["max"] = 60,
        ["step"] = 1;
        ["default"] = 5,
        ["suffix"] = " min";
        ["callback"] = function(H)
          m = math["max"](1, tonumber(H) or 5) * 60
          if X then
            v = X + m
          end
        end
      }
    )
    FischMacro["track"](
      RunService["Heartbeat"]:Connect(
        function()
          if FischMacro["dead"] or not r then
            return
          end
          local c = tick()
          if c < v then
            return
          end
          if U == "advance" then
            S = S + 1
            if S > #H then
              S, U, X, v = 1, "buy", c, c + m
              return
            end
            U = "buy"
          end
          X = nil
          v = c + .5
          local A, Y = pcall(
            function()
              local r = game["ReplicatedStorage"]["packages"]["Net"]
              local c = U == "buy" and "RE/PersonalAquarium/PurchaseFishFood" or "RE/PersonalAquarium/ActivateFishFood"
              r[c]:FireServer(H[S])
            end
          )
          if A then
            D = nil
            U = U == "buy" and "activate" or "advance"
          elseif D ~= tostring(Y) then
            D = tostring(Y)
          end
        end
      )
    )
  end
  local Y = A["main"]
  local b = Y:AddGroup("status", 1)
  local V = b:AddLabel({["text"] = "idle"})
  b:AddToggle(
    {
      ["text"] = "status overlay";
      ["flag"] = "status_overlay",
      ["default"] = Settings["status_overlay"],
      ["callback"] = function(H)
        FischMacro["statusOverlay"]["setEnabled"](H)
      end
    }
  )
  local y = Y:AddGroup("macro", 1)
  z = y:AddToggle(
    {
      ["text"] = "auto fish",
      ["default"] = false;
      ["callback"] = function(H)
        if not W then
          i(H)
        end
      end
    }
  )
  z:AddKeybind({["flag"] = "autofish_key"; ["default"] = "F1", ["notify"] = false})
  y:AddButton(
    {
      ["text"] = "reset counters";
      ["callback"] = function()
        p["caught"] = 0
        p["lost"] = 0
        p["timeouts"] = 0
        p["recoveries"] = 0
        FischMacro["statusOverlay"]["reset"]()
      end
    }
  )
  do
    local H = FischMacro["appraiser"]
    local r = A["appraiser"]
    FischMacro["appraiser"]["tab"] = r
    local c = r:AddGroup("auto appraise", 1)
    H["autoToggle"] = c:AddToggle(
      {
        ["text"] = "auto appraise",
        ["flag"] = "appraise_auto";
        ["default"] = false,
        ["save"] = false,
        ["callback"] = function(r)
          H["setEnabled"](r)
        end
      }
    )
    H["autoToggle"]:AddKeybind({["flag"] = "appraise_auto_key"; ["default"] = "F4"; ["mode"] = "toggle"})
    c:AddToggle(
      {
        ["text"] = "auto teleport to Moosewood",
        ["flag"] = "appraise_auto_teleport";
        ["default"] = H["autoTeleport"],
        ["callback"] = function(r)
          H["autoTeleport"] = r == true
        end
      }
    )
    c:AddLabel({["text"] = "turn teleport off to use the appraiser beside you"})
    c:AddSlider(
      {
        ["text"] = "delay between appraisals";
        ["flag"] = "appraise_delay";
        ["min"] = .1,
        ["max"] = 3,
        ["step"] = .05,
        ["default"] = H["delay"];
        ["suffix"] = "s",
        ["callback"] = function(r)
          H["delay"] = r
        end
      }
    )
    c:AddSlider(
      {
        ["text"] = "press hold";
        ["flag"] = "appraise_press_hold";
        ["min"] = .03;
        ["max"] = .3;
        ["step"] = .01,
        ["default"] = H["pressHold"],
        ["suffix"] = "s";
        ["tooltip"] = "how long each click stays down. raise this if clicks stop registering.",
        ["callback"] = function(r)
          H["pressHold"] = r
        end
      }
    )
    c:AddToggle(
      {
        ["text"] = "unlimited rolls",
        ["flag"] = "appraise_unlimited",
        ["default"] = H["unlimited"],
        ["callback"] = function(r)
          H["unlimited"] = r == true
        end
      }
    )
    c:AddSlider(
      {
        ["text"] = "maximum rolls per run",
        ["flag"] = "appraise_max_rolls",
        ["min"] = 1,
        ["max"] = 5000,
        ["step"] = 1,
        ["default"] = H["maxRolls"];
        ["callback"] = function(r)
          H["maxRolls"] = math["max"](1, math["floor"](tonumber(r) or 100))
        end
      }
    )
    c:AddSlider(
      {
        ["text"] = "keep C$ reserve",
        ["flag"] = "appraise_reserve";
        ["min"] = 0;
        ["max"] = 100000000;
        ["step"] = 1000,
        ["default"] = H["reserve"];
        ["callback"] = function(r)
          H["reserve"] = math["max"](0, tonumber(r) or 0)
        end
      }
    )
    c:AddLabel({["text"] = "hold a fish; no targets rolls until the limit"})
    local m = r:AddGroup("size", 1)
    m:AddLabel({["text"] = "leave all off to accept any size"; ["dim"] = true})
    H["sizeToggles"] = {}
    for r, c in ipairs(H["sizeNames"]) do
      local S = c
      H["sizeToggles"][S] = m:AddToggle(
        {
          ["text"] = S:lower(),
          ["flag"] = "appraise_size_" .. S;
          ["default"] = false,
          ["callback"] = function(r)
            H["filters"]["sizes"][S] = r and true or false
          end
        }
      )
    end
    local S = r:AddGroup("mutations", 1)
    S:AddLabel({["text"] = "selected mutations must match."})
    local U = {}
    for H, r in ipairs(H["mutationNames"]) do
      U[#U + 1] = r:lower()
    end
    H["mutDropdown"] = S:AddDropdown(
      {
        ["text"] = "mutations",
        ["flag"] = "appraise_mutations",
        ["values"] = U;
        ["multi"] = true,
        ["default"] = {};
        ["callback"] = function(r)
          H["setMutationSelection"](r)
        end
      }
    )
    local v = r:AddGroup("status", 2)
    H["statusLabel"] = v:AddLabel({["text"] = "status: idle"})
    H["rollLabel"] = v:AddLabel({["text"] = "rolls: 0 this run / 0 total"})
    H["spentLabel"] = v:AddLabel({["text"] = "total spent: C$ 0"})
    v:AddButton(
      {
        ["text"] = "reset appraisal totals",
        ["callback"] = function()
          if H["enabled"] then
            notify("stop auto appraise before resetting totals.", "", 3)
            return
          end
          H["count"], H["runCount"], H["spent"], H["spentKnown"] = 0, 0, 0, true
          H["_uiAt"] = -1
          H["updateStatus"](tick())
        end
      }
    )
    local X = r:AddGroup("quality", 2)
    H["qualityToggles"] = {}
    for r, c in ipairs(H["qualityNames"]) do
      local m = c
      H["qualityToggles"][m] = X:AddToggle(
        {
          ["text"] = m:lower(),
          ["flag"] = "appraise_quality_" .. m,
          ["default"] = false,
          ["callback"] = function(r)
            H["filters"]["qualities"][m] = r and true or false
          end
        }
      )
    end
    local D = r:AddGroup("advanced", 2)
    H["customBox"] = D:AddTextbox(
      {
        ["text"] = "custom mutation",
        ["flag"] = "appraise_custom_mutation",
        ["placeholder"] = "e.g. frozen";
        ["save"] = false
      }
    )
    D:AddButton(
      {
        ["text"] = "save mutation";
        ["callback"] = function()
          local r = H["customBox"]:Get()
          if r and tostring(r) ~= "" then
            H["addCustomMutation"](r)
            pcall(
              function()
                f:Notify({["title"] = "saved"; ["text"] = tostring(r):lower(); ["duration"] = 2})
              end
            )
          end
        end
      }
    )
    local Y = r:AddGroup("controls", 2)
    Y:AddButton(
      {
        ["text"] = "reset filters",
        ["callback"] = function()
          for H, r in pairs(H["sizeToggles"]) do
            pcall(
              function()
                r:Set(false)
              end
            )
          end
          for H, r in pairs(H["qualityToggles"]) do
            pcall(
              function()
                r:Set(false)
              end
            )
          end
          pcall(
            function()
              H["mutDropdown"]:Set({})
            end
          )
          pcall(
            function()
              H["customBox"]:Set("")
            end
          )
          H["filters"]["sizes"] = {}
          H["filters"]["qualities"] = {}
          H["filters"]["custom"] = {}
          H["dropSel"] = {}
          H["rebuildMutations"]()
          notify("appraise filters cleared.", "", 2)
        end
      }
    )
  end
  local B = Y:AddGroup("mode", 2)
  B:AddDropdown(
    {
      ["text"] = "mode",
      ["flag"] = "eng_mode",
      ["values"] = {"rod", "spear", "gun"};
      ["default"] = tostring(Z["modeLabel"](Z["CONFIG"]["mode"])):lower(),
      ["callback"] = function(H)
        local r = tostring(H or "Rod"):lower()
        for H, c in ipairs(Z["MODES"]) do
          if c == r then
            if Z["CONFIG"]["mode"] ~= r and p["running"] then
              i(false)
            end
            pcall(Z["setMode"], H)
            break
          end
        end
      end
    }
  )
  do
    local c = Y:AddGroup("instant reel", 2)
    local m = c:AddToggle(
      {
        ["text"] = "enable instant reel";
        ["default"] = false,
        ["badge"] = "!",
        ["callback"] = function(H)
          Sn["setEnabled"](H)
        end
      }
    )
    m:AddKeybind({["flag"] = "instant_reel_key", ["default"] = "F2"; ["mode"] = "toggle", ["notify"] = false})
    r(c, "instant_reel_speed", "Instant reel speed", 1, 10000)
    H(c, "instant_reel_full_bar", "Full reel bar")
    local S
    S = c:AddToggle(
      {
        ["text"] = "resize control bar",
        ["default"] = false;
        ["save"] = false;
        ["callback"] = function(H)
          if not Sn["setControlBar"](H) and S then
            S:Set(false)
          end
        end
      }
    )
    S:AddKeybind({["flag"] = "control_bar_key", ["default"] = "F3"; ["mode"] = "toggle"; ["notify"] = false})
    c:AddSlider(
      {
        ["text"] = "control bar size";
        ["flag"] = "control_bar_size";
        ["min"] = 1,
        ["max"] = 100;
        ["step"] = 1,
        ["default"] = Settings["control_bar_size"],
        ["suffix"] = "%";
        ["callback"] = function(H)
          Settings["control_bar_size"] = tonumber(H) or 50
        end
      }
    )
  end
  local w = Y:AddGroup("auto legit", 2)
  local s = FischMacro["autoLegit"]
  w:AddToggle(
    {
      ["text"] = "enable auto legit",
      ["flag"] = "auto_legit_enabled";
      ["default"] = false,
      ["callback"] = function(H)
        s["enabled"] = H == true
      end
    }
  )
  w:AddToggle(
    {
      ["text"] = "stop fishing when nearby";
      ["flag"] = "auto_legit_stop",
      ["default"] = false,
      ["callback"] = function(H)
        s["stop"] = H == true
      end
    }
  )
  w:AddSlider(
    {
      ["text"] = "detection distance",
      ["flag"] = "auto_legit_distance";
      ["min"] = 10,
      ["max"] = 2000,
      ["default"] = 100;
      ["step"] = 10,
      ["suffix"] = " studs";
      ["callback"] = function(H)
        s["distance"] = tonumber(H) or 100
      end
    }
  )
  s["label"] = w:AddLabel({["text"] = "nearest player: -- | auto legit: off"})
  local g = A["cast"]
  local L = g:AddGroup("casting", 1)
  local u
  u = L:AddDropdown(
    {
      ["text"] = "cast mode",
      ["flag"] = "eng_castMode",
      ["values"] = {"short", "long"; "custom", "hybrid"};
      ["default"] = tostring(Z["CONFIG"]["castMode"]),
      ["callback"] = function(H)
        local r = tostring(H or "short"):lower()
        if r ~= "short" and (r ~= "long" and (r ~= "custom" and r ~= "hybrid")) then
          return
        end
        if r == "hybrid" then
          local H, c, m = pcall(
            function()
              return Z["getAF"]()["hybridAccess"]()
            end
          )
          if not H or c ~= true then
            notify("Hybrid unavailable: " .. tostring(H and m or c), "", 6)
            if u and Z["CONFIG"]["castMode"] ~= r then
              u:Set(Z["CONFIG"]["castMode"])
            end
            return
          end
        end
        if Z["CONFIG"]["castMode"] == r then
          return
        end
        Z["CONFIG"]["castMode"] = r
        local c = Z["afBuilt"]()
        if c then
          c["castModeChanged"]()
        end
      end
    }
  )
  L:AddDropdown(
    {
      ["text"] = "hybrid cast style",
      ["flag"] = "eng_hybridCastStyle";
      ["values"] = {"Normal"; "Short"; "Perfect"};
      ["default"] = Z["CONFIG"]["hybridCastStyle"];
      ["callback"] = function(H)
        if H == "Normal" or H == "Short" or H == "Perfect" then
          Z["CONFIG"]["hybridCastStyle"] = H
        end
      end
    }
  )
  v(L, "hybridCastPower", "Hybrid normal cast power %", 1, 100, 1)
  v(L, "castShortHoldMs", "Short mode: hold time (ms)", 50, 2000)
  v(L, "castPowerCustom", "Custom mode: release at power %", 1, 100, 1)
  v(L, "castTimeoutMs", "Cast / bite timeout (ms)", 5000, 30000)
  v(L, "noShakeTimeoutMs", "No shake prompt: re-equip after (ms)", 2000, 30000)
  S(L, "castOnTimeout", "Recast on timeout")
  v(L, "postCastDelayMs", "Post-cast delay (ms)", 0, 1000)
  v(L, "shakeIntervalMs", "Shake interval (ms)", 5, 200)
  local I = g:AddGroup("equip", 2)
  I:AddTextbox(
    {
      ["text"] = "rod hotbar key";
      ["flag"] = "eng_equipKey_v2",
      ["default"] = tostring(Z["CONFIG"]["equipKey"]);
      ["maxLength"] = 1;
      ["callback"] = function(H)
        H = tostring(H or ""):gsub("%s", "")
        if H ~= "" then
          Z["CONFIG"]["equipKey"] = H:sub(1, 1):upper()
        end
      end
    }
  )
  local h = A["reel"]
  local M = h:AddGroup("catch options", 1)
  H(M, "instant_reel_non_perfect", "Force non-perfect catch")
  local e = h:AddGroup("controller tuning", 1)
  X(e, "ProportionalGain", "Proportional gain", 0, 2, 2)
  X(e, "DerivativeGain", "Derivative gain (fish velocity)", 0, 2, 2)
  X(e, "VelocityDamping", "Bar velocity damping", 0, 100, 0)
  X(e, "NeutralDutyCycle", "Neutral duty cycle", 0, 1, 2)
  local G = h:AddGroup("prediction", 2)
  X(G, "PredictionStrength", "Prediction strength", 0, 20, 1)
  X(G, "Resilience", "Resilience (reduces prediction)", 0, 1, 2)
  X(G, "CloseThreshold", "Close threshold", 0, .1, 3)
  X(G, "EdgeBoundary", "Edge boundary", 0, .3, 3)
  local C = h:AddGroup("catch detection", 2)
  v(C, "completionThreshold", "Count as caught at progress % >=", 50, 100, 1)
  do
    local H, r
    local function m()
      if _G["StellarwaveMelodyGUI"] and _G["StellarwaveMelodyGUI"]["Stop"] then
        _G["StellarwaveMelodyGUI"]["Stop"]()
      end
      local c = {
        ["version-9ac8595712b447a7"] = {["image"] = 2520; ["width"] = 252; ["height"] = 256},
        ["version-5a21b87bbc2641cf"] = {["image"] = 2472; ["width"] = 252, ["height"] = 256},
        ["version-f0ea5da9412f4e35"] = {["image"] = 2472; ["width"] = 252, ["height"] = 256},
        ["version-4ea8e85481e34f46"] = {["image"] = 2472, ["width"] = 252, ["height"] = 256},
        ["version-2c6fd5e09aaf4cfa"] = {["image"] = 1648, ["width"] = 252; ["height"] = 256}
      }
      local m = c[getrbxversion()]
      local S = {
        ["enabled"] = false;
        ["running"] = true;
        ["status"] = "Paused";
        ["clicks"] = 0,
        ["rounds"] = 0;
        ["pending"] = nil
      }
      _G["StellarwaveMelodyGUI"] = S
      local U = game:GetService("Players")["LocalPlayer"]
      local v = game:GetService("RunService")
      local X = workspace:FindFirstChildOfClass("Camera")
      local n = {
        "Aries";
        "Taurus";
        "Gemini";
        "Cancer",
        "Leo";
        "Virgo";
        "Libra",
        "Scorpio",
        "Sagittarius";
        "Capricorn",
        "Aquarius";
        "Pisces"
      }
      local D = {
        "87713177367461";
        "79785331277449",
        "131660825899150";
        "112848958832289";
        "101622591206402";
        "134568966081333";
        "78633129282959",
        "85750329590074",
        "135640910512677";
        "118096235948723",
        "82332081547151",
        "131990023531922"
      }
      local A = {}
      for H, r in ipairs(D) do
        A["rbxassetid://" .. r] = H
      end
      local Y = {
        "78615873330926",
        "75916614515610";
        "137102149069772";
        "108545058510356";
        "77076733461222";
        "116766582686234",
        "127724456881024";
        "95450845021871",
        "133926737614096";
        "124096119354511",
        "117427549022143",
        "88719768153132"
      }
      local b = {
        "130939315604551";
        "84575963107742",
        "81333419167245";
        "70930759408491";
        "130947033369929";
        "136231273632010";
        "112406782852986",
        "103743166266245";
        "111864319608568";
        "70892638473203";
        "84349828789359",
        "96111309044382"
      }
      for H, r in ipairs(Y) do
        A["rbxassetid://" .. r] = H
      end
      for H, r in ipairs(b) do
        A["rbxassetid://" .. r] = H
      end
      local V = m ~= nil
      local function y()
        if not H then
          return
        end
        local c = os["clock"]()
        if c - (S["uiAt"] or 0) < .4 then
          return
        end
        S["uiAt"] = c
        local m = ("status: " .. S["status"]):lower()
        local U = ("clicks: " .. S["clicks"] .. "   sequences sent: " .. S["rounds"]):lower()
        if m ~= S["lastStatusText"] then
          H:SetText(m)
          S["lastStatusText"] = m
        end
        if U ~= S["lastCountText"] then
          r:SetText(U)
          S["lastCountText"] = U
        end
      end
      local function B(H)
        local r = H["AbsoluteSize"]
        if r and (r["X"] > 0 and r["Y"] > 0) then
          return r["X"], r["Y"]
        end
        if not V then
          return 0, 0
        end
        local c = P(H)
        if not c then
          return 0, 0
        end
        return N(c + m["width"]), N(c + m["height"])
      end
      local function w(H)
        if not H or not V then
          return nil
        end
        local r = P(H)
        local c = r and a(r + m["image"]) or nil
        if not c or c < 65536 or c >= 1.4073748835533e+014 then
          return nil
        end
        local S, U = pcall(memory_read, "string", c, 64)
        if not S or type(U) ~= "string" then
          return nil
        end
        local v = U and (string["match"](U, "rbxassetid://(%d+)") or string["match"](U, "[?&]id=(%d+)"))
        return v and "rbxassetid://" .. v or nil
      end
      local function q()
        if S["pressed"] then
          mouse1release()
          S["pressed"] = false
        end
      end
      function S.SetEnabled(H)
        q()
        S["pending"] = nil
        S["enabled"] = H and V
        S["status"] = S["enabled"] and "Waiting for symbols" or "Paused"
        if not V then
          S["status"] = "Roblox updated - reader needs updating"
        end
        y()
      end
      function S.Stop()
        S["running"] = false
        S["enabled"] = false
        q()
        S["status"] = "Unloaded"
        if S["connection"] then
          S["connection"]:Disconnect()
        end
        y()
      end
      local J, Q = 0, 0
      local function O(H)
        local r, c = H, 0
        while r and c < 12 do
          local H, m = pcall(
            function()
              return r["Visible"]
            end
          )
          if H and m == false then
            return false
          end
          local S, v = pcall(
            function()
              return r["Enabled"]
            end
          )
          if S and v == false then
            return false
          end
          r = r["Parent"]
          c = c + 1
          if r == U["PlayerGui"] then
            break
          end
        end
        return true
      end
      local function s(H)
        local r, c, m, S, U = pcall(
          function()
            local r, c = B(H)
            local m = H["AbsolutePosition"]
            return r, c, m["X"], m["Y"]
          end
        )
        if r and S then
          return c, m, S, U
        end
        return 0, 0, nil, nil
      end
      local function g(H)
        local r = {}
        for c = 1, 12, 1 do
          if H[c] then
            r[#r + 1] = tostring(c)
          end
        end
        return table["concat"](r, ",")
      end
      local function R(H, r, c, m)
        local U = false
        for H = 1, 12, 1 do
          local r = m[H]
          if r then
            local H, c, m = s(r)
            if m and (H >= 8 and (c >= 8 and O(r))) then
              U = true
              break
            end
          end
        end
        if U then
          S["hiddenSince"] = nil
        else
          S["hiddenSince"] = S["hiddenSince"] or H
          if H - S["hiddenSince"] > .3 then
            S["known"] = nil
            S["complete"] = false
            S["next"] = nil
            q()
            S["pending"] = nil
          end
          S["status"] = "Waiting for symbols to reappear"
          return
        end
        local v, D = {}, 13
        for H = 1, 12, 1 do
          local r = m[H]
          if r then
            v[H] = tostring(r["Address"])
            if H < D then
              D = H
            end
          end
        end
        local A = false
        if S["complete"] and H - (S["lastPosAt"] or 0) >= .05 then
          S["lastPosAt"] = H
          local r, c, U = S["lastPos"] or ({}), {}, 0
          for H = 1, 12, 1 do
            local S = m[H]
            if S then
              local m, v, X, n = s(S)
              if X and (m >= 8 and v >= 8) then
                local S, D = X + m / 2, n + v / 2
                c[H] = {["x"] = S, ["y"] = D}
                local A = r[H]
                if A and (math["abs"](A["x"] - S) > 100 or math["abs"](A["y"] - D) > 100) then
                  U = U + 1
                end
              end
            end
          end
          S["lastPos"] = c
          A = U >= 1
        end
        local Y = S["known"] == nil or A
        if S["known"] then
          for H, r in pairs(S["known"]) do
            local c = v[H]
            if c and c ~= r or not c and H >= (S["next"] or 1) then
              Y = true
              break
            end
          end
        end
        if Y then
          q()
          S["pending"] = nil
          S["next"] = D
          S["widths"] = {}
          S["maxW"] = {}
          S["stable"] = {}
          S["firstSeen"] = {}
          S["setStarted"] = H
          S["advancedAt"] = H
          S["complete"] = false
          S["lastPos"] = nil
          S["clickLog"] = {}
        end
        S["known"] = v
        if S["complete"] then
          S["status"] = "Sequence sent - waiting for shuffle"
          return
        end
        local b = S["next"] or D
        local a = m[b]
        if not a then
          S["status"] = "Waiting for " .. (n[b] or b) .. " | have " .. g(m) .. " | unmapped " .. tostring(S["unmapped"] or 0)
          return
        end
        local N, V, y, P = s(a)
        if not y then
          q()
          S["pending"] = nil
          S["status"] = "Waiting for " .. n[b] .. " (gone)"
          return
        end
        if (N < 8 or V < 8 or N > 260 or V > 260) and H - (S["advancedAt"] or H) > 1.5 then
          N, V = 40, 40
        end
        local B = {["X"] = y, ["Y"] = P}
        local w = X and X["ViewportSize"]
        local J = w and w["X"] or 1920
        local Q = w and w["Y"] or 1080
        local R, t = B["X"] + N / 2, B["Y"] + V / 2
        S["firstSeen"][b] = S["firstSeen"][b] or H
        S["maxW"][b] = math["max"](S["maxW"][b] or 0, N)
        S["widths"][b] = N
        local L = N >= 8 and (N <= 260 and (V >= 8 and (V <= 260 and (R > 2 and (t > 2 and (R < J - 2 and t < Q * .95))))))
        local Z = S["maxW"][b] > 0 and N < S["maxW"][b] * .55
        local f = L and H - (S["advancedAt"] or H) > .6
        if not f and not (L and not Z) then
          S["stable"][b] = nil
          q()
          S["pending"] = nil
          S["status"] = "Waiting for " .. n[b] .. (L and " (fading)" or " (off screen)")
          return
        end
        local F = S["stable"][b]
        if F and (math["abs"](F["x"] - R) <= 6 and (math["abs"](F["y"] - t) <= 6 and (math["abs"](F["w"] - N) <= 6 and math["abs"](F["h"] - V) <= 6))) then
          F["count"] = F["count"] + 1
        else
          F = {["x"] = R, ["y"] = t, ["w"] = N, ["h"] = V, ["count"] = 1}
          S["stable"][b] = F
        end
        local z = F["count"] >= 2 or H - S["firstSeen"][b] >= .15 or f
        if not z then
          q()
          S["pending"] = nil
          S["status"] = "Waiting for " .. n[b] .. " to appear"
          return
        end
        local W = S["pending"]
        if not W then
          if H < (S["nextClick"] or 0) then
            return
          end
          local r, c = math["floor"](R + .5), math["floor"](t + .5)
          mousemoveabs(r, c)
          S["pending"] = {
            ["at"] = H;
            ["phase"] = "hover";
            ["address"] = a["Address"],
            ["x"] = R;
            ["y"] = t,
            ["targetX"] = r,
            ["targetY"] = c
          }
          S["status"] = "Clicking " .. b .. "/12 - " .. n[b]
          return
        end
        if W["address"] ~= a["Address"] then
          q()
          S["pending"] = nil
          return
        end
        if W["phase"] == "hover" and H - W["at"] >= .01 then
          W["targetX"], W["targetY"] = math["floor"](R + .5), math["floor"](t + .5)
          mousemoveabs(W["targetX"] + 2, W["targetY"])
          mousemoveabs(W["targetX"], W["targetY"])
          W["phase"] = "ready"
          W["at"] = H
        elseif W["phase"] == "ready" then
          mouse1press()
          S["pressed"] = true
          W["phase"] = "press"
          W["at"] = H
        elseif W["phase"] == "press" and H - W["at"] >= .035 then
          q()
          W["phase"] = "settle"
          W["at"] = H
        elseif W["phase"] == "settle" and H - W["at"] >= .01 then
          S["clicks"] = S["clicks"] + 1
          S["pending"] = nil
          S["nextClick"] = H
          S["clickLog"] = S["clickLog"] or ({})
          S["clickLog"][#S["clickLog"] + 1] = {["x"] = W["targetX"], ["y"] = W["targetY"]}
          S["next"] = b + 1
          S["advancedAt"] = H
          if b == 12 then
            S["complete"] = true
            S["rounds"] = S["rounds"] + 1
          end
        end
      end
      local function t(H)
        local r = U:FindFirstChild("PlayerGui")
        local c = r and r:FindFirstChild("reel")
        local m = c and c:FindFirstChild("bar")
        local v = m and m:FindFirstChild("signContainer")
        if not v then
          q()
          S["pending"] = nil
          S["container"] = nil
          S["known"] = nil
          S["status"] = "Waiting for symbols"
          return
        end
        if S["container"] ~= v["Address"] then
          q()
          S["pending"] = nil
          S["container"] = v["Address"]
          S["known"] = nil
          S["next"] = 1
        end
        local X, n = {}, {}
        for H, r in ipairs(v:GetChildren()) do
          if string["match"](r["Name"], "^sign%d+$") then
            local H = r:FindFirstChild("baseSign")
            local c = w(H)
            local m = A[c]
            if m then
              X[m] = r
            else
              n[#n + 1] = {["v"] = r; ["id"] = c}
            end
          end
        end
        local D = S["next"]
        if D and (D <= 12 and not X[D]) then
          if S["missWant"] ~= D then
            S["missWant"] = D
            S["missSince"] = H
          end
          local r = {}
          for H, c in ipairs(n) do
            local m, U, v, X = s(c["v"])
            if v and (m >= 8 and U >= 8) then
              local H, n, D = v + m / 2, X + U / 2, false
              for r, c in ipairs(S["clickLog"] or ({})) do
                if math["abs"](c["x"] - H) < 45 and math["abs"](c["y"] - n) < 45 then
                  D = true
                  break
                end
              end
              if not D then
                r[#r + 1] = c
              end
            end
          end
          S["unmapped"] = #r
          if #r == 1 and H - (S["missSince"] or H) > .4 then
            local H = r[1]
            X[D] = H["v"]
            if H["id"] and S["warnedId"] ~= H["id"] then
              S["warnedId"] = H["id"]
            end
          end
        else
          S["missWant"] = nil
          S["unmapped"] = #n
        end
        if not next(X) then
          S["emptySince"] = S["emptySince"] or H
          if H - S["emptySince"] > 1 then
            S["known"] = nil
            S["complete"] = false
            q()
            S["pending"] = nil
          end
          S["status"] = "Waiting for symbol images"
          return
        end
        S["emptySince"] = nil
        S["symbols"] = X
        R(H, v, c, X)
      end
      S["connection"] = v["RenderStepped"]:Connect(
        function()
          if not S["running"] then
            return
          end
          local H = tick()
          if H - J < (S["enabled"] and .01 or .1) then
            return
          end
          J = H
          local r, c = pcall(
            function()
              local r = isrbxactive()
              if S["enabled"] and r then
                t(H)
              elseif not r then
                q()
                S["pending"] = nil
                if S["enabled"] then
                  S["status"] = "Paused - Roblox not focused"
                end
              end
              if H - Q >= .1 then
                Q = H
                y()
              end
            end
          )
          if not r then
            q()
            S["pending"] = nil
            S["known"] = nil
            S["complete"] = false
            S["lastError"] = tostring(c)
            S["status"] = "Error (retrying): " .. string["sub"](S["lastError"], 1, 60)
            if S["warnedErr"] ~= S["lastError"] then
              S["warnedErr"] = S["lastError"]
            end
            pcall(y)
          end
        end
      )
      S["SetEnabled"](false)
      y()
    end
    local X = {
      ["enabled"] = false;
      ["tolerance"] = 12;
      ["status"] = "off",
      ["notesSeen"] = 0,
      ["presses"] = 0,
      ["hitNotes"] = {},
      ["oldY"] = {};
      ["pendingHits"] = {}
    }
    local D, Y
    local b, V
    local function y()
      local H = os["clock"]()
      if H - (X["uiAt"] or 0) < .4 then
        return
      end
      X["uiAt"] = H
      local r = "status: " .. X["status"]:lower()
      local c = ("notes: %d   presses: %d"):format(X["notesSeen"], X["presses"])
      if D and r ~= b then
        D:SetText(r)
        b = r
      end
      if Y and c ~= V then
        Y:SetText(c)
        V = c
      end
    end
    local function B()
      local H = O()
      local r = J(H, "TranquilityRodRhythmGame") or J(H, "TranquilityRodRhythmGameUpsScroll")
      if not r then
        return nil, "waiting"
      end
      local c = J(r, "RhythmGame")
      if not c then
        return nil, "waiting for rhythm game"
      end
      local m = J(c, "LaneContainer")
      if not m then
        return nil, "waiting for lanes"
      end
      local S = {}
      for H = 1, 4, 1 do
        S[H] = J(m, "Lane" .. H)
        if not S[H] then
          return nil, "waiting for lane " .. H
        end
      end
      return {["root"] = c; ["lanes"] = S}, "active"
    end
    local function w(H)
      local r, c = pcall(
        function()
          local r = H["AbsolutePosition"]
          local c = H["AbsoluteSize"]
          if not r or type(r["Y"]) ~= "number" then
            return nil
          end
          local m = c and (c["Y"] and (c["Y"] > 0 and c["Y"] / 2)) or 0
          return r["Y"] + m
        end
      )
      if r and (type(c) == "number" and (c == c and math["abs"](c) < 100000)) then
        return c
      end
      return nil
    end
    local function q(H)
      local r, c = pcall(
        function()
          return string["find"](string["lower"](H["Name"]), "note", 1, true) ~= nil
        end
      )
      return r and c == true
    end
    local function s(H)
      local r, c = pcall(
        function()
          return H["Address"]
        end
      )
      return r and c or nil
    end
    local function g()
      if not t() then
        X["status"] = "paused - focus roblox"
        return
      end
      local H, r = B()
      X["status"] = r
      X["notesSeen"] = 0
      if not H then
        X["hitNotes"] = {}
        X["oldY"] = {}
        X["pendingHits"] = {}
        return
      end
      local c = {68; 70, 74; 75}
      for r = 1, 4, 1 do
        local m = J(H["root"], "KeyLabel" .. r)
        local S, U = pcall(
          function()
            return m and m["Text"]
          end
        )
        if not S then
          U = nil
        end
        if type(U) == "string" and U:match("^[A-Za-z]$") then
          c[r] = string["byte"](U:upper())
        end
      end
      local m = {}
      for r = 1, 4, 1 do
        local S = H["lanes"][r]
        local U = J(S, "Receptor")
        local v = U and w(U)
        local n, D = pcall(
          function()
            return S:GetDescendants()
          end
        )
        local A = n and D or Q(S)
        for H, S in ipairs(A) do
          if q(S) then
            X["notesSeen"] = X["notesSeen"] + 1
            local H = s(S)
            if H then
              m[H] = true
              local U = w(S)
              if U and v then
                local m = X["oldY"][H]
                if X["hitNotes"][H] and math["abs"](U - v) > 100 then
                  X["hitNotes"][H] = nil
                end
                if m and math["abs"](U - m) > 500 then
                  X["hitNotes"][H] = nil
                  X["pendingHits"][H] = nil
                end
                local S = X["pendingHits"][H]
                if S then
                  if math["abs"](U - v) <= 300 then
                    if T(c[S], 30) then
                      X["hitNotes"][H] = true
                      X["pendingHits"][H] = nil
                      X["presses"] = X["presses"] + 1
                    end
                  else
                    X["pendingHits"][H] = nil
                  end
                elseif not X["hitNotes"][H] then
                  local S = math["abs"](U - v) <= X["tolerance"]
                  local n = m ~= nil and (m - v) * (U - v) <= 0
                  if S or n then
                    if T(c[r], 30) then
                      X["hitNotes"][H] = true
                      X["presses"] = X["presses"] + 1
                    else
                      X["pendingHits"][H] = r
                    end
                  end
                end
                X["oldY"][H] = U
              end
            end
          end
        end
      end
      for H in pairs(X["hitNotes"]) do
        if not m[H] then
          X["hitNotes"][H] = nil
        end
      end
      for H in pairs(X["oldY"]) do
        if not m[H] then
          X["oldY"][H] = nil
        end
      end
      for H in pairs(X["pendingHits"]) do
        if not m[H] then
          X["pendingHits"][H] = nil
        end
      end
    end
    local function R(H)
      if not H then
        X["enabled"] = false
        if X["connection"] then
          X["connection"]:Disconnect()
          X["connection"] = nil
        end
        X["status"] = "off"
        X["notesSeen"] = 0
        X["presses"] = 0
        X["hitNotes"] = {}
        X["oldY"] = {}
        X["pendingHits"] = {}
        y()
        return
      end
      if type(keypress) ~= "function" or type(keyrelease) ~= "function" then
        X["status"] = "keypress/keyrelease unavailable"
        y()
        return
      end
      if FischMacro["dead"] then
        return
      end
      X["enabled"] = true
      X["status"] = "waiting"
      X["connection"] = FischMacro["track"](
        RunService["RenderStepped"]:Connect(
          function()
            if not X["enabled"] or FischMacro["dead"] then
              return
            end
            local H, r = pcall(g)
            if not H then
              X["enabled"] = false
              X["status"] = "error (see console)"
              if X["lastError"] ~= tostring(r) then
                X["lastError"] = tostring(r)
              end
              if X["connection"] then
                X["connection"]:Disconnect()
                X["connection"] = nil
              end
            end
            y()
          end
        )
      )
      y()
    end
    FischMacro["tranquilityStop"] = function()
      R(false)
    end
    local L = A["minigames"]
    local Z = L:AddGroup("spear", 2)
    v(Z, "stabIntervalMs", "Click interval (ms)", 0, 300)
    v(Z, "stabHoldMs", "Click hold (ms)", 0, 200)
    S(Z, "stabStartRight", "Start on right click")
    v(Z, "stabTimeoutMs", "Give up after (ms)", 5000, 120000)
    local f = L:AddGroup("gun", 2)
    v(f, "gunDelayMs", "Min gap between clicks (ms)", 0, 500)
    v(f, "gunSettleMs", "Settle after aiming (ms)", 0, 300)
    v(f, "gunHoldMs", "Click hold (ms)", 5, 200)
    local F = L:AddGroup("stellarwave melody", 1)
    H = F:AddLabel({["text"] = "status: ready"})
    r = F:AddLabel({["text"] = "clicks: 0   sequences sent: 0"})
    local z = F:AddToggle(
      {
        ["text"] = "auto symbols",
        ["flag"] = "stellarwave_symbols";
        ["default"] = false,
        ["callback"] = function(H)
          local r = rawget(_G, "StellarwaveMelodyGUI")
          if r and r["SetEnabled"] then
            r["SetEnabled"](H)
          end
        end
      }
    )
    z:AddKeybind({["flag"] = "stellarwave_symbols_key"; ["default"] = "F6", ["notify"] = false})
    m()
    local W = L:AddGroup("tranquility rod", 1)
    D = W:AddLabel({["text"] = "status: off"})
    Y = W:AddLabel({["text"] = "notes: 0   presses: 0"})
    local u = W:AddToggle(
      {
        ["text"] = "auto rhythm";
        ["flag"] = "tranquility_auto_rhythm",
        ["default"] = false;
        ["callback"] = R
      }
    )
    u:AddKeybind({["flag"] = "tranquility_auto_rhythm_key", ["default"] = "F5", ["notify"] = false})
    W:AddSlider(
      {
        ["text"] = "hit tolerance (pixels)",
        ["flag"] = "tranquility_hit_tolerance",
        ["default"] = X["tolerance"];
        ["step"] = 1,
        ["min"] = 1,
        ["max"] = 40,
        ["callback"] = function(H)
          X["tolerance"] = H
        end
      }
    )
    local p = {
      ["enabled"] = false;
      ["conn"] = nil,
      ["offset"] = nil;
      ["lastAddr"] = nil;
      ["center"] = 3;
      ["pinkCenter"] = 6;
      ["half"] = 18,
      ["leadMs"] = 30;
      ["lastPress"] = 0,
      ["prevA"] = nil;
      ["prevT"] = nil,
      ["presses"] = 0,
      ["calib"] = nil;
      ["status"] = "";
      ["lastDiff"] = nil;
      ["yellow"] = true;
      ["yellowHalf"] = 6;
      ["learn"] = false;
      ["samples"] = {};
      ["fWasDown"] = false,
      ["centerSlider"] = nil;
      ["scan"] = false;
      ["scanIdx"] = 1,
      ["scanList"] = {}
    }
    local I, h
    local function M(H)
      if I and H ~= p["status"] then
        p["status"] = H
        pcall(
          function()
            I:SetText(H)
          end
        )
      end
    end
    local function e()
      local H = getLocalPlayer() and getLocalPlayer():FindFirstChild("PlayerGui")
      local r = H and H:FindFirstChild("reel")
      local c = r and r:FindFirstChild("container")
      return c and c:FindFirstChild("disc")
    end
    local function G(H)
      local r, c = pcall(memory_read, "float", H)
      if r and (type(c) == "number" and (c == c and math["abs"](c) < 1000000)) then
        return c
      end
      return nil
    end
    local function C(H, r)
      local c = (H - r) % 360
      if c > 180 then
        c = c - 360
      end
      return c
    end
    local function i(H)
      local r = p["calib"]
      if not r or r["addr"] ~= H["Address"] then
        r = {["addr"] = H["Address"]; ["samples"] = {}, ["started"] = tick()}
        p["calib"] = r
      end
      if #r["samples"] > 0 and tick() - r["samples"][#r["samples"]]["t"] < .04 then
        return false
      end
      local c = {["t"] = tick()}
      for H = 0, 2048, 4 do
        c[H] = G(r["addr"] + H)
      end
      r["samples"][#r["samples"] + 1] = c
      if #r["samples"] < 12 then
        return false
      end
      for H = 0, 2032, 4 do
        local c, m, S = math["huge"], -math["huge"], true
        for r, U in ipairs(r["samples"]) do
          local v, X, n = U[H], U[H + 4], U[H + 8]
          if not v or not X or not n or math["abs"](v) > 1000 then
            S = false
            break
          end
          local D = math["rad"](v)
          local A, Y = math["sin"](D), math["cos"](D)
          local b = math["abs"](X - A) < .05 and math["abs"](n - Y) < .05 or math["abs"](X - Y) < .05 and math["abs"](n - A) < .05
          if not b then
            S = false
            break
          end
          if v < c then
            c = v
          end
          if v > m then
            m = v
          end
        end
        if S and m - c > 5 then
          p["offset"] = H
          p["calib"] = nil
          return true
        end
      end
      p["calib"] = nil
      return false
    end
    local function l()
      if not p["enabled"] or FischMacro["dead"] then
        return
      end
      if type(memory_read) ~= "function" then
        M("status: enable unsafe luau")
        return
      end
      if type(isrbxactive) == "function" and not isrbxactive() then
        return
      end
      local H = e()
      local r = H and H:FindFirstChild("notch")
      local c = H and H:FindFirstChild("highlight")
      if not r or not c then
        p["prevA"], p["prevT"] = nil, nil
        M("status: waiting for record")
        return
      end
      if not p["offset"] then
        M("status: calibrating...")
        i(r)
        return
      end
      local m = G(r["Address"] + p["offset"])
      local S = G(c["Address"] + p["offset"])
      if not m or not S then
        p["offset"] = nil
        return
      end
      local U = tick()
      if p["prevA"] == nil then
        p["prevA"], p["prevT"], p["vel"] = m, U, 0
      end
      local v = p["vel"] or 0
      if m ~= p["prevA"] then
        local H = U - p["prevT"]
        if H > .004 then
          local r = C(m, p["prevA"]) / H
          if math["abs"](r) < 1000 then
            v = v ~= 0 and v * .6 + r * .4 or r
          end
        end
        p["prevA"], p["prevT"], p["vel"] = m, U, v
      elseif U - p["prevT"] > .25 then
        v, p["vel"] = 0, 0
      end
      if math["abs"](v) < 20 then
        p["lastDiff"] = nil
        M("status: record idle")
        return
      end
      if p["learn"] then
        local H = type(iskeypressed) == "function" and iskeypressed(70) or false
        if H and not p["fWasDown"] then
          local H = C(m, S)
          local r = p["samples"]
          r[#r + 1] = H
          if #r > 8 then
            table["remove"](r, 1)
          end
          local c = 0
          for H, m in ipairs(r) do
            c = c + C(m, r[1])
          end
          local U = r[1] + c / #r
          if #r >= 3 then
            p["center"] = math["floor"](U + .5)
            if p["centerSlider"] then
              pcall(
                function()
                  p["centerSlider"]:SetValue(p["center"])
                end
              )
            end
            M(string["format"]("learned center %d (samples %d)", p["center"], #r))
          end
        end
        p["fWasDown"] = H
        if #p["samples"] < 3 then
          M("status: learning - press F on yellow")
        end
        return
      end
      M("status: tracking")
      local X
      if p["yellow"] then
        local H = c:FindFirstChild("crit")
        local r = H and G(H["Address"] + p["offset"])
        if r and math["abs"](r) <= 1000 then
          X = r
        end
      end
      local D = p["yellow"] and X and p["yellowHalf"] or p["half"]
      local A = nil
      if p["scan"] then
        if #p["scanList"] == 0 then
          for H = -48, 48, 6 do
            p["scanList"][#p["scanList"] + 1] = H
          end
        end
        A = p["scanList"][p["scanIdx"]]
        D = 3
      end
      local Y = p["yellow"] and X and p["center"] or p["pinkCenter"]
      local b = (X or S) + (A or Y)
      local a = m + v * (p["leadMs"] / 1000)
      local N = C(a, b)
      local V = math["abs"](N) <= D
      if not V and p["lastDiff"] then
        local H = math["abs"](C(N, p["lastDiff"]))
        if H < 120 and ((p["lastDiff"] < 0 and N >= 0 or p["lastDiff"] > 0 and N <= 0) and math["abs"](p["lastDiff"]) <= D + 40) then
          V = true
        end
      end
      p["lastDiff"] = N
      if V and U - p["lastPress"] >= .4 then
        p["lastPress"] = U
        p["presses"] = p["presses"] + 1
        if A then
          p["scanIdx"] = p["scanIdx"] % #p["scanList"] + 1
        end
        keypress(70)
        task["spawn"](
          function()
            wait(.03)
            keyrelease(70)
          end
        )
        if h and os["clock"]() - (p["uiAt"] or 0) >= .4 then
          p["uiAt"] = os["clock"]()
          pcall(
            function()
              h:SetText("presses: " .. p["presses"])
            end
          )
        end
      end
    end
    local function d(H)
      H = H and true or false
      if H == p["enabled"] then
        return
      end
      p["enabled"] = H
      if H then
        p["prevA"], p["prevT"], p["calib"] = nil, nil, nil
        if not p["conn"] then
          p["conn"] = FischMacro["track"](
            RunService["RenderStepped"]:Connect(
              function()
                pcall(l)
              end
            )
          )
        end
        M("status: waiting for record")
      else
        if p["conn"] then
          pcall(
            function()
              p["conn"]:Disconnect()
            end
          )
          p["conn"] = nil
        end
        pcall(keyrelease, 70)
        M("status: off")
      end
    end
    FischMacro["djStop"] = function()
      d(false)
    end
    local o = L:AddGroup("dj record", 2)
    I = o:AddLabel({["text"] = "status: off"})
    h = o:AddLabel({["text"] = "presses: 0"})
    local j = o:AddToggle({["text"] = "auto dj record"; ["flag"] = "dj_record_auto"; ["default"] = false; ["callback"] = d})
    j:AddKeybind({["flag"] = "dj_record_auto_key"; ["default"] = "F7", ["notify"] = false})
    o:AddToggle(
      {
        ["text"] = "yellow only";
        ["flag"] = "dj_record_yellow";
        ["default"] = true;
        ["callback"] = function(H)
          p["yellow"] = H and true or false
        end
      }
    )
    o:AddSlider(
      {
        ["text"] = "yellow width (degrees)",
        ["flag"] = "dj_record_yellow_half",
        ["default"] = p["yellowHalf"];
        ["step"] = 1;
        ["min"] = 1,
        ["max"] = 20;
        ["callback"] = function(H)
          p["yellowHalf"] = H
        end
      }
    )
    o:AddSlider(
      {
        ["text"] = "pink+yellow width (degrees)";
        ["flag"] = "dj_record_half";
        ["default"] = p["half"];
        ["step"] = 1;
        ["min"] = 2,
        ["max"] = 40,
        ["callback"] = function(H)
          p["half"] = H
        end
      }
    )
    o:AddToggle(
      {
        ["text"] = "learn yellow (press F yourself)";
        ["flag"] = "dj_record_learn";
        ["default"] = false;
        ["callback"] = function(H)
          p["learn"] = H and true or false
          if p["learn"] then
            p["samples"] = {}
            p["fWasDown"] = false
          end
        end
      }
    )
    o:AddToggle(
      {
        ["text"] = "scan offsets (auto-tests, read log)";
        ["flag"] = "dj_record_scan",
        ["default"] = false;
        ["callback"] = function(H)
          p["scan"] = H and true or false
          if p["scan"] then
            p["scanIdx"] = 1
          end
        end
      }
    )
    p["centerSlider"] = o:AddSlider(
      {
        ["text"] = "arc center offset (degrees)",
        ["flag"] = "dj_record_center",
        ["default"] = p["center"],
        ["step"] = 1,
        ["min"] = -90,
        ["max"] = 90,
        ["callback"] = function(H)
          p["center"] = H
        end
      }
    )
    o:AddSlider(
      {
        ["text"] = "input lead (ms)";
        ["flag"] = "dj_record_lead";
        ["default"] = p["leadMs"],
        ["step"] = 5;
        ["min"] = 0;
        ["max"] = 150,
        ["callback"] = function(H)
          p["leadMs"] = H
        end
      }
    )
  end
  local d = A["esp"]
  do
    local H = FischMacro["fishRadar"]
    local r = d:AddGroup("fish radar", 2)
    r:AddToggle(
      {
        ["text"] = "show fish radar";
        ["flag"] = "fish_radar_enabled";
        ["default"] = false;
        ["callback"] = function(r)
          H["setEnabled"](r)
        end
      }
    )
    r:AddDropdown(
      {
        ["text"] = "rarities";
        ["flag"] = "fish_radar_rarities";
        ["values"] = H["rarities"];
        ["multi"] = true;
        ["search"] = true;
        ["default"] = H["selected"],
        ["callback"] = function(r)
          H["selected"] = r or ({})
          H["nextScan"] = 0
        end
      }
    )
    r:AddTextbox(
      {
        ["text"] = "also find by name",
        ["flag"] = "fish_radar_search",
        ["default"] = "";
        ["live"] = true,
        ["callback"] = function(r)
          H["search"] = tostring(r or ""):sub(1, 40)
          H["nextScan"] = 0
        end
      }
    )
    r:AddSlider(
      {
        ["text"] = "max distance";
        ["flag"] = "fish_radar_distance";
        ["min"] = 100;
        ["max"] = 10000;
        ["default"] = 1500;
        ["callback"] = function(r)
          H["maxDistance"] = tonumber(r) or 1500
          H["nextScan"] = 0
        end
      }
    )
    r:AddLabel({["text"] = "Loaded roaming fish only; up to 40 nearest targets."})
    H["label"] = r:AddLabel({["text"] = H["status"]})
    r:AddButton(
      {
        ["text"] = "show radar status",
        ["callback"] = function()
          notify(H["lastError"] or H["status"], "fish radar", 4)
        end
      }
    )
  end
  local o = d:AddGroup("waypoints", 1)
  H(
    o,
    "wp_show_on_load",
    "show waypoints",
    function(H)
      if H then
        FischMacro["WP"]["show"]()
      else
        FischMacro["WP"]["hide"]()
      end
    end
  )
  H(
    o,
    "wp_include_fishing",
    "include fishing spots",
    function()
      FischMacro["WP"]["rescan"]()
    end
  )
  H(o, "wp_show_distance", "show distance")
  r(o, "wp_square_size", "square size (px)", 2, 24)
  r(o, "wp_text_size", "text size", 8, 28)
  r(o, "wp_max_distance", "max distance (0 = all)", 0, 5000)
  local j = d:AddGroup("starfall esp", 2)
  H(
    j,
    "starfall_show_on_load",
    "show starfall craters",
    function(H)
      FischMacro["starfallEsp"]["setEnabled"](H)
    end
  )
  H(
    j,
    "starfall_show_distance",
    "show distance",
    function(H)
      FischMacro["starfallEsp"]["setShowDistance"](H)
    end
  )
  j:AddLabel({["text"] = "Only selected crater items are shown."})
  j:AddDropdown(
    {
      ["text"] = "items";
      ["flag"] = "starfall_items";
      ["values"] = {"Rock"; "Basalt"; "Cosmic Relic", "Lunar Thread"; "Starfall Totem"};
      ["search"] = true;
      ["multi"] = true,
      ["default"] = {"Rock"; "Basalt", "Cosmic Relic"; "Lunar Thread"; "Starfall Totem"};
      ["callback"] = function(H)
        FischMacro["starfallEsp"]["setSelectedItems"](H)
      end
    }
  )
  j:AddButton(
    {
      ["text"] = "teleport to crater item";
      ["callback"] = function()
        FischMacro["starfallEsp"]["teleportNearest"]()
      end
    }
  )
  local K = d:AddGroup("shell esp", 1)
  H(
    K,
    "shell_show_on_load",
    "show shells",
    function(H)
      FischMacro["shellEsp"]["setEnabled"](H)
    end
  )
  K:AddButton(
    {
      ["text"] = "teleport to nearest shell";
      ["callback"] = function()
        FischMacro["shellEsp"]["teleportNearest"]()
      end
    }
  )
  local E = d:AddGroup("megalodon esp", 1)
  H(
    E,
    "megalodon_show_on_load",
    "show megalodon zone",
    function(H)
      FischMacro["humpbackEsp"]["setType"]("megalodon", H)
    end
  )
  E:AddButton(
    {
      ["text"] = "teleport to megalodon",
      ["callback"] = function()
        FischMacro["humpbackEsp"]["teleport"]("megalodon")
      end
    }
  )
  local x = d:AddGroup("migration esp", 2)
  H(
    x,
    "humpback_show_on_load",
    "show humpback whale",
    function(H)
      FischMacro["humpbackEsp"]["setType"]("humpback", H)
    end
  )
  H(
    x,
    "fin_whale_show_on_load",
    "show fin whale",
    function(H)
      FischMacro["humpbackEsp"]["setType"]("fin", H)
    end
  )
  H(
    x,
    "blue_whale_show_on_load",
    "show blue whale",
    function(H)
      FischMacro["humpbackEsp"]["setType"]("blue", H)
    end
  )
  H(
    x,
    "sei_whale_show_on_load",
    "show sei whale",
    function(H)
      FischMacro["humpbackEsp"]["setType"]("sei", H)
    end
  )
  H(
    x,
    "humpback_show_distance",
    "show distance",
    function(H)
      FischMacro["humpbackEsp"]["setShowDistance"](H)
    end
  )
  x:AddButton(
    {
      ["text"] = "teleport to nearest whale",
      ["callback"] = function()
        FischMacro["humpbackEsp"]["teleport"]()
      end
    }
  )
  do
    local c = A["treasure"]
    mn["tab"] = c
    local m = c:AddGroup("treasure claims", 1)
    m:AddLabel({["text"] = "opens chests first, then reveals more maps at Jack Marrow"})
    H(m, "treasure_reveal", "reveal maps at Jack Marrow")
    r(m, "treasure_max", "chests per run", 1, 500)
    m:AddLabel({["text"] = "revealing maps costs C$; no map needs to be held"})
    m:AddButton(
      {
        ["text"] = "claim treasure";
        ["callback"] = function()
          mn["runStart"]()
        end
      }
    )
    m:AddButton(
      {
        ["text"] = "stop claims and return",
        ["callback"] = function()
          mn["runStop"]()
        end
      }
    )
    mn["mapLabel"] = m:AddLabel({["text"] = "checking loaded chests and maps"})
    mn["statusLabel"] = m:AddLabel({["text"] = "status: idle"})
    mn["countLabel"] = m:AddLabel({["text"] = "opened: 0 total / 0 sunken | skipped: 0"})
    local S = c:AddGroup("sunken chests", 2)
    mn["autoToggle"] = S:AddToggle(
      {
        ["text"] = "auto claim sunken chests";
        ["flag"] = "sunken_auto";
        ["default"] = Settings["sunken_auto"];
        ["callback"] = function(H)
          Settings["sunken_auto"] = H == true
          if not H and (mn["job"] and mn["job"]["auto"]) then
            mn["runStop"]()
          end
        end
      }
    )
    S:AddButton(
      {
        ["text"] = "claim sunken chests now";
        ["callback"] = function()
          mn["sunkenClaim"]()
        end
      }
    )
    mn["sunkenLabel"] = S:AddLabel({["text"] = "checking sunken event chests"})
    S:AddLabel({["text"] = "checks every 2s; wear your oxygen gear"})
    S:AddLabel({["text"] = "claims return you home and resume fishing"})
  end
  do
    local H = A["teleport"]
    local function r(H)
      local r, c = {}, {}
      for H in pairs(H) do
        local m = H:lower()
        r[#r + 1] = m
        c[m] = H
      end
      table["sort"](r)
      return r, c
    end
    local c = H:AddGroup("go to a location", 1)
    local S, U = r(Hn["locations"])
    local v = S[1]
    c:AddDropdown(
      {
        ["text"] = "destination",
        ["values"] = S,
        ["default"] = v;
        ["search"] = true;
        ["callback"] = function(H)
          v = H
        end
      }
    )
    c:AddButton(
      {
        ["text"] = "teleport to destination";
        ["callback"] = function()
          local H = U[v]
          if H then
            Hn["to"](H)
          else
          end
        end
      }
    )
    local X = H:AddGroup("go to a point of interest", 1)
    local n, D = r(Hn["poi"])
    local Y = n[1]
    X:AddDropdown(
      {
        ["text"] = "destination";
        ["values"] = n,
        ["default"] = Y;
        ["search"] = true;
        ["callback"] = function(H)
          Y = H
        end
      }
    )
    X:AddButton(
      {
        ["text"] = "teleport to destination",
        ["callback"] = function()
          local H = D[Y]
          if H then
            Hn["to"](H, Hn["poi"])
          else
          end
        end
      }
    )
    local b = "tp_spots.json"
    local a = {}
    local N
    local V, y = pcall(isfile, b)
    if V and y then
      local H, r = pcall(
        function()
          return HttpService:JSONDecode(readfile(b))
        end
      )
      if H and type(r) == "table" then
        N = r
      else
      end
    end
    local P = not N
    for H, r in pairs(Hn["spotDefaults"]) do
      local c = {}
      local m = N and N[H]
      if H == "eventNpcs" then
        if type(m) == "table" and next(m) ~= nil then
          P = true
        end
      elseif type(m) == "table" then
        for H, r in pairs(m) do
          if type(H) == "string" and (H ~= "" and (type(r) == "table" and (tonumber(r[1]) and (tonumber(r[2]) and tonumber(r[3]))))) then
            c[H] = {tonumber(r[1]); tonumber(r[2]), tonumber(r[3])}
          end
        end
      end
      for H, r in pairs(r) do
        if H ~= "" and not c[H] then
          c[H] = r
          P = true
        end
      end
      a[H] = c
    end
    local function B()
      local H, r = pcall(
        function()
          writefile(b, HttpService:JSONEncode(a))
        end
      )
    end
    if P then
      B()
    end
    local function w(c, m, S, U, v)
      local X = (v or H):AddGroup(c:lower(), m)
      if U then
        X:AddLabel({["text"] = U:lower()})
      end
      local n, D = r(S)
      local A = n[1]
      X:AddDropdown(
        {
          ["text"] = "destination",
          ["values"] = n,
          ["default"] = A;
          ["search"] = true,
          ["callback"] = function(H)
            A = H
          end
        }
      )
      X:AddButton(
        {
          ["text"] = "teleport to destination";
          ["callback"] = function()
            local H = D[A]
            local r = H and S[H]
            if r then
              Hn["toPos"](r[1], r[2], r[3])
            else
            end
          end
        }
      )
      return X
    end
    w("NPC locations", 1, a["npcs"])
    w("Crates", 1, a["crate"], nil, A["accessories"])
    w("Crab cages", 1, a["crabs"], nil, A["accessories"])
    do
      local function H(H, r, c, m)
        local S = A["accessories"]:AddGroup(H, m)
        if #c == 0 then
          S:AddLabel({["text"] = "add entries to " .. r .. ".catalog in the script"})
          return
        end
        local U = "match: -"
        for H, r in ipairs(c) do
          local c = cn["describe"](r):lower()
          if #c > #U then
            U = c
          end
        end
        local v = S:AddLabel({["text"] = U})
        local X, n = {}, {}
        for H, r in ipairs(c) do
          local c = r["name"]:lower()
          X[#X + 1] = c
          n[c] = r
        end
        table["sort"](X)
        local D = X[1]
        local Y = n[D]
        local function b(H)
          Y = H
          pcall(
            function()
              v:SetText(H and cn["describe"](H):lower() or "no item selected")
            end
          )
        end
        S:AddDropdown(
          {
            ["text"] = r;
            ["values"] = X;
            ["default"] = D,
            ["search"] = true;
            ["callback"] = function(H)
              D = H
              b(n[H])
            end
          }
        )
        b(Y)
        S:AddButton(
          {
            ["text"] = "instant teleport to " .. r,
            ["callback"] = function()
              if Y then
                cn["teleport"](Y)
              else
              end
            end
          }
        )
      end
      H("find a rod", "rod", cn["catalog"], 1)
      H("find a spear", "spear", Hn["spearCatalog"], 2)
      H("find a gun", "gun", Hn["gunCatalog"], 2)
    end
    w("Aurora totems", 2, a["aurora"], "Some may require 100% bestiary or other requirements.")
    do
      local r = {
        {-1813, -136.9, -3281};
        {-1836, -103, -3321},
        {-1716; -100; -3392},
        {-950; -232, -2751},
        {-1155; -329; -4366};
        {-1161; -345; -4922},
        {-934, -361, -4771},
        {-5120; 158; -1629};
        {-5502, 153; -1962},
        {-5219, 158; -1511},
        {-4508; -699; -2027};
        {15, 136; 1933},
        {4376, -2009, -4728};
        {4453; -2710, -4600};
        {4376, -2706; -4749},
        {-4061; -561, 1529},
        {-3552; -550; 924};
        {-4231; -627, 2664};
        {-3952, -673, 2421};
        {-5018; -589; 1762},
        {-9068, -2346; 1050},
        {-8972, -2272, 150};
        {-8560, -2881; 847},
        {-8700, -2838, 786},
        {-9084; -2799; 860};
        {-8635; -3091, 504},
        {-8905; -3171, 464};
        {-7638; -4242; 426},
        {-8406; -4250, 148},
        {-8279, -4252; 596};
        {-8699; -4196, -521},
        {-8685, -4243, -313},
        {-8862; -4303, -892};
        {-8904, -4300; -8784};
        {-2885; 142; -2258};
        {-2819; -286; -2431};
        {-2437, -267, -2557};
        {-2584; -309, -3109},
        {-2570, -310, -2928},
        {-1934, -302, -3349},
        {-1885, 354, 198},
        {-3393, -1974; 3887};
        {-2941, -1954, 4252},
        {-4418; -11167; 1595};
        {-106; -566, 1578};
        {-87, -724, 1154},
        {908; -620, 616},
        {1007, -596; 1212};
        {1357; -614, 2357},
        {6026, 258; 589},
        {5944; 154, 453},
        {-3105, -756, 1667};
        {-3222, -768; 1866};
        {3038; -1102, 431};
        {4630; -1083, 835},
        {4311, -1086; 1045},
        {2999; -1126, 2046},
        {2383; -1011, 747},
        {20260; 273; 5596};
        {19862, 424; 5390},
        {20016, 900; 5675},
        {20067; 1226, 5413},
        {21236, 617, 3561},
        {21779.2, 132.7, 3909.5};
        {-711; -864; -9};
        {-790, -812, -316};
        {-265; -897; -99};
        {1523, -802, -238};
        {790; -716, -14},
        {567; 281, -2121},
        {285, 211, -2233},
        {-2796, 208; 1542},
        {2884; 136, 2705};
        {2794, 89; 2498},
        {1821; -324, -2440}
      }
      local c, m = #r, 0
      local S = H:AddGroup("aurora totem route", 2)
      local U = S:AddLabel({["text"] = "ready. next: totem 1"})
      local v = S:AddLabel({["text"] = ""; ["dim"] = true})
      local function X(H)
        U:SetText(H or "at totem " .. m .. "/" .. c)
        local S = r[m + 1]
        if S then
          v:SetText(("next: #%d  (%s, %s, %s)"):format(m + 1, S[1], S[2], S[3]))
        else
          v:SetText("finished - last totem reached")
        end
      end
      local function n(H)
        local S = r[H]
        if not S then
          return
        end
        local U, v = pcall(Hn["toPos"], S[1], S[2], S[3])
        if U and v then
          m = H
          X(("teleported to totem %d/%d"):format(H, c))
        else
          X(("totem %d: FAILED - %s"):format(H, U and "teleport failed" or tostring(v)))
        end
      end
      local function D()
        if m >= c then
          X("already at the last totem")
          return
        end
        n(m + 1)
      end
      local function A()
        if m <= 1 then
          X("already at the first totem")
          return
        end
        n(m - 1)
      end
      S:AddButton({["text"] = "next totem", ["callback"] = D})
      S:AddButton({["text"] = "previous totem", ["callback"] = A})
      local Y = {}
      for H = 1, c, 1 do
        Y[H] = "aurora totem " .. H
      end
      S:AddDropdown(
        {
          ["text"] = "jump to";
          ["flag"] = "aurora_route_jump";
          ["values"] = Y;
          ["callback"] = function(H)
            local r = tonumber(tostring(H):match("(%d+)$"))
            if r then
              n(r)
            end
          end
        }
      )
      X()
    end
    w("Totem teleports", 2, a["totems"])
    local q = H:AddGroup("coordinates", 2)
    local J = ""
    local Q = q:AddTextbox(
      {
        ["text"] = "coordinates",
        ["default"] = "",
        ["live"] = true,
        ["callback"] = function(H)
          J = H or ""
        end
      }
    )
    q:AddButton(
      {
        ["text"] = "copy my position";
        ["callback"] = function()
          local H = R()
          if not H then
            return
          end
          local r = string["format"]("%.2f, %.2f, %.2f", H["X"], H["Y"], H["Z"])
          J = r
          pcall(
            function()
              Q:Set(r)
            end
          )
        end
      }
    )
    q:AddButton(
      {
        ["text"] = "teleport to coordinates",
        ["callback"] = function()
          local H = tostring(J or "")
          H = H:gsub("[Xx]:", ""):gsub("[Yy]:", ""):gsub("[Zz]:", ""):gsub(",", " ")
          local r = {}
          for H in H:gmatch("%-?%d+%.?%d*") do
            r[#r + 1] = tonumber(H)
          end
          if #r < 3 then
            return
          end
          Hn["toPos"](r[1], r[2], r[3])
        end
      }
    )
  end
  pcall(
    function()
      F:SelectTab("main")
    end
  )
  pcall(
    function()
      F:LoadSettings()
    end
  )
  if FischMacro["appraiser"] and FischMacro["appraiser"]["syncSettings"] then
    FischMacro["appraiser"]["syncSettings"](F)
  end
  for H, r in ipairs(
    {
      "wp_show_on_load";
      "wp_include_fishing",
      "wp_square_size";
      "wp_text_size";
      "wp_show_distance";
      "wp_max_distance";
      "wp_rescan_ms",
      "chest_show_on_load",
      "sunken_chest_show_on_load";
      "chest_square_size";
      "chest_text_size",
      "chest_show_distance";
      "chest_max_distance";
      "chest_rescan_ms";
      "starfall_show_on_load",
      "starfall_show_distance";
      "shell_show_on_load",
      "treasure_reveal",
      "treasure_max",
      "sunken_auto",
      "door_show_on_load";
      "haunted_door_show_on_load",
      "witchkitty_show_on_load",
      "humpback_show_on_load",
      "fin_whale_show_on_load";
      "blue_whale_show_on_load";
      "sei_whale_show_on_load",
      "humpback_show_starts";
      "humpback_show_distance",
      "megalodon_show_on_load"
    }
  ) do
    local c, m = pcall(
      function()
        return F:GetValue(r)
      end
    )
    if c and m ~= nil then
      Settings[r] = m
    end
  end
  if Settings["wp_show_on_load"] then
    FischMacro["WP"]["show"]()
  else
    FischMacro["WP"]["hide"]()
  end
  if Settings["chest_show_on_load"] then
    FischMacro["chestEsp"]["show"]()
  else
    FischMacro["chestEsp"]["hide"]()
  end
  if Settings["sunken_chest_show_on_load"] then
    FischMacro["sunkenChestEsp"]["show"]()
  else
    FischMacro["sunkenChestEsp"]["hide"]()
  end
  FischMacro["starfallEsp"]["setShowDistance"](Settings["starfall_show_distance"])
  FischMacro["starfallEsp"]["setEnabled"](Settings["starfall_show_on_load"])
  FischMacro["shellEsp"]["setEnabled"](Settings["shell_show_on_load"])
  FischMacro["doorEsp"]["setEnabled"](Settings["door_show_on_load"])
  FischMacro["hauntedDoorEsp"]["setEnabled"](Settings["haunted_door_show_on_load"])
  FischMacro["witchKittyEsp"]["setEnabled"](Settings["witchkitty_show_on_load"])
  FischMacro["humpbackEsp"]["setShowStarts"](Settings["humpback_show_starts"])
  FischMacro["humpbackEsp"]["setShowDistance"](Settings["humpback_show_distance"])
  FischMacro["humpbackEsp"]["setType"]("humpback", Settings["humpback_show_on_load"])
  FischMacro["humpbackEsp"]["setType"]("fin", Settings["fin_whale_show_on_load"])
  FischMacro["humpbackEsp"]["setType"]("blue", Settings["blue_whale_show_on_load"])
  FischMacro["humpbackEsp"]["setType"]("sei", Settings["sei_whale_show_on_load"])
  FischMacro["humpbackEsp"]["setType"]("megalodon", Settings["megalodon_show_on_load"])
  local k = 0
  FischMacro["statusTick"] = function()
    if not F or FischMacro["dead"] then
      return
    end
    if FischMacro["uiDragging"]() then
      return
    end
    if tick() - k < .5 then
      return
    end
    k = tick()
    pcall(
      function()
        if not FischMacro["tabIsVisible"](Y) then
          return
        end
        local H = p["running"] and "auto fishing" or "idle"
        local r = string["format"]("%s | %s\nrod: %s\ncaught: %d   lost: %d   timeouts: %d   recover: %d", H, l(), p["rod"] ~= "" and p["rod"] or "none", p["caught"], p["lost"], p["timeouts"], p["recoveries"])
        r = r:lower()
        if r == FischMacro["statusText"] then
          return
        end
        V:SetText(r)
        FischMacro["statusText"] = r
      end
    )
  end
end
if Settings["autostart"] then
  i(true)
end
local function Un(H)
  if not z and C(M["autofishFallback"]) then
    i(not p["running"])
  end
  j()
  local r, c = pcall(Sn["step"])
  if not r and FischMacro["lastIrErr"] ~= tostring(c) then
    FischMacro["lastIrErr"] = tostring(c)
    notify("IR error: " .. FischMacro["lastIrErr"]:sub(1, 120), "", 8)
  end
  if FischMacro["appraiser"] and FischMacro["appraiser"]["step"] then
    FischMacro["appraiser"]["step"](tick(), true)
  end
end
local function vn()
  local H = Z["isEnabled"]()
  if H == p["running"] then
    return
  end
  p["running"] = H
  if z and not W then
    W = true
    pcall(
      function()
        z:Set(H)
      end
    )
    W = false
  end
end
local function Xn()
  local H = ""
  for r, c in ipairs(s()) do
    for r, c in ipairs(Q(c)) do
      local m, S = pcall(
        function()
          return c["ClassName"]
        end
      )
      if m and S == "Tool" then
        H = tostring(c["Name"])
        break
      end
    end
    if H ~= "" then
      break
    end
  end
  p["rod"] = H
end
local nn = 0
local Dn = 0
local function An()
  local H = FischMacro["autoLegit"]
  local c, m, S = R(), nil, nil
  local v, X = pcall(
    function()
      return Players:GetPlayers()
    end
  )
  local D = c ~= nil and (v and type(X) == "table")
  if D then
    for H, r in ipairs(X) do
      pcall(
        function()
          if r ~= getLocalPlayer() then
            local H = r["Character"] and J(r["Character"], "HumanoidRootPart")
            if H then
              local U = (H["Position"] - c)["Magnitude"]
              if not m or U < m then
                m, S = U, r["Name"]
              end
            end
          end
        end
      )
    end
  end
  local A = H["enabled"] and (D and (m ~= nil and m <= H["distance"]) or not D and H["active"])
  if A ~= H["active"] then
    H["active"] = A
    Sn["setSuppressed"](A)
    local r = Z["afBuilt"]()
    if r then
      pcall(r["castModeChanged"])
    end
  end
  local Y = A and (H["stop"] and p["running"])
  local b = H["paused"]
  if Y ~= H["paused"] then
    H["paused"] = Y
    if Y then
      h()
    end
  end
  if A and Z["isEnabled"]() ~= (p["running"] and not Y) then
    pcall(Z["setEnabled"], p["running"] and not Y)
  elseif b and (not A and (p["running"] and not Z["isEnabled"]())) then
    pcall(Z["setEnabled"], true)
  end
  if H["label"] then
    local r = A and (Y and "paused" or "normal fishing") or (H["enabled"] and "watching" or "off")
    local c = m and string["format"]("nearest: %s (%.0f studs) | %s", S, m, r) or "nearest player: -- | " .. r
    pcall(
      function()
        H["label"]:SetText(c)
      end
    )
  end
end
local function Yn()
  local H = tick()
  if H >= Dn then
    Dn = H + .25
    pcall(An)
  end
  if not FischMacro["autoLegit"]["active"] and not FischMacro["autoLegit"]["paused"] then
    vn()
  end
  local r = tick()
  if r - nn >= 1 then
    nn = r
    pcall(Xn)
  end
  if FischMacro["statusTick"] then
    pcall(FischMacro["statusTick"])
  end
end
do
  local H = 1 / math["max"](1, tonumber(Settings["macro_tick_hz"]) or 60)
  local r, m = 0, tick()
  local S = 0
  local U = -math["huge"]
  local v = false
  local function X()
    local H = Z["CONFIG"]["mode"]
    local r = false
    if (H == "spear" or H == "gun") and Z["isEnabled"]() then
      local c = O()
      local m = H == "spear" and Z["CONFIG"]["stabGuiName"] or Z["CONFIG"]["gunGuiName"]
      r = c ~= nil and J(c, m) ~= nil
    end
    if r then
      if not v and (F and FischMacro["winIsVisible"]()) then
        FischMacro["winSetVisible"](false)
        v = true
      end
    elseif v then
      v = false
      if F and not FischMacro["winIsVisible"]() then
        FischMacro["winSetVisible"](true)
      end
    end
  end
  FischMacro["track"](
    RunService["Heartbeat"]:Connect(
      function()
        if FischMacro["dead"] then
          return
        end
        local H, r = pcall(
          function()
            local H = Z["isEnabled"]() and Z["CONFIG"]["mode"] == "rod"
            local r = H and Z["getAF"]() or Z["afBuilt"]()
            if r then
              r["setEnabled"](H)
              if H then
                r["step"]()
              end
            end
          end
        )
      end
    )
  )
  FischMacro["track"](
    RunService["RenderStepped"]:Connect(
      function()
        if FischMacro["dead"] then
          return
        end
        local c = tick()
        if c - U >= Z["REFRESH"]["step"] / 1000 then
          U = c
          pcall(Z["fastBody"])
        end
        local v = c - m
        m = c
        if v < 0 or v > 1 then
          v = H
        end
        r = r + v
        if r >= H then
          r = r % H
          Un(H)
        end
        if c - S >= .05 then
          S = c
          Yn()
          pcall(X)
        end
      end
    )
  )
end
notify(f and "loaded. f1 toggles auto fish." or "loaded, but the ui failed to load (console only).", "", 4)
