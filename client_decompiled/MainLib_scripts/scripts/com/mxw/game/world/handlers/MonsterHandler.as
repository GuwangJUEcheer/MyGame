package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.MonsterSpawnInfo;
   import com.mxw.data.PlayerMonsterSpawnInfo;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.movement.MovementList;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.Monster;
   import com.mxw.roles.PlayerMonster;
   import com.mxw.roles.ai.MonsterPathHandler;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.controllers.MobCommandController;
   import com.mxw.roles.controllers.mob.MobControllerFactory;
   import com.mxw.roles.samplers.MonsterSampler;
   import com.mxw.skills.effects.Effect;
   import com.mxw.skills.effects.EffectInfo;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class MonsterHandler extends AbstractHandler
   {
      
      private static const _logger:ILogger = Log.getLogger("MonsterHandler");
      
      private static const DECORATIVE_CORPSE_FIRST_ID:int = 9900001;
      
      private static const DECORATIVE_CORPSE_LAST_ID:int = 9900002;
      
      protected var toRemoveMonsters:Object = {};
      
      protected var _monstersInControl:Dictionary = new Dictionary();
      
      public var protectMob:Monster;
      
      protected var _monsters:Dictionary = new Dictionary();
      
      protected var _decorativeCorpses:Dictionary = new Dictionary();
      
      public function MonsterHandler()
      {
         super();
      }
      
      public static function getInstance() : MonsterHandler
      {
         return InstanceManager.createSingletonInstance(MonsterHandler);
      }
      
      private static function isDecorativeCorpse(param1:int) : Boolean
      {
         return param1 >= DECORATIVE_CORPSE_FIRST_ID && param1 <= DECORATIVE_CORPSE_LAST_ID;
      }
      
      public function invalidPosition(param1:int) : void
      {
         var _loc2_:Monster = this._monsters[param1];
         if(Boolean(_loc2_) && _loc2_.inControl)
         {
            _loc2_.invalidate(Invalidation.POSITION);
         }
      }
      
      public function todayMob(param1:Array) : void
      {
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = false;
            _loc5_ = 0;
            while(_loc5_ < _loc3_)
            {
               if(param1[_loc3_] == param1[_loc5_])
               {
                  _loc4_ = true;
                  break;
               }
               _loc5_++;
            }
            if(!_loc4_)
            {
               _loc6_ = PicTool.getMonsterObject(param1[_loc3_]);
               for(_loc7_ in _loc6_)
               {
                  _loc8_ = _loc6_[_loc7_];
                  if(_loc7_ != "info")
                  {
                     var _loc11_:int = 0;
                     var _loc12_:* = _loc8_;
                     for(_loc9_ in _loc12_)
                     {
                        _loc10_ = ObjectAccessor.getFromObject(_loc8_,[_loc9_,"value","swfName"]);
                        if(_loc10_ != null)
                        {
                           _loc2_.push(_loc10_);
                        }
                     }
                     break;
                  }
               }
            }
            _loc3_++;
         }
         SwfLibManager.getInstance().todayMob(_loc2_);
      }
      
      public function addMonsterDamage(param1:int, param2:int) : void
      {
         var _loc3_:Monster = this._monsters[param1];
         if(_loc3_)
         {
            if(param2 > 0)
            {
               _loc3_.player_addAttriChangeTip("",param2,false,CocoStatType.MOB_HP_COMMON);
            }
            else if(param2 < 0)
            {
               _loc3_.player_addAttriChangeTip("",-param2,true,CocoStatType.MOB_HP_COMMON);
            }
         }
         if(Boolean(API.targetHandler.viewTarget) && API.targetHandler.viewTarget.objectId == param1)
         {
            API.ui.setTargetWindowHp(-param2);
         }
      }
      
      public function placeAggroAtPlayer(param1:int) : void
      {
         var _loc2_:Monster = this._monsters[param1];
         if(_loc2_ && !_loc2_.angroAtPlayer && Boolean(_loc2_.spawnInfo.tdPaths) && _loc2_.spawnInfo.tdPaths.length > 0)
         {
            _loc2_.lastFightPoint = new Point(_loc2_.x,_loc2_.y);
         }
         if(Boolean(_loc2_) && _loc2_.inControl)
         {
            _loc2_.angroAtPlayer = true;
         }
      }
      
      public function onMonsterTalk(param1:int, param2:String, param3:int) : void
      {
         var _loc4_:Monster = this.getMonsterById(param1);
         if(_loc4_ != null)
         {
            _loc4_.speakWords(param2,param3 * 1000);
         }
      }
      
      public function addMonsterMovement(param1:int, param2:MovementList) : void
      {
         var _loc3_:Monster = this._monsters[param1];
         if(Boolean(_loc3_) && !_loc3_.inControl && Boolean(_loc3_.controller))
         {
            (_loc3_.controller as MobCommandController).addMovements(param2);
         }
      }
      
      public function cancelMonsterStatus(param1:int, param2:Array) : void
      {
         if(!this._monsters[param1])
         {
            return;
         }
         var _loc3_:Monster = this._monsters[param1] as Monster;
         _loc3_.cancelMonsterStatus(param2);
      }
      
      public function getMonsterById(param1:int) : Monster
      {
         return this._monsters[param1];
      }
      
      public function addPlayerMonster(param1:PlayerMonsterSpawnInfo, param2:Boolean = false) : void
      {
         var _loc3_:PlayerMonster = null;
         if(param1.mapid != API.map.data.id)
         {
            return;
         }
         if(this._monsters[param1.objectId])
         {
            return;
         }
         _loc3_ = new PlayerMonster(param1);
         API.smallMapHandler.addMob(_loc3_);
         if(!param2)
         {
            _loc3_.tickDelay = MathAD.rnd(0,400);
         }
         _loc3_.birthPoint = param1.spawnPosition;
         _loc3_.objectId = param1.objectId;
         _loc3_.x = param1.position.x;
         _loc3_.y = param1.position.y - 5;
         _loc3_.currFootholdId = 0;
         _loc3_.grounded = _loc3_.landed = false;
         if(this._monstersInControl[_loc3_.objectId])
         {
            _loc3_.inControl = true;
            _loc3_.pathHandler = new MonsterPathHandler(_loc3_);
            if(_loc3_.mobInfo != null)
            {
               _loc3_.controller = MobControllerFactory.getController(_loc3_.mobInfo.ai,_loc3_);
            }
            _loc3_.sampler = new MonsterSampler();
         }
         else
         {
            _loc3_.inControl = false;
            _loc3_.pathHandler = null;
            _loc3_.controller = new MobCommandController();
         }
         _loc3_.angroAtPlayer = param2;
         this._monsters[_loc3_.objectId] = _loc3_;
      }
      
      public function get monsters() : Dictionary
      {
         return this._monsters;
      }
      
      public function onUpdateMobInvinceble(param1:int, param2:Boolean) : void
      {
         var _loc3_:Monster = this.getMonsterById(param1);
         if(_loc3_)
         {
            _loc3_.updateInvincible(param2);
         }
      }
      
      public function getNearMonster(param1:int) : Point
      {
         var _loc5_:* = undefined;
         var _loc6_:Monster = null;
         var _loc7_:Number = Number(NaN);
         var _loc2_:Number = Number.MAX_VALUE;
         var _loc3_:Monster = null;
         var _loc4_:* = API.player;
         for(_loc5_ in this._monsters)
         {
            _loc6_ = this._monsters[_loc5_];
            if(_loc6_.mobId == param1)
            {
               _loc7_ = GeomUtil.getDistance(_loc6_.x,_loc6_.y,_loc4_.x,_loc4_.y);
               if(_loc7_ < _loc2_)
               {
                  _loc2_ = _loc7_;
                  _loc3_ = _loc6_;
               }
            }
         }
         if(_loc3_)
         {
            return new Point(_loc3_.x,_loc3_.y);
         }
         return null;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Monster = null;
         var _loc3_:* = undefined;
         Monster.beginAttriChangeTipFrame();
         for(_loc3_ in this._monsters)
         {
            _loc2_ = this._monsters[_loc3_];
            _loc2_.tick(param1);
            if(_loc2_.isDie && _loc2_.dieAnimationEnd)
            {
               this.toRemoveMonsters[_loc3_] = _loc2_;
            }
         }
         for(_loc3_ in this._decorativeCorpses)
         {
            _loc2_ = this._decorativeCorpses[_loc3_];
            if(_loc2_ && !_loc2_.dieAnimationEnd)
            {
               _loc2_.tick(param1);
            }
         }
         for(_loc3_ in this.toRemoveMonsters)
         {
            this.removeMonster(_loc3_);
            delete this.toRemoveMonsters[_loc3_];
         }
      }
      
      public function applyMonsterStatus(param1:int, param2:CocoBuffStatList, param3:int) : void
      {
         if(!this._monsters[param1])
         {
            return;
         }
         var _loc4_:Monster = this._monsters[param1] as Monster;
         _loc4_.applyMonsterStatus(param2,param3);
      }
      
      public function getMonstersInFloor(param1:int, param2:Rectangle) : Array
      {
         var _loc4_:Monster = null;
         var _loc3_:Array = [];
         if(param1 == -1)
         {
            return _loc3_;
         }
         for each(_loc4_ in this.monsters)
         {
            if(_loc4_.floor == param1 && Boolean(_loc4_.outerBodyRect) && param2.intersects(_loc4_.outerBodyRect))
            {
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
      
      public function addMonsterFlashEffect(param1:Monster) : void
      {
         var _loc2_:EffectInfo = new EffectInfo("Effect_summoned",param1.x,param1.y,null,null,false);
         _loc2_.target = param1;
         var _loc3_:Effect = new Effect(_loc2_);
         API.world.effectHandler.add(_loc3_);
      }
      
      public function checkMemory() : Boolean
      {
         var _loc1_:* = undefined;
         var _loc2_:Monster = null;
         for(_loc1_ in this._monsters)
         {
            _loc2_ = this._monsters[_loc1_];
            if(_loc2_)
            {
               if(!_loc2_.checkMemory())
               {
                  return false;
               }
            }
         }
         return true;
      }
      
      public function showMobHp(param1:int, param2:int) : void
      {
         var _loc3_:Monster = this._monsters[param1];
         if(_loc3_)
         {
            _loc3_.showHp(param2);
            if(param2 <= 0)
            {
               this.beginPendingMonsterDeath(param1);
            }
         }
      }
      
      public function beginPendingMonsterDeath(param1:int) : void
      {
         var _loc2_:Monster = this._monsters[param1];
         if(_loc2_)
         {
            _loc2_.clearHpForPendingDeath();
            _loc2_.isUsedBySkillEffect = false;
            if(!_loc2_.isDie)
            {
               _loc2_.die();
            }
         }
      }
      
      public function get monstersNum() : int
      {
         var _loc2_:* = undefined;
         var _loc1_:int = 0;
         for(_loc2_ in this._monsters)
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      public function removeMonster(param1:int, param2:int = 0) : void
      {
         var _loc3_:Monster = this._monsters[param1];
         var _loc4_:Monster = this._decorativeCorpses[param1];
         var _loc5_:int = 0;
         var _loc6_:* = null;
         if(_loc4_)
         {
            if(param2 == 0)
            {
               _loc4_.removeAll();
               ALayerManager.getInstance().removeChild(_loc4_);
               delete this._decorativeCorpses[param1];
            }
            return;
         }
         if(Boolean(_loc3_) && isDecorativeCorpse(param1) && param2 != 0)
         {
            if(API.targetHandler.curTarget == _loc3_)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == _loc3_)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == _loc3_)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            _loc3_.mouseEnabled = false;
            _loc3_.mouseChildren = false;
            _loc3_.inControl = false;
            _loc3_.controller = null;
            _loc3_.sampler = null;
            _loc5_ = 0;
            while(_loc5_ < _loc3_.numChildren)
            {
               _loc6_ = _loc3_.getChildAt(_loc5_);
               if(_loc6_ is RoleNamePane)
               {
                  _loc6_.visible = false;
               }
               _loc5_++;
            }
            if(!_loc3_.isDie)
            {
               _loc3_.die();
            }
            delete this._monsters[param1];
            delete this._monstersInControl[param1];
            this._decorativeCorpses[param1] = _loc3_;
            API.smallMapHandler.removeMob(param1);
            return;
         }
         if(Boolean(this.protectMob) && this.protectMob.objectId == param1)
         {
            this.protectMob = null;
         }
         if(this.protectMob)
         {
            this.protectMob.removeAttackMonster(param1);
         }
         if(_loc3_)
         {
            if(Boolean(_loc3_.mobInfo) && (_loc3_.mobInfo.boss == 1 || _loc3_.mobInfo.boss == 2))
            {
               API.attackHandler.removeBossFight(_loc3_);
            }
            if(API.targetHandler.curTarget == _loc3_)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == _loc3_)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == _loc3_)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            _loc3_.removeAll();
            if(TargetHandler.getInstance().captureTarget == _loc3_)
            {
               TargetHandler.getInstance().failToCapture();
            }
            if(param2 == 0)
            {
               ALayerManager.getInstance().removeChild(_loc3_);
               if(_loc3_ == API.world.globalOverTarget)
               {
                  _loc3_.handleOutMe();
               }
               if(_loc3_.inControl)
               {
                  _loc3_.inControl = false;
                  _loc3_.controller = null;
                  _loc3_.sampler = null;
               }
               delete this._monsters[param1];
            }
            else
            {
               if(!_loc3_.isDie)
               {
                  _loc3_.die();
               }
               if(this._monstersInControl[param1])
               {
                  _loc3_.inControl = false;
               }
            }
            if(this._monstersInControl[param1])
            {
               delete this._monstersInControl[param1];
            }
            API.smallMapHandler.removeMob(param1);
            _loc3_ = null;
         }
      }
      
      public function addMonster(param1:MonsterSpawnInfo, param2:Boolean = false) : void
      {
         if(param1.mapid != API.map.data.id)
         {
            return;
         }
         if(this._monsters[param1.objectId] || this._decorativeCorpses[param1.objectId])
         {
            return;
         }
         var _loc3_:Monster = new Monster(param1);
         if(!param2)
         {
            _loc3_.tickDelay = MathAD.rnd(0,400);
         }
         _loc3_.birthPoint = param1.spawnPosition;
         _loc3_.objectId = param1.objectId;
         _loc3_.x = param1.position.x;
         _loc3_.y = param1.position.y - 5;
         _loc3_.currFootholdId = 0;
         _loc3_.grounded = _loc3_.landed = false;
         if(this._monstersInControl[_loc3_.objectId])
         {
            _loc3_.inControl = true;
            _loc3_.pathHandler = new MonsterPathHandler(_loc3_);
            if(_loc3_.mobInfo != null)
            {
               _loc3_.controller = MobControllerFactory.getController(_loc3_.mobInfo.ai,_loc3_);
            }
            _loc3_.sampler = new MonsterSampler();
            if(param1.attackedByMob)
            {
               this.protectMob = _loc3_;
            }
         }
         else
         {
            _loc3_.inControl = false;
            _loc3_.pathHandler = null;
            _loc3_.controller = new MobCommandController();
         }
         _loc3_.angroAtPlayer = param2;
         this._monsters[_loc3_.objectId] = _loc3_;
         _loc3_.addToSmallMap();
      }
      
      public function stopControl(param1:int) : void
      {
         if(this._monstersInControl[param1])
         {
            delete this._monstersInControl[param1];
         }
         if(Boolean(this.protectMob) && this.protectMob.objectId == param1)
         {
            this.protectMob = null;
         }
         var _loc2_:Monster = this._monsters[param1];
         if(_loc2_)
         {
            _loc2_.pathHandler = null;
            _loc2_.inControl = false;
            _loc2_.sampler = null;
            _loc2_.controller = new MobCommandController();
         }
      }
      
      public function addControl(param1:Boolean, param2:int, param3:MonsterSpawnInfo) : void
      {
         if(param3.mapid != API.map.data.id)
         {
            return;
         }
         if(!this._monstersInControl[param2])
         {
            this._monstersInControl[param2] = 1;
         }
         var _loc4_:Monster = this._monsters[param2];
         if(_loc4_)
         {
            if(!_loc4_.inControl)
            {
               _loc4_.inControl = true;
               _loc4_.pathHandler = new MonsterPathHandler(_loc4_);
               _loc4_.sampler = new MonsterSampler();
               if(_loc4_.mobData != null)
               {
                  _loc4_.controller = MobControllerFactory.getController(_loc4_.mobInfo.ai,_loc4_);
               }
               if(param3.attackedByMob)
               {
                  this.protectMob = _loc4_;
               }
            }
            _loc4_.angroAtPlayer = param1;
         }
         else
         {
            this.addMonster(param3,param1);
         }
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:Monster = null;
         for(_loc1_ in this._monsters)
         {
            _loc2_ = this._monsters[_loc1_];
            if(_loc2_)
            {
               this.removeMonster(_loc2_.objectId);
            }
         }
         for(_loc1_ in this._decorativeCorpses)
         {
            _loc2_ = this._decorativeCorpses[_loc1_];
            if(_loc2_)
            {
               _loc2_.removeAll();
               ALayerManager.getInstance().removeChild(_loc2_);
            }
            delete this._decorativeCorpses[_loc1_];
         }
      }
      
      public function addPlayerMobControl(param1:Boolean, param2:PlayerMonsterSpawnInfo) : void
      {
         if(param2.mapid != API.map.data.id)
         {
            return;
         }
         var _loc3_:int = param2.objectId;
         if(!this._monstersInControl[_loc3_])
         {
            this._monstersInControl[_loc3_] = 1;
         }
         var _loc4_:Monster = this._monsters[_loc3_];
         if(_loc4_)
         {
            if(!_loc4_.inControl)
            {
               _loc4_.inControl = true;
               _loc4_.pathHandler = new MonsterPathHandler(_loc4_);
               _loc4_.sampler = new MonsterSampler();
               if(_loc4_.mobData != null)
               {
                  _loc4_.controller = MobControllerFactory.getController(_loc4_.mobInfo.ai,_loc4_);
               }
            }
            _loc4_.angroAtPlayer = param1;
         }
         else
         {
            this.addPlayerMonster(param2,param1);
         }
      }
   }
}

