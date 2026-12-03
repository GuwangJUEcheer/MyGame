package com.mxw.game.world
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.ResourceManager;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.mp3.AudioPlayerEvent;
   import com.mxw.common.mp3.AudioPlayerStatus;
   import com.mxw.common.mp3.MP3Player;
   import com.mxw.common.sound.SoundPlayer;
   import com.mxw.common.tools.CharType;
   import com.mxw.common.tools.Earthquake;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.CommonLoading;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.enums.ChangeMapReason;
   import com.mxw.data.skill.SkillCooldownInfo;
   import com.mxw.game.SpeedChecker;
   import com.mxw.game.SwfCal;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.dropItems.DropItemSprite;
   import com.mxw.game.world.effect.MapCandleEffect;
   import com.mxw.game.world.handlers.AttackHandler;
   import com.mxw.game.world.handlers.BgFlagHandler;
   import com.mxw.game.world.handlers.CharacterHandler;
   import com.mxw.game.world.handlers.ChestHandler;
   import com.mxw.game.world.handlers.CustomHandler;
   import com.mxw.game.world.handlers.DamageHandler;
   import com.mxw.game.world.handlers.DropItemHandler;
   import com.mxw.game.world.handlers.FlagHandler;
   import com.mxw.game.world.handlers.GuajiHandler;
   import com.mxw.game.world.handlers.HealHandler;
   import com.mxw.game.world.handlers.LianzhanHandler;
   import com.mxw.game.world.handlers.MapTipHandler;
   import com.mxw.game.world.handlers.MarryTableHandler;
   import com.mxw.game.world.handlers.MonsterHandler;
   import com.mxw.game.world.handlers.NPCHandler;
   import com.mxw.game.world.handlers.PVPHandler;
   import com.mxw.game.world.handlers.PathPindingGuajiHandler;
   import com.mxw.game.world.handlers.PetHandler;
   import com.mxw.game.world.handlers.RelationShipHandler;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.game.world.handlers.SmallMapHandler;
   import com.mxw.game.world.handlers.TargetHandler;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.map.Map;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.Portal;
   import com.mxw.map.renders.MapObjectRender;
   import com.mxw.map.renders.MapTileRender;
   import com.mxw.map.renders.MapTipRender;
   import com.mxw.map.renders.PortalRender;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.DafautlLook;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.roles.controllers.BodyAttackChecker;
   import com.mxw.roles.controllers.PlayerController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.samplers.Sampler;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import com.mxw.skills.effects.mist.MistHandler;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.uiManage.ChengMiSystemManager;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   
   public class World extends Engine
   {
      
      public static const MINNUM:Number = -999999999;
      
      private static const GLOBAL_MOUSE_CAPTURE_INTERVAL:int = 20;
      
      private static const BGM_FADE_INTERVAL_MS:int = 50;
      
      private static const BGM_FADE_HALF_DURATION_MS:int = 600;
      
      private var lastTimeStamp:Number;
      
      private var sysStartTime:Number = -1;
      
      public var chestHandler:ChestHandler;
      
      public var monsterHandler:MonsterHandler;
      
      private var _lastCeTime:int = -1;
      
      public var camera:Camera;
      
      private var howlongPlay:int;
      
      public var npcHandler:NPCHandler;
      
      public var petHandler:PetHandler;
      
      public var hitHandler:SkillHitHandler;
      
      public var flagHandler:FlagHandler;
      
      public var guajiHandler:GuajiHandler;
      
      public var healHandler:HealHandler;
      
      public var lianzhanHandler:LianzhanHandler;
      
      public var dropItemHandler:DropItemHandler;
      
      private var sc:SpeedChecker;
      
      public var heartBreak:MovieClip;
      
      public var map:Map;
      
      public var maploading:Boolean = false;
      
      public var marryTableHandler:MarryTableHandler;
      
      public var kuaFuManager:KuaFuManager;
      
      private var lianxuSysTimeCreakTimes:int = 0;
      
      public var targetHandler:TargetHandler;
      
      public var pathPindingGuajiHandler:PathPindingGuajiHandler;
      
      public var mistHandler:MistHandler;
      
      public var effectHandler:EffectHandler;
      
      private var forbid:Boolean = false;
      
      public var ceForbid:Boolean = false;
      
      public var customHandler:CustomHandler;
      
      private var flahsStarthTime:Number = -1;
      
      public var mapTipHandler:MapTipHandler;
      
      public var smallMapHandler:SmallMapHandler;
      
      public var skillHandler:SkillHandler;
      
      public var pvpHandler:PVPHandler;
      
      private var sysForbid:Boolean = false;
      
      public var _globalMouseCapture:Boolean;
      
      public var loginElseWhere:Boolean = false;
      
      public var bgFlagHandler:BgFlagHandler;
      
      public var speedCheckLost:Boolean = false;
      
      public var soundPlayer:SoundPlayer;
      
      public var relationShipHandler:RelationShipHandler;
      
      private var gapAry:Array;
      
      public var _crtGlobalOverTarget:*;
      
      private var _lastGlobalMouseCaptureTime:int = 0;
      
      public var waiGuaHandler:WaiGuaHandler;
      
      public var damageHandler:DamageHandler;
      
      public var player:Character;
      
      public var attackHandler:AttackHandler;
      
      public var characterHandler:CharacterHandler;
      
      private var _resizeTimeOut:int = -1;
      
      public var mp3Player:MP3Player;
      
      private var _lastBGM:String = "";
      
      private var _lastBGMMapId:int = -1;
      
      private var _bgmFadeInterval:Number = NaN;
      
      private var _bgmFadePhase:int = 0;
      
      private var _bgmFadeTargetVolume:Number = 0;
      
      private var _pendingBGM:String = "";
      
      public var candleEffect:MapCandleEffect;
      
      public function World()
      {
         super();
         this.createWorld();
         CursorManager.getInstance().root = API.stage;
         if(API.stage)
         {
            API.stage.frameRate = STAGE_FRAME_RATE;
         }
      }
      
      public static function getInstance() : World
      {
         return InstanceManager.createSingletonInstance(World);
      }
      
      public function buildMap(param1:int, param2:int) : void
      {
         var _loc3_:Object = PicTool.getMapObject(param1);
         var _loc4_:int = Boolean(_loc3_.info) && Boolean(_loc3_.info.link) ? int(_loc3_.info.link) : -1;
         var _loc5_:MapData = MapData.fromObject(_loc3_,param1,_loc4_);
         this.map.data = _loc5_;
         var _loc6_:Point = this.getPointFromSp(param2);
         this.spawnPlayer(_loc6_.x,_loc6_.y);
         pause = false;
         API.resetFocus();
         UI.getInstance().updateUIonChangeMap();
         if(this.map.nowIn3v3 || this.map.nowInNinja3v3)
         {
            PVPHandler.getInstance().pvpMode = PVPHandler.PVP_TEAM;
         }
         API.player.setNamePaneVisible(true);
         SkillHandler.getInstance().fired_not_replay_count = 0;
      }
      
      public function createPlayer() : void
      {
         var _loc7_:SkillCooldownInfo = null;
         this.player = new Character(true);
         this.player.mouseChildren = false;
         this.player.mouseEnabled = false;
         var _loc1_:Object = DafautlLook.getDefaultLook();
         var _loc2_:int = DataCenter.getInstance().stats.skinColor;
         var _loc3_:int = DataCenter.getInstance().stats.face;
         var _loc4_:int = DataCenter.getInstance().stats.lingFace;
         var _loc5_:PortraitHead = new PortraitHead();
         _loc5_.skin = _loc3_;
         UI.getInstance().content.charactorInfoPane.setCharacterImage(_loc5_);
         if(API.ui.content.charWindow)
         {
            API.ui.content.charWindow.setMyImgChar(0);
         }
         _loc1_.skin = _loc2_;
         _loc1_.face = _loc3_;
         _loc1_.lingQiFace = _loc4_;
         _loc1_.lingQiColor = DataCenter.getInstance().stats.lingQiColor;
         this.player.initialize(_loc1_);
         this.player.movementAction = MovementAction.STAND;
         this.player.controller = new PlayerController();
         this.player.sampler = new Sampler();
         this.player.bodyAttackChecker = new BodyAttackChecker();
         this.player.objectId = DataCenter.getInstance().stats.id;
         this.player.nameMain = DataCenter.getInstance().stats.name;
         this.player.namePrifix = CharType.getCharTypeForCharName(DataCenter.getInstance().stats.charType);
         this.player.showName();
         this.player.showLingQi(!SysCfg.getInstance().isCloseLingQiTeXiao);
         this.camera = new Camera(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
         this.camera.setViewMap(this.map);
         this.camera.setFocusObject(this.player);
         var _loc6_:Array = DataCenter.getInstance().skillCooldownInfoList;
         var _loc8_:int = 0;
         while(_loc8_ < _loc6_.length)
         {
            _loc7_ = _loc6_[_loc8_];
            _loc8_++;
         }
      }
      
      public function playMp3(param1:String) : void
      {
         if(param1 == "")
         {
            param1 = "default";
         }
         param1 += ".mp3";
         param1 = Config.ASSET_PATH_MP3 + param1;
         if(param1 != this.mp3Player.url)
         {
            this.mp3Player.stop();
            this.mp3Player.load(param1);
            this.mp3Player.play();
         }
         else if(this.mp3Player.status == AudioPlayerStatus.STOP)
         {
            this.mp3Player.replay();
         }
      }
      
      public function get gapAryStr() : String
      {
         var _loc1_:* = this.howlongPlay + "@@";
         var _loc2_:int = 0;
         while(_loc2_ < this.gapAry.length)
         {
            _loc1_ += this.gapAry[_loc2_] + "|";
            _loc2_++;
         }
         return _loc1_;
      }
      
      protected function getPointFromSp(param1:int) : Point
      {
         var _loc2_:Portal = this.map.data.portals[param1];
         return new Point(_loc2_.x,_loc2_.y);
      }
      
      public function startGlobalMouseCapture() : void
      {
         if(!this._globalMouseCapture)
         {
            this._globalMouseCapture = true;
            this._lastGlobalMouseCaptureTime = 0;
            addEventListener(Event.ENTER_FRAME,this.onEfGlobalMouseCaptrue);
         }
      }
      
      public function forbidDisConnect() : void
      {
         API.client.disconnectFromServer();
         if(API.ui)
         {
            API.ui.showMessageDialog(LangUtil.get("WORLD_AS_NOTICE_3"),API.stage,null,true,1);
         }
      }
      
      public function showHeartBreak(param1:Boolean, param2:Number = 0) : void
      {
         if(param1)
         {
            if(!SysCfg.getInstance().forbidHeartBreak)
            {
               if(this.heartBreak == null)
               {
                  this.heartBreak = InstanceManager.createInstance("InitEffect_HeartBreak");
                  this.heartBreak.mouseEnabled = false;
               }
               if(!contains(this.heartBreak))
               {
                  addChild(this.heartBreak);
                  this.heartBreak.width = Config.STAGE_WIDTH;
                  this.heartBreak.height = Config.STAGE_HEIGHT;
               }
               this.heartBreak.alpha = param2;
            }
         }
         else if(Boolean(this.heartBreak) && contains(this.heartBreak))
         {
            removeChild(this.heartBreak);
         }
      }
      
      private function onClickWorld(param1:MouseEvent) : void
      {
         if(!API.gameKey.playerKeyEnable)
         {
            return;
         }
         var _loc2_:* = param1.target;
         if(!(_loc2_ is CharacterItem && !(_loc2_ is MapObjectRender) && !(_loc2_ is MapTileRender) && !(_loc2_ is MapTipRender) || SkillHandler.getInstance().isYuedu))
         {
            this.targetHandler.stopEverything();
            this.dropItemHandler.resetCurItemGotoPickup();
            this.healHandler.cancelGoToDoubleHeal();
            this.characterHandler.pathFind(this.map.mouseX,this.map.mouseY);
         }
      }
      
      public function setSysTimeStamp(param1:Number) : void
      {
         var _loc2_:Number = param1 / 1000;
         if(this.sysForbid)
         {
            return;
         }
         if(this.sysStartTime < 0)
         {
            this.sysStartTime = _loc2_;
            this.flahsStarthTime = getTimer();
            this.gapAry = [];
            this.lastTimeStamp = _loc2_;
            return;
         }
         var _loc3_:Number = _loc2_ - this.lastTimeStamp;
         this.lastTimeStamp = _loc2_;
         var _loc4_:Number = _loc2_ - this.sysStartTime;
         var _loc5_:Number = (getTimer() - this.flahsStarthTime) / 1000;
         var _loc6_:Number = _loc5_ - _loc4_;
         this.howlongPlay = _loc4_;
         if(this.gapAry == null)
         {
            this.gapAry = [];
         }
         this.gapAry.push(Math.floor(_loc6_));
         while(this.gapAry.length > 20)
         {
            this.gapAry.shift();
         }
         if(this.gapAryStr.length > 1 && (this.gapAry[this.gapAry.length - 1] - this.gapAry[this.gapAry.length - 2]) / _loc3_ > 0.05)
         {
            ++this.lianxuSysTimeCreakTimes;
            if(this.lianxuSysTimeCreakTimes >= 2)
            {
               API.client.requestCheatReportMessage("MaybeSystemTimeCrack(" + this.gapAryStr + ")" + this.lianxuSysTimeCreakTimes);
            }
            if(this.lianxuSysTimeCreakTimes >= 6)
            {
               this.sysForbid = true;
            }
         }
         else
         {
            this.lianxuSysTimeCreakTimes = 0;
         }
      }
      
      private function tickCandleEffect() : void
      {
         var _loc1_:Point = null;
         if(API.map.data.id == 403000000)
         {
            if(!this.candleEffect)
            {
               this.candleEffect = new MapCandleEffect();
               addChild(this.candleEffect);
            }
            if(this.player)
            {
               _loc1_ = this.player.localToGlobal(new Point());
               this.candleEffect.updateEffect(_loc1_.x,_loc1_.y - 60);
            }
         }
         else
         {
            if(Boolean(this.candleEffect) && Boolean(this.candleEffect.parent))
            {
               removeChild(this.candleEffect);
            }
            this.candleEffect = null;
         }
      }
      
      protected function spawnPlayer(param1:int, param2:int) : void
      {
         this.player.movementAction = MovementAction.STAND;
         this.player.climbing = false;
         this.player.grounded = this.player.landed = false;
         this.player.direction = Direction.LEFT;
         this.player.x = param1;
         this.player.y = param2;
         this.player.currFoothold = null;
         this.player.setVelocity({"y":0});
         this.player.pause = false;
         this.player.player_stopWarfieldClock();
         this.camera.gotoFocusObjectCenter();
      }
      
      private function onEfGlobalMouseCaptrue(param1:Event) : void
      {
         var _loc2_:int = getTimer();
         if(_loc2_ - this._lastGlobalMouseCaptureTime < GLOBAL_MOUSE_CAPTURE_INTERVAL)
         {
            return;
         }
         this._lastGlobalMouseCaptureTime = _loc2_;
         var _loc3_:DisplayObject = null;
         var _loc4_:AbstractLifeObject = null;
         var _loc5_:PortalRender = null;
         var _loc6_:DropItemSprite = null;
         var _loc7_:DisplayObjectContainer = ALayerManager.getInstance().container;
         var _loc8_:Boolean = false;
         var _loc9_:int = _loc7_.numChildren - 1;
         while(_loc9_ >= 0)
         {
            _loc3_ = _loc7_.getChildAt(_loc9_);
            if(_loc3_.visible)
            {
               if(_loc3_ is AbstractLifeObject)
               {
                  _loc4_ = _loc3_ as AbstractLifeObject;
                  if(_loc4_.checkOverMe(mouseX,mouseY))
                  {
                     _loc8_ = true;
                     if(this._crtGlobalOverTarget)
                     {
                        this._crtGlobalOverTarget.handleOutMe();
                        this._crtGlobalOverTarget = null;
                     }
                     this._crtGlobalOverTarget = _loc4_;
                     this._crtGlobalOverTarget.handleOverMe();
                     break;
                  }
               }
               else if(_loc3_ is PortalRender)
               {
                  _loc5_ = _loc3_ as PortalRender;
                  if(_loc5_.checkOverMe(mouseX,mouseY))
                  {
                     _loc8_ = true;
                     if(this._crtGlobalOverTarget)
                     {
                        this._crtGlobalOverTarget.handleOutMe();
                        this._crtGlobalOverTarget = null;
                     }
                     this._crtGlobalOverTarget = _loc5_;
                     this._crtGlobalOverTarget.handleOverMe();
                     break;
                  }
               }
               else if(_loc3_ is DropItemSprite)
               {
                  _loc6_ = _loc3_ as DropItemSprite;
                  if(!_loc6_.touchUp && _loc6_.checkOverMe(mouseX,mouseY))
                  {
                     _loc8_ = true;
                     if(this._crtGlobalOverTarget)
                     {
                        this._crtGlobalOverTarget.handleOutMe();
                        this._crtGlobalOverTarget = null;
                     }
                     this._crtGlobalOverTarget = _loc6_;
                     this._crtGlobalOverTarget.handleOverMe();
                     break;
                  }
               }
            }
            _loc9_--;
         }
         if(!_loc8_ && this._crtGlobalOverTarget)
         {
            this._crtGlobalOverTarget.handleOutMe();
            this._crtGlobalOverTarget = null;
         }
      }
      
      public function loadMapSource(param1:int) : void
      {
         var _loc5_:String = null;
         var _loc2_:Object = PicTool.getMapObject(param1);
         var _loc3_:MapData = new MapData();
         _loc3_ = MapData.fromObject(_loc2_,param1);
         SwfCal.getInstance().mapData = _loc3_;
         var _loc4_:Array = SwfCal.getInstance().fullAllSwfNames();
         for each(_loc5_ in _loc4_)
         {
            SwfLibManager.getInstance().addSwfToLoad(_loc5_,true,true);
         }
      }
      
      public function buildMapPosition(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = PicTool.getMapObject(param1);
         var _loc5_:int = Boolean(_loc4_.info) && Boolean(_loc4_.info.link) ? int(_loc4_.info.link) : -1;
         var _loc6_:MapData = MapData.fromObject(_loc4_,param1,_loc5_);
         this.map.data = _loc6_;
         this.spawnPlayer(param2,param3);
         pause = false;
         API.resetFocus();
         UI.getInstance().updateUIonChangeMap();
         if(this.map.nowInNinja3v3)
         {
            PVPHandler.getInstance().pvpMode = PVPHandler.PVP_TEAM;
         }
      }
      
      private function timeoutResize() : void
      {
         if(this.camera != null)
         {
            this.camera.tick(0);
         }
         this._resizeTimeOut = -1;
      }
      
      public function get globalOverTarget() : *
      {
         return this._crtGlobalOverTarget;
      }
      
      public function changeMap(param1:int) : Boolean
      {
         if(this.attackHandler.isBossFighting())
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("WORLD_AS_NOTICE_4"),this.attackHandler.getBossFightingTimeRemain()));
            this.player.stopPathFind();
            return false;
         }
         if(API.client)
         {
            API.client.requestChangeMap(ChangeMapReason.PORTAL,-1,param1);
            return true;
         }
         return false;
      }
      
      override protected function tick(param1:int) : void
      {
         var _loc2_:* = null;
         if(this.forbid)
         {
            return;
         }
         this.customHandler.tick(param1);
         if(!pause)
         {
            this.skillHandler.tick(param1);
            this.map.tick(param1);
            this.player.tick(param1);
            if(!this.player.player_noTurnCamera)
            {
               this.camera.tick(param1);
            }
            this.npcHandler.tick(param1);
            this.monsterHandler.tick(param1);
            this.flagHandler.tick(param1);
            this.marryTableHandler.tick(param1);
            this.petHandler.tick(param1);
            this.characterHandler.tick(param1);
            this.effectHandler.tick(param1);
            this.hitHandler.tick(param1);
            this.dropItemHandler.tick(param1);
            this.smallMapHandler.tick(param1);
            this.targetHandler.tick(param1);
            this.guajiHandler.tick(param1);
            this.pvpHandler.tick(param1);
            this.healHandler.tick(param1);
            this.bgFlagHandler.tick(param1);
            this.chestHandler.tick(param1);
            this.pathPindingGuajiHandler.tick(param1);
            this.waiGuaHandler.tick(param1);
            this.sc.tick(param1);
            if(this.sc.forbid || this.sysForbid || this.ceForbid)
            {
               this.forbid = true;
               API.client.requestCheatReportMessage(this.sc.forbid ? "flashTimeCrack" : "systemTimeCrack(" + this.gapAryStr + ")");
               setTimeout(this.forbidDisConnect,2000);
               if(API.ui)
               {
                  _loc2_ = LangUtil.get("WORLD_AS_NOTICE_1");
                  if(this.sc.forbid)
                  {
                     _loc2_ += "001";
                  }
                  else
                  {
                     _loc2_ += "002";
                  }
                  API.ui.showMessageDialog(_loc2_,API.stage,null,true,1);
               }
            }
            this.tickChangeStat(param1);
            this.tickCandleEffect();
            ++this.timeCount;
            if(this.timeCount >= 2000)
            {
               this.timeCount = 0;
               Util.GC();
            }
         }
      }
      
      public function tickChangeStat(param1:int) : void
      {
         var _loc3_:Boolean = false;
         var _loc2_:int = getTimer();
         if(API.dataCenter && _loc2_ - this._lastCeTime >= 1000)
         {
            this._lastCeTime = _loc2_;
            _loc3_ = false;
            if(!_loc3_)
            {
               if(API.dataCenter.stats && !API.dataCenter.stats.checkMemory() || Boolean(API.dataCenter.stats.ce))
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!this.targetHandler.checkMemory())
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!this.skillHandler.checkMemory())
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!this.healHandler.checkMemory())
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!API.dataCenter.checkSkillInfoMemory())
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!JingMaiSource.getInstance().checkMemory() || JingMaiSource.getInstance().ce)
               {
                  _loc3_ = true;
               }
            }
            if(!_loc3_)
            {
               if(!this.player.checkMemory() || this.player.ce)
               {
                  _loc3_ = true;
               }
            }
            if(_loc3_)
            {
               this.forbid = true;
               API.client.requestCheatReportMessage("clientChangeStats");
               setTimeout(this.forbidDisConnect,2000);
               if(API.ui)
               {
                  API.ui.showMessageDialog(LangUtil.get("WORLD_AS_NOTICE_2"),API.stage,null,true,1);
               }
            }
         }
      }
      
      public function buildMapOk() : void
      {
         UI.getInstance().content.showMapNamePane();
         this.smallMapHandler.refreshPlayerPositionThisTick = true;
      }
      
      public function globalClick(param1:Number = -999999999, param2:Number = -999999999) : void
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:AbstractLifeObject = null;
         var _loc6_:PortalRender = null;
         var _loc7_:DropItemSprite = null;
         param1 = param1 == MINNUM ? mouseX : param1;
         param2 = param2 == MINNUM ? mouseY : param2;
         var _loc3_:DisplayObjectContainer = ALayerManager.getInstance().container;
         var _loc8_:Boolean = false;
         var _loc9_:int = _loc3_.numChildren - 1;
         while(_loc9_ >= 0)
         {
            _loc4_ = _loc3_.getChildAt(_loc9_);
            if(_loc4_.visible)
            {
               if(_loc4_ is AbstractLifeObject)
               {
                  _loc5_ = _loc4_ as AbstractLifeObject;
                  if(_loc5_.checkOverMe(param1,param2))
                  {
                     _loc8_ = true;
                     _loc5_.globalClick();
                     break;
                  }
               }
               else if(_loc4_ is PortalRender)
               {
                  _loc6_ = _loc4_ as PortalRender;
                  if(_loc6_.checkOverMe(param1,param2))
                  {
                     _loc8_ = true;
                     _loc6_.globalClick();
                     break;
                  }
               }
               else if(_loc4_ is DropItemSprite)
               {
                  _loc7_ = _loc4_ as DropItemSprite;
                  if(!_loc7_.touchUp && _loc7_.checkOverMe(param1,param2))
                  {
                     _loc8_ = true;
                     this.dropItemHandler.gotoPickUpItem(_loc7_);
                     break;
                  }
               }
            }
            _loc9_--;
         }
         if(!_loc8_ && API.player)
         {
            this.targetHandler.toAttackAnemy = false;
            this.guajiHandler.isStart = false;
            this.targetHandler.cancelCapture();
            this.dropItemHandler.stopCaptureSword();
            this.dropItemHandler.resetCurItemGotoPickup();
            this.healHandler.cancelGoToDoubleHeal();
            API.player.pathFindStagePoint(new Point(param1,param2));
         }
      }
      
      public function calculateMapRes() : void
      {
      }
      
      public function clearMapMemory() : void
      {
         SwfLibManager.getInstance().clear();
         ResourceManager.getInstance().clear();
         Util.GC();
      }
      
      public function testRedrawBitmap(param1:Point, param2:int, param3:int) : Boolean
      {
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = Number(NaN);
         if(API.stage)
         {
            _loc4_ = API.stage.mouseX;
            _loc5_ = API.stage.mouseY;
            if(_loc4_ >= param1.x && _loc4_ <= param1.x + param2)
            {
               if(_loc5_ >= param1.y && _loc5_ <= param1.y + param3)
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      public function stopGlobalMouseCapture() : void
      {
         if(this._globalMouseCapture)
         {
            removeEventListener(Event.ENTER_FRAME,this.onEfGlobalMouseCaptrue);
            this._globalMouseCapture = false;
            this._lastGlobalMouseCaptureTime = 0;
            this._crtGlobalOverTarget = null;
         }
      }
      
      public function weatherClearMapMemory(param1:int, param2:int) : Boolean
      {
         var _loc3_:int = param1 / 1000000;
         var _loc4_:int = param2 / 1000000;
         return _loc4_ != _loc3_;
      }
      
      public function earthquake(param1:Number = 30, param2:Number = 0.3) : void
      {
         Earthquake.go(this.camera,param1,param2);
      }
      
      public function clearMap() : void
      {
         this.monsterHandler.removeAll();
         this.characterHandler.removeAll();
         this.npcHandler.removeAll();
         this.dropItemHandler.removeAll();
         this.smallMapHandler.removeAll();
         this.mistHandler.removeAll();
         this.petHandler.removeAll();
         UI.getInstance().clearUiIfChangeMap();
         this.characterHandler.stopPathFindInMap();
         this.healHandler.clear();
         this.targetHandler.clear();
         this.petHandler.removeAll();
         this.guajiHandler.clear();
         this.map.clear();
         this.attackHandler.clear();
         this.flagHandler.removeAll();
         this.marryTableHandler.removeAll();
         this.bgFlagHandler.release();
         this.chestHandler.release();
      }
      
      public function outOfMouseRect(param1:DisplayObject) : void
      {
      }
      
      public function handleConnectLost() : void
      {
         API.world.pause = true;
         if(API.ui.content.prizeViewBar)
         {
            API.ui.content.prizeViewBar.stop();
         }
         if(API.ui.content.prizeViewDetailWindow)
         {
            API.ui.content.prizeViewDetailWindow.stop();
         }
         ChengMiSystemManager.getInstance().destroyChenMiView();
         if(!this.loginElseWhere && !this.speedCheckLost)
         {
            API.ui.content.showRefreshWindow();
         }
         else if(this.loginElseWhere)
         {
            MDialog.showMessageDialog(LangUtil.get("WORLD_AS_NOTICE_5"),API.stage,null,true,MDialog.OK);
         }
         else
         {
            MDialog.showMessageDialog(LangUtil.get("WORLD_AS_NOTICE_6"),API.stage,null,true,MDialog.OK);
         }
      }
      
      public function playBGM() : void
      {
         if(!this.map || !this.map.data)
         {
            return;
         }
         var _loc1_:int = this.map.data.id;
         var _loc2_:Boolean = this._lastBGMMapId == _loc1_;
         var _loc3_:Array = this.currentBGMChoices();
         var _loc4_:Array = _loc3_;
         var _loc5_:String = null;
         var _loc6_:Object = {};
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(_loc2_ && _loc3_.length > 1 && this._lastBGM != "")
         {
            for each(_loc5_ in _loc3_)
            {
               _loc6_[_loc5_] = int(_loc6_[_loc5_]) + 1;
            }
            for each(_loc7_ in _loc6_)
            {
               if(_loc7_ > _loc8_)
               {
                  _loc8_ = _loc7_;
                  _loc9_ = 1;
               }
               else if(_loc7_ == _loc8_)
               {
                  _loc9_++;
               }
            }
            if(_loc8_ <= 1 || int(_loc6_[this._lastBGM]) < _loc8_ || _loc9_ > 1)
            {
               _loc4_ = [];
               for each(_loc5_ in _loc3_)
               {
                  if(_loc5_ != this._lastBGM)
                  {
                     _loc4_.push(_loc5_);
                  }
               }
            }
         }
         _loc5_ = String(_loc4_[int(Math.random() * _loc4_.length)]);
         this._lastBGM = _loc5_;
         this._lastBGMMapId = _loc1_;
         this.switchBGM(_loc5_,_loc2_);
      }
      
      public function refreshBGM() : void
      {
         if(!this.map || !this.map.data)
         {
            return;
         }
         var _loc1_:Array = this.currentBGMChoices();
         if(this._lastBGMMapId == this.map.data.id && _loc1_.indexOf(this._lastBGM) >= 0)
         {
            return;
         }
         this.playBGM();
      }
      
      private function currentBGMChoices() : Array
      {
         var _loc1_:Object = PicTool.getMapObject(this.map.data.id);
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["info","bgm"]) || "";
         var _loc3_:Object = CharacterConfig.getInstance().mapData;
         var _loc4_:Object = _loc3_ && _loc3_._mapBgmChoices ? _loc3_._mapBgmChoices[String(this.map.data.id)] : null;
         return this.parseBGMChoices(_loc4_ != null ? _loc4_ : _loc2_);
      }
      
      private function switchBGM(param1:String, param2:Boolean) : void
      {
         var _loc3_:String = param1 == "" ? "default" : param1;
         var _loc4_:String = Config.ASSET_PATH_MP3 + _loc3_ + ".mp3";
         if(!param2 || this.mp3Player.url == null || this.mp3Player.url == _loc4_)
         {
            this.cancelBGMFade();
            this.playMp3(_loc3_);
            return;
         }
         this.beginBGMFade(_loc3_);
      }
      
      private function currentBGMVolume() : Number
      {
         var _loc1_:SysCfg = SysCfg.getInstance();
         return _loc1_.forbidMapBackgoundMusic ? 0 : _loc1_.bgmVolume;
      }
      
      private function beginBGMFade(param1:String) : void
      {
         this.cancelBGMFade();
         this._pendingBGM = param1;
         this._bgmFadeTargetVolume = this.currentBGMVolume();
         if(this._bgmFadeTargetVolume <= 0)
         {
            this.playMp3(param1);
            this.mp3Player.volume = this._bgmFadeTargetVolume;
            return;
         }
         if(this.mp3Player.status == AudioPlayerStatus.STOP)
         {
            this.playMp3(param1);
            this.mp3Player.volume = 0;
            this._bgmFadePhase = 1;
            this._bgmFadeInterval = setInterval(this.advanceBGMFade,BGM_FADE_INTERVAL_MS);
            return;
         }
         this._bgmFadePhase = 0;
         this._bgmFadeInterval = setInterval(this.advanceBGMFade,BGM_FADE_INTERVAL_MS);
      }
      
      private function advanceBGMFade() : void
      {
         this._bgmFadeTargetVolume = this.currentBGMVolume();
         var _loc1_:Number = Math.max(0.01,this._bgmFadeTargetVolume * BGM_FADE_INTERVAL_MS / BGM_FADE_HALF_DURATION_MS);
         if(this._bgmFadePhase == 0)
         {
            if(this.mp3Player.volume <= _loc1_)
            {
               this.mp3Player.volume = 0;
               this.playMp3(this._pendingBGM);
               this.mp3Player.volume = 0;
               this._bgmFadePhase = 1;
            }
            else
            {
               this.mp3Player.volume -= _loc1_;
            }
            return;
         }
         if(this._bgmFadeTargetVolume <= 0 || this.mp3Player.volume + _loc1_ >= this._bgmFadeTargetVolume)
         {
            this.mp3Player.volume = this._bgmFadeTargetVolume;
            this.cancelBGMFade();
         }
         else
         {
            this.mp3Player.volume += _loc1_;
         }
      }
      
      private function cancelBGMFade() : void
      {
         if(!isNaN(this._bgmFadeInterval))
         {
            clearInterval(this._bgmFadeInterval);
            this._bgmFadeInterval = NaN;
         }
      }
      
      private function onBGMComplete(param1:AudioPlayerEvent) : void
      {
         this.playBGM();
      }
      
      private function parseBGMChoices(param1:Object) : Array
      {
         var _loc2_:Array = param1 is Array ? (param1 as Array).concat() : (String(param1 || "")).split(/[,|;]/);
         var _loc3_:Array = [];
         var _loc4_:Object = {};
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 1;
         for each(_loc5_ in _loc2_)
         {
            _loc5_ = _loc5_.replace(/^\s+|\s+$/g,"");
            _loc8_ = 1;
            _loc6_ = _loc5_.match(/^(.+?)@([1-9][0-9]*)$/);
            if(_loc6_ != null)
            {
               _loc5_ = String(_loc6_[1]);
               _loc8_ = Math.min(1000,int(_loc6_[2]));
            }
            _loc5_ = _loc5_.replace(/^\s+|\s+$/g,"").replace(/\.mp3$/i,"");
            if(_loc5_ != "" && !_loc4_[_loc5_])
            {
               _loc4_[_loc5_] = true;
               _loc7_ = 0;
               while(_loc7_ < _loc8_)
               {
                  _loc3_.push(_loc5_);
                  _loc7_++;
               }
            }
         }
         if(_loc3_.length == 0)
         {
            _loc3_.push("default");
         }
         return _loc3_;
      }
      
      protected function createWorld() : void
      {
         this.map = Map.getInstance();
         addChild(this.map as DisplayObject);
         this.monsterHandler = MonsterHandler.getInstance();
         this.monsterHandler.container = this.map.rolesLayer;
         this.flagHandler = FlagHandler.getInstance();
         this.flagHandler.container = this.map.rolesLayer;
         this.marryTableHandler = MarryTableHandler.getInstance();
         this.marryTableHandler.container = this.map.rolesLayer;
         this.npcHandler = NPCHandler.getInstance();
         this.npcHandler.container = this.map.rolesLayer;
         this.petHandler = PetHandler.getInstance();
         this.petHandler.container = this.map.rolesLayer;
         this.damageHandler = DamageHandler.getInstance();
         this.effectHandler = EffectHandler.getInstance();
         this.effectHandler.container = this.map.effectsLayer;
         this.hitHandler = SkillHitHandler.getInstance();
         this.hitHandler.container = this.map.effectsLayer;
         this.mistHandler = MistHandler.getInstance();
         this.mistHandler.container = this.map.effectsLayer;
         this.characterHandler = CharacterHandler.getInstance();
         this.characterHandler.container = this.map.rolesLayer;
         this.dropItemHandler = DropItemHandler.getInstance();
         this.dropItemHandler.container = this.map.rolesLayer;
         this.attackHandler = AttackHandler.getInstance();
         this.smallMapHandler = SmallMapHandler.getInstance();
         this.mapTipHandler = MapTipHandler.getInstance();
         this.customHandler = CustomHandler.getInstance();
         this.skillHandler = SkillHandler.getInstance();
         this.targetHandler = TargetHandler.getInstance();
         this.guajiHandler = GuajiHandler.getInstance();
         this.healHandler = HealHandler.getInstance();
         this.kuaFuManager = KuaFuManager.getInstance();
         this.mp3Player = new MP3Player();
         this.mp3Player.addEventListener(AudioPlayerEvent.PLAY_COMPLETE,this.onBGMComplete);
         this.soundPlayer = new SoundPlayer();
         this.relationShipHandler = RelationShipHandler.getInstance();
         this.lianzhanHandler = LianzhanHandler.getInstance();
         this.pvpHandler = PVPHandler.getInstance();
         this.bgFlagHandler = BgFlagHandler.getInstance();
         this.chestHandler = ChestHandler.getInstance();
         this.pathPindingGuajiHandler = PathPindingGuajiHandler.getInstance();
         this.waiGuaHandler = WaiGuaHandler.getInstance();
         this.sc = new SpeedChecker();
         addEventListener(MouseEvent.CLICK,this.onClickWorld);
      }
      
      public function resizeHandler() : void
      {
         if(this.camera != null)
         {
            this.camera.setRect(new Rectangle(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT));
         }
         if(API.player)
         {
            API.player.resizeHandler(Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
         }
         if(Boolean(this.heartBreak) && contains(this.heartBreak))
         {
            this.heartBreak.width = Config.STAGE_WIDTH;
            this.heartBreak.height = Config.STAGE_HEIGHT;
         }
         CommonLoading.getInstance().resize();
         this.targetHandler.positionCaptureLoading();
         this.dropItemHandler.positionCaptureLoading();
         this.guajiHandler.resize();
         if(this._resizeTimeOut != -1)
         {
            clearTimeout(this._resizeTimeOut);
            this._resizeTimeOut = -1;
         }
         this._resizeTimeOut = setTimeout(this.timeoutResize,300);
      }
   }
}

