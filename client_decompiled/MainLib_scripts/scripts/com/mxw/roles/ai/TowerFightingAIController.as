package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.executes.AngroExecute;
   import com.mxw.roles.ai.executes.AttackExecute;
   import com.mxw.roles.ai.executes.ChaseExecute;
   import com.mxw.roles.ai.utils.FrameManage;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.roles.mobAttack.MobAttackTool;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.utils.getTimer;
   
   public class TowerFightingAIController extends MonsterParameter
   {
      
      private var _lastAttackTime:int;
      
      private var _isSentRemoveMsg:Boolean = false;
      
      private var destPoint:Point;
      
      public function TowerFightingAIController()
      {
         super();
      }
      
      override protected function executeScript() : void
      {
         var _loc1_:Object = null;
         var _loc2_:SkillInfo = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:* = undefined;
         var _loc8_:MobSkillInfo = null;
         var _loc9_:Array = null;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         var _loc13_:int = 0;
         var _loc14_:MonsterAttackInfo = null;
         var _loc15_:Object = null;
         var _loc16_:int = 0;
         _monster.isApplyVelocity = true;
         if(!synchroCheck())
         {
            return;
         }
         if(_crtScript != null)
         {
            _loc1_ = _crtScript[_crtScriptIndex];
            if(!_loc1_)
            {
               _crtScript = null;
               _crtScriptIndex = 0;
               return;
            }
            _crtScriptIndex += 1;
            if(Boolean(_loc1_.x) && Boolean(_loc1_.y))
            {
               _monster.setVelocity({
                  "x":_loc1_.x,
                  "y":_loc1_.y
               });
            }
            else if(_loc1_.x)
            {
               _monster.setVelocity({
                  "x":_loc1_.x,
                  "y":0
               });
            }
            else if(_loc1_.y)
            {
               _monster.setVelocity({
                  "x":0,
                  "y":_loc1_.y
               });
            }
            else
            {
               _monster.setVelocity({
                  "x":0,
                  "y":0
               });
            }
            if(_loc1_.hasOwnProperty("direction"))
            {
               _monster.direction = _loc1_.direction;
            }
            if(_monster.aiState != _currentState)
            {
               _monster.aiState = _currentState;
               if(Config.DEBUG_AI)
               {
                  if(!_monster.aiText)
                  {
                     _monster.aiText = new TextField();
                     _monster.aiText.mouseEnabled = false;
                     _monster.aiText.x = -20;
                     _monster.aiText.y = 20;
                     _monster.aiText.backgroundColor = 0;
                     _monster.aiText.textColor = 16777215;
                     _monster.addChild(_monster.aiText);
                  }
                  switch(_monster.aiState)
                  {
                     case STATE_ANGRO:
                        _monster.aiText.text = "战斗状态";
                        break;
                     case STATE_MOVE_BACK:
                        _monster.aiText.text = "回家状态";
                        break;
                     case STATE_MOVE_FREE:
                        _monster.aiText.text = "自由状态";
                  }
               }
            }
            if(_loc1_.movementAction)
            {
               _monster.movementAction = _loc1_.movementAction;
               if(MobAction.isAttack(_monster.movementAction))
               {
                  _loc2_ = _loc1_["skillInfo"] as SkillInfo;
                  _loc3_ = int(_loc1_["index"]);
                  if(SkillDataTool.isSkillUseful(_loc2_.id))
                  {
                     _loc8_ = new MobSkillInfo();
                     _loc8_.mobOid = _monster.objectId;
                     _loc8_.stance = _loc3_;
                     _loc8_.direction = _monster.direction;
                     _loc8_.skillId = _loc2_.id;
                     _loc8_.skillLevel = _loc2_.skillLevel;
                     _loc8_.skillPos_x = _monster.x;
                     _loc8_.skillPos_y = _monster.y;
                     _loc8_.mobs = [_monster.objectId];
                     _loc9_ = [];
                     _loc8_.summons = _loc9_;
                     if(_loc2_.id == Job0.summon || _loc2_.id == Job0.summonSelf)
                     {
                        _loc10_ = MobAttackTool.getMobSkills(_monster.mobId);
                        _loc11_ = _loc10_ != null ? _loc10_[_loc3_] : null;
                        _loc12_ = _loc11_ != null ? _loc11_["summon"] : null;
                        for each(_loc13_ in _loc12_)
                        {
                           _loc9_.push(_loc13_);
                        }
                     }
                     API.client.requestMobSkill(_loc8_);
                     _loc14_ = new MonsterAttackInfo();
                     _loc14_.objectId = _loc8_.mobOid;
                     _loc14_.action = _loc8_.stance;
                     _loc14_.direction = _loc8_.direction;
                     _loc14_.skillPos_x = _loc8_.skillPos_x;
                     _loc14_.skillPos_y = _loc8_.skillPos_y;
                     _loc14_.skillId = _loc8_.skillId;
                     _loc14_.skillLevel = _loc8_.skillLevel;
                     _loc14_.players = [];
                     API.attackHandler.addMonsterAttack(_loc14_);
                  }
                  else
                  {
                     _loc14_ = new MonsterAttackInfo();
                     _loc14_.objectId = _monster.objectId;
                     _loc14_.action = _loc3_;
                     _loc14_.direction = _monster.direction;
                     _loc14_.skillPos_x = _monster.x;
                     _loc14_.skillPos_y = _monster.y;
                     _loc14_.skillId = _loc2_.id;
                     _loc14_.skillLevel = _loc2_.skillLevel;
                     _loc14_.players = AttackExecute.getInstance().getTargetChars(_monster,_loc14_.skillId,_loc3_);
                     API.client.requestMonsterAttack(_loc14_);
                     API.attackHandler.addMonsterAttack(_loc14_);
                  }
                  _loc4_ = MobAttackTool.getSkillCD(_monster.mobId,_loc3_);
                  _loc4_ = _loc4_ == 0 ? SkillDataTool.getSkillCooltime(_loc14_.skillId,_loc14_.skillLevel) : _loc4_;
                  _loc4_ = _loc4_ == 0 ? 1200 : _loc4_;
                  _monster.attackCDList[_loc14_.skillId + _loc3_ * 10000000] = {
                     "pastTime":0,
                     "totalTime":_loc4_
                  };
                  _loc5_ = 1000;
                  _loc6_ = MobAttackTool.getMobSkills(_monster.mobId);
                  for(_loc7_ in _loc6_)
                  {
                     _loc15_ = _loc6_[_loc7_];
                     if(_loc15_ != null)
                     {
                        _loc16_ = _loc15_["skill"] + _loc7_ * 10000000;
                        if(!_monster.attackCDList[_loc16_] || _monster.attackCDList[_loc16_]["totalTime"] - _monster.attackCDList[_loc16_]["pastTime"] < _loc5_)
                        {
                           _monster.attackCDList[_loc16_] = {
                              "pastTime":0,
                              "totalTime":_loc5_
                           };
                        }
                     }
                  }
               }
            }
            if(_loc1_.angroAtPlayer != null && _loc1_.angroAtPlayer != undefined)
            {
               if(_monster.angroAtPlayer && !_loc1_.angroAtPlayer)
               {
                  API.client.requestStopMonsterAggro(_monster.objectId);
               }
               _monster.angroAtPlayer = _loc1_.angroAtPlayer;
            }
            if(_loc1_.isAttack != null && _loc1_.isAttack != undefined)
            {
               _monster.isAttack = _loc1_.isAttack;
            }
            if(_pathFindPt)
            {
               _monster.pathHandler.pathFind(new Point(_pathFindPt.x,_pathFindPt.y - 10));
               _pathFindPt = null;
            }
         }
      }
      
      override public function set target(param1:AbstractLifeObject) : void
      {
         super.target = param1;
         _monster = param1 as Monster;
         var _loc2_:Object = {"id":_monster.spawnInfo.tdPaths[0]};
         var _loc3_:Object = API.map.data.getPortalByFilter(_loc2_);
         this.destPoint = new Point(_loc3_.x,_loc3_.y);
         _monster.lastFightPoint = new Point(_monster.x,_monster.y);
      }
      
      override protected function changeCheck(param1:Number) : void
      {
         _dir = 0;
         AttackExecute.getInstance().updateAttackCD(param1,_monster);
         if(Boolean(_monster.pathHandler) && _monster.pathHandler.isPathing)
         {
            return;
         }
         if(_monster.currFoothold == null && _monster.oldFoothold != null && (!_monster.mobData.info.boss || !_monster.canJumpNow()))
         {
            _monster.grounded = _monster.landed = true;
            _monster.currFoothold = _monster.oldFoothold;
            _monster.isApplyVelocity = false;
            _currentState = STATE_MOVE_FREE;
            if(!_monster.canJumpNow())
            {
               if(_monster.angroAtPlayer)
               {
                  API.client.requestStopMonsterAggro(_monster.objectId);
                  _monster.angroAtPlayer = false;
               }
               _dir = _monster.direction == Direction.LEFT ? 1 : -1;
               _monster.pathHandler.pathFind(_monster.birthPoint);
            }
            resetScript();
         }
         if(_monster.leftBlock || _monster.rightBlock)
         {
            resetScript();
         }
         if(_crtScript != null)
         {
            if(_crtScript[_crtScriptIndex] == undefined)
            {
               resetScript();
               return;
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         if(Boolean(_monster.buff_stun) || this._isSentRemoveMsg)
         {
            _monster.setVelocity({"x":0});
            _monster.pathHandler.isPathing = false;
            _monster.movementAction = MobAction.stand;
            return;
         }
         if(_crtScript == null || _currentState == STATE_MOVE_FREE && _monster.angroAtPlayer)
         {
            if(!(!_monster.isDie && _monster.inControl))
            {
               return;
            }
            if(_monster.angroAtPlayer)
            {
               _monster.pathHandler.isPathing = false;
               if(!API.skillHandler.canBeAttack(_monster))
               {
                  _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                  _crtScript[0]["angroAtPlayer"] = false;
                  _pathFindPt = this.destPoint;
                  _currentState = STATE_MOVE_FREE;
               }
               else
               {
                  if(_currentState != MonsterParameter.STATE_ANGRO || getTimer() - this._lastAttackTime > 5000)
                  {
                     this._lastAttackTime = getTimer();
                     AttackExecute.getInstance().resetSkill(_monster);
                  }
                  _currentState = MonsterParameter.STATE_ANGRO;
                  if(AttackExecute.getInstance().canFireSkillTo(_monster,API.player))
                  {
                     if(_monster.isAttack)
                     {
                        return;
                     }
                     _crtScript = AttackExecute.getInstance().ActionLogic(_monster,API.player);
                     _crtScriptIndex = 0;
                     AttackExecute.getInstance().resetSkill(_monster);
                  }
                  else if(!this.isInCheaseArea(API.player))
                  {
                     _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                     _crtScript[0]["angroAtPlayer"] = false;
                     _pathFindPt = this.destPoint;
                     _currentState = STATE_MOVE_FREE;
                  }
                  else if(GeomUtil.getDistance(_monster.x,_monster.y,API.player.x,API.player.y) < 60)
                  {
                     _loc2_ = GeomUtil.getRectangleDirection(_monster.outerBodyRect,API.player.outerBodyRect);
                     _crtScript = [FrameManage.AddFrame_Stand(_loc2_)];
                  }
                  else if(API.player.floor == _monster.floor)
                  {
                     if(Math.abs(API.player.y - _monster.y) > 40 && API.player.movementAction != Action.jump)
                     {
                        if(!API.player.climbing)
                        {
                           _crtScript = AngroExecute.getInstance().MoveGetAngroLogic(new Point(API.player.x,API.player.y),_monster,_dir);
                        }
                        else
                        {
                           _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                           _crtScript[0]["angroAtPlayer"] = false;
                           _pathFindPt = this.destPoint;
                           _currentState = STATE_MOVE_FREE;
                        }
                     }
                     else
                     {
                        _crtScript = ChaseExecute.getInstance().MoveChaseLogic(new Point(API.player.x,API.player.y),_monster);
                     }
                  }
                  else
                  {
                     _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                     _crtScript[0]["angroAtPlayer"] = false;
                     _pathFindPt = this.destPoint;
                     _currentState = STATE_MOVE_FREE;
                  }
               }
            }
            else if(_monster.pathHandler.isPathing)
            {
               if(_currentState == STATE_MOVE_FREE)
               {
                  if(GeomUtil.getDistance(_monster.x,_monster.y,this.destPoint.x,this.destPoint.y) < 50)
                  {
                     API.client.requestMonsterRemove(_monster.objectId);
                     this._isSentRemoveMsg = true;
                  }
               }
               if(Boolean(API.player.isDie) && _monster.angroAtPlayer)
               {
                  _monster.pathHandler.stopPathing();
               }
            }
            else
            {
               _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
               _crtScript[0]["angroAtPlayer"] = false;
               _pathFindPt = this.destPoint;
               _currentState = STATE_MOVE_FREE;
            }
         }
         this.executeScript();
      }
      
      private function isInCheaseArea(param1:AbstractLifeObject) : Boolean
      {
         var _loc2_:int = _monster.mobInfo.areaChase;
         if(_loc2_ == 0)
         {
            _loc2_ = _monster.mobInfo.area;
         }
         _loc2_ *= 100;
         var _loc3_:Boolean = Math.abs(param1.x - _monster.lastFightPoint.x) < _loc2_;
         var _loc4_:Boolean = Math.abs(param1.y - _monster.lastFightPoint.y) < _loc2_ / 2;
         return _loc3_ && _loc4_;
      }
   }
}

