package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.Monster;
   import com.mxw.roles.controllers.CommandController;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.roles.enums.MovementAction;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   
   public class BeatBackEffect extends EmptySkillEffect
   {
      
      private static var pullControlSequence:int = 0;
      
      private static var activeChibakuPullEffects:Array = [];
      
      private static const PULL_POSITION_STEP_MS:int = 100;
      
      private static const CHIBAKU_PLANET_OFFSET_X:Number = 110;
      
      private static const CHIBAKU_PLANET_OFFSET_Y:Number = -150;
      
      protected var totalTime:int = 500;
      
      private var helper:Object;
      
      protected var pastTime:int = 0;
      
      private var pullSemantic:Boolean = false;
      
      private var knockUpSemantic:Boolean = false;
      
      private var knockUpSource:Character;
      
      private var knockUpTarget:AbstractLifeObject;
      
      private var knockUpTargets:Array;
      
      private var knockUpApplied:Boolean = false;
      
      private var pullSource:Character;
      
      private var pullTargets:Array;
      
      private var pullStartPositions:Array;
      
      private var pullTargetPositions:Array;
      
      private var pullDurations:Array;
      
      private var pullSourcePosition:Point;
      
      private var pullControlLocked:Boolean = false;
      
      private var pullControlReason:String = "";
      
      private var pullElapsed:int = 0;
      
      private var pullLastApplied:int = 0;
      
      private var pullDuration:int = 800;
      
      private var pullHoldDuration:int = 0;
      
      private var pullNearDistance:Number = 30;
      
      private var chibakuVisual:Boolean = false;
      
      private var chibakuEffect:FrameQueueAnimation;
      
      private var chibakuShakeStarted:Boolean = false;
      
      private var knockBackSemantic:Boolean = false;
      
      private var knockBackTargets:Array;
      
      private var knockBackStartPositions:Array;
      
      private var knockBackTargetPositions:Array;
      
      private var knockBackElapsed:int = 0;
      
      private var knockBackDuration:int = 450;
      
      public function BeatBackEffect(param1:PlayerAttackInfo)
      {
         var _loc2_:Character = null;
         this.helper = API.world.map.data.helper;
         super(param1);
         this.character = null;
         this.attackInfo = param1;
         if(param1.skillId == Job0.feint11 && this.semanticType(param1) == "chibaku_cast")
         {
            this.initChibakuVisual(param1);
            return;
         }
         if(this.semanticType(param1) == "knock_back")
         {
            this.initKnockBackSemantic(param1);
            return;
         }
         this.knockUpSemantic = (param1.skillId == Job0.Mob8004 || param1.skillId == Job0.Mob8014 || param1.skillId == Job0.feint10) && param1.stance == 127;
         this.pullSemantic = param1.stance == 127 && (this.semanticType(param1) == "pull" || param1.skillId == Job0.Mob8005 || param1.skillId == Job0.Mob8015);
         if(this.knockUpSemantic)
         {
            this.initKnockUpSemantic(param1);
            return;
         }
         if(this.pullSemantic)
         {
            this.initPullSemantic(param1);
            return;
         }
         if(param1.charId != API.player.objectId)
         {
            if(param1.players.indexOf(API.player.objectId) != -1)
            {
               character = API.player;
               API.healHandler.requestHealStop();
            }
         }
         if(character)
         {
            _loc2_ = API.characterHandler.getCharacter(param1.charId);
            if(_loc2_)
            {
               this.direction = GeomUtil.getRectangleDirection(_loc2_.outerBodyRect,API.player.outerBodyRect);
            }
            else
            {
               this.direction = param1.direction;
            }
         }
         else
         {
            this.direction = param1.direction;
         }
      }
      
      private static function stopChibakuPull(param1:PlayerAttackInfo) : void
      {
         var index:int = activeChibakuPullEffects.length - 1;
         var effect:BeatBackEffect = null;
         while(index >= 0)
         {
            effect = activeChibakuPullEffects[index] as BeatBackEffect;
            if(effect == null)
            {
               activeChibakuPullEffects.splice(index,1);
            }
            else if(effect.matchesChibakuPull(param1))
            {
               effect.finishPull();
            }
            index--;
         }
      }
      
      private function initChibakuVisual(param1:PlayerAttackInfo) : void
      {
         this.chibakuVisual = true;
         this.skillId = param1.skillId;
         this.skillLevel = Math.max(1,param1.skillLevel);
         this.chibakuEffect = this.createEffect();
         if(this.chibakuEffect != null)
         {
            this.chibakuEffect.setLoopThisAction(false);
            this.chibakuEffect.flipable = false;
            this.chibakuEffect.x = param1.skillPos_x - CHIBAKU_PLANET_OFFSET_X;
            this.chibakuEffect.y = param1.skillPos_y - CHIBAKU_PLANET_OFFSET_Y;
            this._movie.addChild(this.chibakuEffect);
         }
      }
      
      private function tickChibakuVisual(param1:int) : void
      {
         if(this.chibakuEffect == null)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         this.chibakuEffect.tick(param1);
         if(!this.chibakuShakeStarted && this.chibakuEffect.frame >= 13)
         {
            this.chibakuShakeStarted = true;
            API.world.earthquake(14,3);
         }
         if(this.chibakuEffect.actionEnd())
         {
            EffectHandler.getInstance().remove(this);
         }
      }
      
      private function semanticType(param1:PlayerAttackInfo) : String
      {
         if(param1 == null || param1.tag == null || typeof param1.tag != "object" || param1.tag.semantic == null)
         {
            return "";
         }
         return String(param1.tag.semantic).toLowerCase();
      }
      
      private function initKnockUpSemantic(param1:PlayerAttackInfo) : void
      {
         var mobIndex:int = 0;
         var playerIndex:int = 0;
         var playerId:int = 0;
         var player:Character = null;
         var monster:Monster = null;
         if(param1.skillId == Job0.feint10 && this.semanticType(param1) == "knock_up")
         {
            stopChibakuPull(param1);
         }
         this.knockUpSource = param1.charId == API.player.objectId ? API.player : API.characterHandler.getCharacter(param1.charId);
         this.knockUpTargets = [];
         if(param1.players != null)
         {
            while(playerIndex < param1.players.length)
            {
               playerId = int(param1.players[playerIndex]);
               player = playerId == API.player.objectId ? API.player : (this.visualAllTargets(param1) ? API.characterHandler.getCharacter(playerId) : null);
               if(player != null && this.knockUpTargets.indexOf(player) == -1)
               {
                  this.knockUpTargets.push(player);
               }
               playerIndex++;
            }
         }
         if(param1.mobs != null && param1.mobs.length > 0)
         {
            if(this.visualAllTargets(param1))
            {
               while(mobIndex < param1.mobs.length)
               {
                  monster = API.monsterHandler.monsters[param1.mobs[mobIndex]];
                  if(monster != null)
                  {
                     this.knockUpTargets.push(monster);
                  }
                  mobIndex++;
               }
            }
            else
            {
               this.knockUpTarget = API.monsterHandler.monsters[param1.mobs[0]];
               if(this.knockUpTarget != null)
               {
                  this.knockUpTargets.push(this.knockUpTarget);
               }
            }
         }
      }
      
      private function matchesChibakuPull(param1:PlayerAttackInfo) : Boolean
      {
         return this.pullSemantic && this.attackInfo != null && this.attackInfo.skillId == Job0.feint11 && this.attackInfo.charId == param1.charId && this.pullSourcePosition != null && Math.abs(this.pullSourcePosition.x - param1.skillPos_x) <= 1 && Math.abs(this.pullSourcePosition.y - param1.skillPos_y) <= 1;
      }
      
      private function visualAllTargets(param1:PlayerAttackInfo) : Boolean
      {
         return param1 != null && param1.tag != null && int(param1.tag.visual_all) == 1;
      }
      
      private function initKnockBackSemantic(param1:PlayerAttackInfo) : void
      {
         var index:int = 0;
         var monster:Monster = null;
         var distance:Number = param1.tag == null ? 0 : Number(param1.tag.distance);
         var configuredDuration:Number = param1.tag == null ? 0 : Number(param1.tag.duration_ms);
         var directionScale:int = param1.direction == 1 ? -1 : 1;
         this.knockBackSemantic = true;
         this.knockBackTargets = [];
         this.knockBackStartPositions = [];
         this.knockBackTargetPositions = [];
         if(isNaN(distance) || distance <= 0)
         {
            distance = 200 + 10 * Math.max(1,param1.skillLevel);
         }
         if(!isNaN(configuredDuration) && configuredDuration > 0)
         {
            this.knockBackDuration = Math.max(100,int(configuredDuration));
         }
         if(param1.mobs == null || !(param1.charId == API.player.objectId || this.visualAllTargets(param1)))
         {
            return;
         }
         while(index < param1.mobs.length)
         {
            monster = API.monsterHandler.monsters[param1.mobs[index]];
            if(monster != null)
            {
               this.knockBackTargets.push(monster);
               this.knockBackStartPositions.push(new Point(monster.x,monster.y));
               this.knockBackTargetPositions.push(new Point(this.getMapPosX(monster.x + directionScale * distance),monster.y));
            }
            index++;
         }
      }
      
      private function tickKnockBack(param1:int) : void
      {
         var index:int = 0;
         var progress:Number = 0;
         var target:AbstractLifeObject = null;
         var startPosition:Point = null;
         var targetPosition:Point = null;
         this.knockBackElapsed += Math.max(0,param1);
         progress = Math.min(1,this.knockBackElapsed / this.knockBackDuration);
         while(index < this.knockBackTargets.length)
         {
            target = this.knockBackTargets[index] as AbstractLifeObject;
            startPosition = this.knockBackStartPositions[index] as Point;
            targetPosition = this.knockBackTargetPositions[index] as Point;
            if(target != null && startPosition != null && targetPosition != null)
            {
               target.setPosition({
                  "x":startPosition.x + (targetPosition.x - startPosition.x) * progress,
                  "y":startPosition.y + (targetPosition.y - startPosition.y) * progress
               });
            }
            index++;
         }
         if(progress >= 1)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
      
      private function finishKnockUp() : void
      {
         EffectHandler.getInstance().remove(this);
      }
      
      private function tickKnockUp(param1:int) : void
      {
         var targetIndex:int = 0;
         var target:AbstractLifeObject = null;
         if(this.knockUpApplied)
         {
            this.finishKnockUp();
            return;
         }
         this.knockUpApplied = true;
         if(this.knockUpTargets == null || this.knockUpTargets.length == 0)
         {
            this.finishKnockUp();
            return;
         }
         while(targetIndex < this.knockUpTargets.length)
         {
            target = this.knockUpTargets[targetIndex] as AbstractLifeObject;
            if(target != null)
            {
               this.applyKnockUpTarget(target);
            }
            targetIndex++;
         }
         this.finishKnockUp();
      }
      
      private function applyKnockUpTarget(target:AbstractLifeObject) : void
      {
         var commandController:CommandController = null;
         var distance:int = 0;
         var velocityX:int = 0;
         var velocityY:int = 0;
         var growthScale:Number = 1;
         var localTarget:Character = null;
         var sourceX:Number = 0;
         var pushRight:Boolean = false;
         var centerKnockUp:Boolean = this.semanticType(this.attackInfo) == "knock_up" && this.attackInfo.tag != null && int(this.attackInfo.tag.exact_center) == 1;
         if(centerKnockUp && this.attackInfo.skillId == Job0.feint10)
         {
            commandController = target.controller as CommandController;
            if(commandController != null)
            {
               commandController.clearMovements();
            }
         }
         sourceX = centerKnockUp ? this.attackInfo.skillPos_x : (this.knockUpSource != null ? this.knockUpSource.x : this.attackInfo.skillPos_x);
         distance = Math.abs(target.x - sourceX);
         if(distance < 50)
         {
            velocityX = 200;
            velocityY = 1200;
         }
         else if(distance < 100)
         {
            velocityX = 600;
            velocityY = 1000;
         }
         else
         {
            velocityX = 1000;
            velocityY = 800;
         }
         if(this.attackInfo.skillId == Job0.Mob8014 || this.attackInfo.skillId == Job0.feint10)
         {
            growthScale = Math.min(160,80 + Math.max(1,this.attackInfo.skillLevel) * 0.62) / 120;
            velocityX = Math.round(velocityX * growthScale);
            velocityY = Math.round(velocityY * growthScale);
         }
         localTarget = target as Character;
         pushRight = target.x > sourceX;
         if(!target.isDie)
         {
            target.movementAction = target is Monster && !(target as Monster).hasJumpAction ? MobAction.stand : MovementAction.JUMP;
         }
         target.setVelocity({
            "x":(centerKnockUp && distance == 0 ? 0 : (pushRight ? velocityX : -velocityX)),
            "y":-velocityY
         });
         target.oldFoothold = null;
         target.currFoothold = null;
         target.grounded = target.landed = false;
         target.isApplyVelocity = true;
         if(localTarget == API.player)
         {
            localTarget.stopPathFind();
         }
      }
      
      private function initPullSemantic(param1:PlayerAttackInfo) : void
      {
         var configuredDuration:Number = Number(NaN);
         var configuredNearDistance:Number = Number(NaN);
         var configuredHoldDuration:Number = Number(NaN);
         var playerIndex:int = 0;
         var playerId:int = 0;
         var player:Character = null;
         var mobIndex:int = 0;
         var monster:Monster = null;
         this.pullTargets = [];
         this.pullStartPositions = [];
         this.pullTargetPositions = [];
         this.pullDurations = [];
         var _temp_4:* = this;
         var _temp_3:* = "player_pull_semantic:" + param1.skillId + ":";
         var _loc11_:Number;
         var _temp_2:* = _loc11_ = pullControlSequence + 1;
         pullControlSequence = _loc11_;
         _temp_4.pullControlReason = _temp_3 + _temp_2;
         this.pullSource = param1.charId == API.player.objectId ? API.player : API.characterHandler.getCharacter(param1.charId);
         this.pullSourcePosition = this.semanticType(param1) == "pull" ? new Point(param1.skillPos_x,param1.skillPos_y) : (this.pullSource != null ? new Point(this.pullSource.x,this.pullSource.y) : new Point(param1.skillPos_x,param1.skillPos_y));
         if(param1.tag != null)
         {
            configuredDuration = Number(param1.tag.duration_ms);
            if(!isNaN(configuredDuration) && configuredDuration > 0)
            {
               this.pullDuration = Math.max(50,int(configuredDuration));
            }
            configuredNearDistance = Number(param1.tag.near_distance);
            if(!isNaN(configuredNearDistance) && configuredNearDistance >= 0)
            {
               this.pullNearDistance = configuredNearDistance;
            }
            configuredHoldDuration = Number(param1.tag.hold_ms);
            if(!isNaN(configuredHoldDuration) && configuredHoldDuration > 0)
            {
               this.pullHoldDuration = configuredHoldDuration;
            }
         }
         if(param1.players != null)
         {
            while(playerIndex < param1.players.length)
            {
               playerId = int(param1.players[playerIndex]);
               player = playerId == API.player.objectId ? API.player : (this.visualAllTargets(param1) ? API.characterHandler.getCharacter(playerId) : null);
               if(player != null)
               {
                  this.addPullTarget(player);
               }
               playerIndex++;
            }
         }
         if(param1.mobs != null && (param1.charId == API.player.objectId || this.visualAllTargets(param1)))
         {
            while(mobIndex < param1.mobs.length)
            {
               monster = API.monsterHandler.monsters[param1.mobs[mobIndex]];
               if(monster != null)
               {
                  this.addPullTarget(monster);
               }
               mobIndex++;
            }
         }
         if(param1.skillId == Job0.feint11 && activeChibakuPullEffects.indexOf(this) == -1)
         {
            activeChibakuPullEffects.push(this);
         }
         this.lockPullControl();
      }
      
      private function addPullTarget(param1:AbstractLifeObject) : void
      {
         var exactCenter:Boolean = false;
         var minDuration:Number = Number(NaN);
         var maxDuration:Number = Number(NaN);
         var radius:Number = Number(NaN);
         var distance:Number = Number(NaN);
         var duration:int = this.pullDuration;
         if(param1 == null || this.pullTargets.indexOf(param1) != -1)
         {
            return;
         }
         this.pullTargets.push(param1);
         this.pullStartPositions.push(new Point(param1.x,param1.y));
         exactCenter = this.attackInfo.tag != null && int(this.attackInfo.tag.exact_center) == 1;
         this.pullTargetPositions.push(exactCenter ? new Point(this.getMapPosX(this.pullSourcePosition.x),this.pullSourcePosition.y) : new Point(param1.x > this.pullSourcePosition.x ? this.getMapPosX(this.pullSourcePosition.x + this.pullNearDistance) : this.getMapPosX(this.pullSourcePosition.x - this.pullNearDistance),this.pullSourcePosition.y - 10));
         if(this.attackInfo.tag != null)
         {
            minDuration = Number(this.attackInfo.tag.duration_min_ms);
            maxDuration = Number(this.attackInfo.tag.duration_max_ms);
            radius = Number(this.attackInfo.tag.radius);
            if(!isNaN(minDuration) && !isNaN(maxDuration) && !isNaN(radius) && minDuration > 0 && maxDuration >= minDuration && radius > 0)
            {
               distance = Point.distance(new Point(param1.x,param1.y),this.pullSourcePosition);
               duration = int(minDuration + (maxDuration - minDuration) * Math.min(1,distance / radius));
               this.pullDuration = Math.max(this.pullDuration,int(maxDuration));
            }
         }
         this.pullDurations.push(duration);
      }
      
      private function getMapPosX(param1:Number) : Number
      {
         if(API.map == null || API.map.data == null)
         {
            return param1;
         }
         return Math.max(Number(API.map.data.minX),Math.min(Number(API.map.data.maxX),param1));
      }
      
      private function lockPullControl() : void
      {
         var controller:KeyController = this.pullTargets != null && this.pullTargets.indexOf(API.player) != -1 ? API.player.controller as KeyController : null;
         if(controller != null && !this.pullControlLocked)
         {
            this.pullControlLocked = true;
            API.player.stopPathFind();
            API.player.setVelocity({
               "x":0,
               "y":0
            });
            controller.setDirInControl(false,this.pullControlReason);
            setTimeout(this.releasePullControl,Math.max(this.pullDuration,this.pullHoldDuration) + 50);
         }
      }
      
      private function releasePullControl() : void
      {
         var controller:KeyController = API.player == null ? null : API.player.controller as KeyController;
         if(controller != null && this.pullControlLocked)
         {
            controller.setDirInControl(true,this.pullControlReason);
         }
         this.pullControlLocked = false;
      }
      
      private function finishPull() : void
      {
         var index:int = activeChibakuPullEffects.indexOf(this);
         if(index != -1)
         {
            activeChibakuPullEffects.splice(index,1);
         }
         this.releasePullControl();
         EffectHandler.getInstance().remove(this);
      }
      
      private function tickPull(param1:int) : void
      {
         var progress:Number = Number(NaN);
         var index:int = 0;
         var target:AbstractLifeObject = null;
         var startPosition:Point = null;
         var targetPosition:Point = null;
         var localTarget:Character = null;
         var duration:int = 0;
         var finishAt:int = 0;
         var allComplete:Boolean = true;
         this.pullElapsed += Math.max(0,param1);
         if(this.pullTargets == null || this.pullTargets.length == 0 || this.pullDuration <= 0)
         {
            this.finishPull();
            return;
         }
         this.lockPullControl();
         finishAt = Math.max(this.pullDuration,this.pullHoldDuration);
         if(this.pullElapsed < finishAt && this.pullElapsed - this.pullLastApplied < PULL_POSITION_STEP_MS)
         {
            return;
         }
         this.pullLastApplied = this.pullElapsed;
         while(index < this.pullTargets.length)
         {
            target = this.pullTargets[index] as AbstractLifeObject;
            startPosition = this.pullStartPositions[index] as Point;
            targetPosition = this.pullTargetPositions[index] as Point;
            duration = this.pullDurations != null && index < this.pullDurations.length ? int(this.pullDurations[index]) : this.pullDuration;
            progress = duration <= 0 ? 1 : Math.min(1,this.pullElapsed / duration);
            if(progress < 1)
            {
               allComplete = false;
            }
            if(target != null && startPosition != null && targetPosition != null)
            {
               localTarget = target as Character;
               if(!target.isDie)
               {
                  target.movementAction = target is Monster && !(target as Monster).hasJumpAction ? MobAction.stand : MovementAction.JUMP;
               }
               target.setVelocity({
                  "x":0,
                  "y":0
               });
               if(localTarget != null)
               {
                  localTarget.stopPathFind();
                  if(localTarget == API.player)
                  {
                     localTarget.cameraTurnThisTick = true;
                  }
               }
               target.setPosition({
                  "x":startPosition.x + (targetPosition.x - startPosition.x) * progress,
                  "y":startPosition.y + (targetPosition.y - startPosition.y) * progress
               });
            }
            index++;
         }
         if(allComplete && (this.pullHoldDuration <= 0 || this.pullElapsed >= this.pullHoldDuration))
         {
            localTarget = this.pullTargets.indexOf(API.player) == -1 ? null : API.player;
            if(localTarget != null)
            {
               localTarget.grounded = localTarget.landed = false;
               localTarget.currFoothold = null;
               localTarget.isApplyVelocity = true;
            }
            this.finishPull();
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Monster = null;
         if(this.chibakuVisual)
         {
            this.tickChibakuVisual(param1);
            return;
         }
         if(this.knockBackSemantic)
         {
            this.tickKnockBack(param1);
            return;
         }
         if(this.knockUpSemantic)
         {
            this.tickKnockUp(param1);
            return;
         }
         if(this.pullSemantic)
         {
            this.tickPull(param1);
            return;
         }
         this.pastTime += param1;
         var _loc2_:int = speed * param1 / this.totalTime;
         if(Boolean(character) && speed > 0)
         {
            _loc3_ = this.helper.getRushPositionInfo(character.getPosition(),character.currFoothold,direction,_loc2_);
            if(_loc3_)
            {
               character.setFoothold(_loc3_.foothold,_loc3_.position);
               character.invalidate(Invalidation.POSITION);
               character.cameraTurnThisTick = true;
               API.world.bgFlagHandler.stopPicking();
            }
         }
         else if(attackInfo.charId == API.player.objectId)
         {
            if(attackInfo.mobs.length > 0)
            {
               for each(_loc4_ in attackInfo.mobs)
               {
                  _loc5_ = API.monsterHandler.monsters[_loc4_];
                  if(!(!_loc5_ || _loc5_.isDie || _loc5_.isHitAway))
                  {
                     _loc3_ = this.helper.getRushPositionInfo(_loc5_.getPosition(),_loc5_.currFoothold,direction,_loc2_);
                     if(_loc3_)
                     {
                        _loc5_.setFoothold(_loc3_.foothold,_loc3_.position);
                     }
                  }
               }
            }
         }
         speed -= param1;
         if(speed < 0)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
   }
}

