package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.PlayerMonster;
   import com.mxw.roles.ai.executes.AttackExecute;
   import com.mxw.roles.controllers.AbstractController;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.roles.mobAttack.MobAttackTool;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.utils.getTimer;
   
   public class MonsterParameter extends AbstractController
   {
      
      public static const STATE_UNKNOWN:int = -1;
      
      public static const STATE_STAND:int = 1;
      
      public static const STATE_MOVE_FREE:int = 2;
      
      public static const STATE_MOVE_BACK:int = 3;
      
      public static const STATE_ANGRO:int = 4;
      
      protected var _crtScriptIndex:int = 0;
      
      protected var _pathFindPt:Object;
      
      private var _lastAttackTime:int;
      
      protected var _dir:int = 0;
      
      protected var _crtScript:Array = null;
      
      private var _lastPt:Object;
      
      protected var _monster:Monster;
      
      protected var _attackTarget:AbstractLifeObject;
      
      protected var _angroAtPlayer:Boolean = false;
      
      protected var _currentState:int = 0;
      
      public function MonsterParameter()
      {
         super();
      }
      
      override public function tickEnd(param1:int) : void
      {
         this.changeCheck(param1);
      }
      
      protected function executeUseFullSkill(param1:SkillInfo, param2:int, param3:Boolean = true) : void
      {
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:int = 0;
         var _loc4_:MobSkillInfo = new MobSkillInfo();
         _loc4_.mobOid = this._monster.objectId;
         _loc4_.stance = param2;
         _loc4_.direction = this._monster.direction;
         _loc4_.skillId = param1.id;
         _loc4_.skillLevel = param1.skillLevel;
         _loc4_.skillPos_x = this._monster.x;
         _loc4_.skillPos_y = this._monster.y;
         _loc4_.mobs = [this._monster.objectId];
         var _loc5_:Array = [];
         _loc4_.summons = _loc5_;
         if(param1.id == Job0.summon || param1.id == Job0.summonSelf)
         {
            _loc7_ = MobAttackTool.getMobSkills(this._monster.mobId);
            _loc8_ = _loc7_ != null ? _loc7_[param2] : null;
            _loc9_ = _loc8_ != null ? _loc8_["summon"] : null;
            for each(_loc10_ in _loc9_)
            {
               _loc5_.push(_loc10_);
            }
         }
         var _loc6_:MonsterAttackInfo = new MonsterAttackInfo();
         _loc6_.objectId = _loc4_.mobOid;
         _loc6_.action = _loc4_.stance;
         _loc6_.direction = _loc4_.direction;
         _loc6_.skillPos_x = _loc4_.skillPos_x;
         _loc6_.skillPos_y = _loc4_.skillPos_y;
         _loc6_.skillId = _loc4_.skillId;
         _loc6_.skillLevel = _loc4_.skillLevel;
         _loc6_.players = [];
         API.client.requestMobSkill(_loc4_);
         if(param3)
         {
            API.attackHandler.addMonsterAttack(_loc6_);
            this.recordCd(_loc6_,param2);
         }
      }
      
      private function recordCd(param1:MonsterAttackInfo, param2:int) : void
      {
         var _loc3_:int = MobAttackTool.getSkillCD(this._monster.mobId,param2);
         _loc3_ = _loc3_ == 0 ? SkillDataTool.getSkillCooltime(param1.skillId,param1.skillLevel) : _loc3_;
         _loc3_ = _loc3_ == 0 ? 1200 : _loc3_;
         this._monster.attackCDList[param1.skillId + param2 * 10000000] = {
            "pastTime":0,
            "totalTime":_loc3_
         };
         AttackExecute.getInstance().resetSkill(this._monster);
         var _loc4_:int = this._monster is PlayerMonster ? 600 : 1000;
         AttackExecute.getInstance().applyDATSkillsPublicCD(_loc4_,this._monster);
         AttackExecute.getInstance().applyForcedskillsPublicCD(_loc4_,this._monster);
      }
      
      public function resetSkill() : void
      {
         if(this._currentState != MonsterParameter.STATE_ANGRO || getTimer() - this._lastAttackTime > 5000)
         {
            this._lastAttackTime = getTimer();
            AttackExecute.getInstance().resetSkill(this._monster);
         }
      }
      
      protected function executeScript() : void
      {
         var _loc1_:Object = null;
         var _loc2_:SkillInfo = null;
         var _loc3_:int = 0;
         this._monster.isApplyVelocity = true;
         if(this._crtScript != null)
         {
            _loc1_ = this._crtScript[this._crtScriptIndex];
            if(!_loc1_)
            {
               this._crtScript = null;
               this._crtScriptIndex = 0;
               return;
            }
            ++this._crtScriptIndex;
            if(Boolean(_loc1_.x) && Boolean(_loc1_.y))
            {
               this._monster.setVelocity({
                  "x":_loc1_.x,
                  "y":_loc1_.y
               });
            }
            else if(_loc1_.x)
            {
               this._monster.setVelocity({
                  "x":_loc1_.x,
                  "y":0
               });
            }
            else if(_loc1_.y)
            {
               this._monster.setVelocity({
                  "x":0,
                  "y":_loc1_.y
               });
            }
            else
            {
               this._monster.setVelocity({
                  "x":0,
                  "y":0
               });
            }
            if(_loc1_.hasOwnProperty("direction"))
            {
               this._monster.direction = _loc1_.direction;
            }
            if(this._monster.aiState != this._currentState)
            {
               this._monster.aiState = this._currentState;
               if(Config.DEBUG_AI)
               {
                  if(!this._monster.aiText)
                  {
                     this._monster.aiText = new TextField();
                     this._monster.aiText.mouseEnabled = false;
                     this._monster.aiText.x = -20;
                     this._monster.aiText.y = 20;
                     this._monster.aiText.backgroundColor = 0;
                     this._monster.aiText.textColor = 16777215;
                     this._monster.addChild(this._monster.aiText);
                  }
                  switch(this._monster.aiState)
                  {
                     case STATE_ANGRO:
                        this._monster.aiText.text = "战斗状态";
                        break;
                     case STATE_MOVE_BACK:
                        this._monster.aiText.text = "回家状态";
                        break;
                     case STATE_MOVE_FREE:
                        this._monster.aiText.text = "自由状态";
                  }
               }
            }
            if(_loc1_.movementAction)
            {
               this._monster.movementAction = _loc1_.movementAction;
               if(this.isAttack(this._monster.movementAction,this._monster))
               {
                  _loc2_ = _loc1_["skillInfo"] as SkillInfo;
                  _loc3_ = int(_loc1_["index"]);
                  if(SkillDataTool.isSkillUseful(_loc2_.id))
                  {
                     this.executeUseFullSkill(_loc2_,_loc3_);
                  }
                  else
                  {
                     this.executeSkill(_loc2_,_loc3_);
                  }
               }
            }
            if(_loc1_.angroAtPlayer != null && _loc1_.angroAtPlayer != undefined)
            {
               if(this._monster.angroAtPlayer && !_loc1_.angroAtPlayer)
               {
                  API.client.requestStopMonsterAggro(this._monster.objectId);
               }
               this._monster.angroAtPlayer = _loc1_.angroAtPlayer;
            }
            if(_loc1_.isAttack != null && _loc1_.isAttack != undefined)
            {
               this._monster.isAttack = _loc1_.isAttack;
            }
            if(this._pathFindPt)
            {
               if(this._lastPt != this._pathFindPt || !this._monster.pathHandler.isPathing)
               {
                  this._monster.pathHandler.pathFind(new Point(this._pathFindPt.x,this._pathFindPt.y - 10));
                  this._lastPt = this._pathFindPt;
                  this._pathFindPt = null;
               }
            }
         }
      }
      
      protected function isAttack(param1:int, param2:Monster) : Boolean
      {
         var _loc3_:Boolean = false;
         if(param2 is PlayerMonster)
         {
            _loc3_ = Action.isAttack(param1);
         }
         else
         {
            _loc3_ = MobAction.isAttack(param1);
         }
         return _loc3_;
      }
      
      protected function executeSkill(param1:SkillInfo, param2:int) : void
      {
         var _loc3_:MonsterAttackInfo = new MonsterAttackInfo();
         _loc3_.objectId = this._monster.objectId;
         _loc3_.action = param2;
         _loc3_.direction = this._monster.direction;
         _loc3_.skillPos_x = this._monster.x;
         _loc3_.skillPos_y = this._monster.y;
         _loc3_.skillId = param1.id;
         _loc3_.skillLevel = param1.skillLevel;
         if(this._attackTarget is Monster)
         {
            _loc3_.mobs = [this._attackTarget.objectId];
         }
         else
         {
            _loc3_.players = AttackExecute.getInstance().getTargetChars(this._monster,_loc3_.skillId,param2);
         }
         API.client.requestMonsterAttack(_loc3_);
         API.attackHandler.addMonsterAttack(_loc3_);
         this.recordCd(_loc3_,param2);
      }
      
      override public function set target(param1:AbstractLifeObject) : void
      {
         super.target = param1;
         this._monster = param1 as Monster;
      }
      
      protected function changeCheck(param1:Number) : void
      {
         this._dir = 0;
         AttackExecute.getInstance().updateAttackCD(param1,this._monster);
         if(Boolean(this._monster.pathHandler) && this._monster.pathHandler.isPathing)
         {
            return;
         }
         if(this._monster.currFoothold == null && this._monster.oldFoothold != null)
         {
            if(!this._monster.mobData.info.boss || !this._monster.canJumpNow())
            {
               this._monster.grounded = this._monster.landed = true;
               this._monster.currFoothold = this._monster.oldFoothold;
               this._monster.isApplyVelocity = false;
               this._currentState = STATE_MOVE_FREE;
               if(!this._monster.canJumpNow())
               {
                  if(this._monster.angroAtPlayer)
                  {
                     API.client.requestStopMonsterAggro(this._monster.objectId);
                     this._monster.angroAtPlayer = false;
                  }
                  this._dir = this._monster.direction == Direction.LEFT ? 1 : -1;
                  this._monster.pathHandler.pathFind(this._monster.birthPoint);
               }
               this.resetScript();
            }
         }
         if(this._monster.leftBlock || this._monster.rightBlock)
         {
            this.resetScript();
         }
         if(this._crtScript != null)
         {
            if(this._crtScript[this._crtScriptIndex] == undefined)
            {
               this.resetScript();
               return;
            }
         }
      }
      
      protected function resetScript(param1:Array = null) : void
      {
         this._crtScript = param1;
         this._crtScriptIndex = 0;
      }
      
      protected function synchroCheck() : Boolean
      {
         if(!this._monster.hasFlyAction && this._monster.currFoothold == null)
         {
            return false;
         }
         if(this._monster.isHit)
         {
            return false;
         }
         if(this._monster.isAttack)
         {
            return false;
         }
         if(this._monster.isSkill)
         {
            return false;
         }
         return true;
      }
   }
}

