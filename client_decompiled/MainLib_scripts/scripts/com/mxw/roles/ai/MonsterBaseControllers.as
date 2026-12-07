package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.executes.AngroExecute;
   import com.mxw.roles.ai.executes.AttackExecute;
   import com.mxw.roles.ai.executes.ChaseExecute;
   import com.mxw.roles.ai.executes.FreeExecute;
   import com.mxw.roles.ai.utils.FrameManage;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MobAction;
   import flash.geom.Point;
   
   public class MonsterBaseControllers extends MonsterParameter
   {
      
      public function MonsterBaseControllers()
      {
         super();
      }
      
      public function stopAI() : void
      {
         _monster.AIStop = true;
         resetScript();
         if(_monster.pathHandler != null)
         {
            _monster.pathHandler.isPathing = false;
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         _attackTarget = this.getAttackTarget();
         if(_monster.AIStop)
         {
            return;
         }
         if(_monster.buff_stun)
         {
            _monster.setVelocity({"x":0});
            _monster.pathHandler.isPathing = false;
            _monster.movementAction = MobAction.stand;
            return;
         }
         if(!synchroCheck())
         {
            return;
         }
         if(_crtScript == null || _currentState == STATE_MOVE_FREE && _monster.angroAtPlayer)
         {
            if(!(!_monster.isDie && _monster.inControl))
            {
               return;
            }
            if(_monster.pathHandler.isPathing)
            {
               if(_attackTarget.isDie && _monster.angroAtPlayer)
               {
                  _monster.pathHandler.stopPathing();
               }
            }
            else if(!AIParameter.isInChaseArea(_monster,_monster) && _monster.angroAtPlayer || !AIParameter.isInPetrolArea(_monster,_monster) && !_monster.angroAtPlayer || _attackTarget.isDie && _monster.angroAtPlayer)
            {
               _crtScript = [FrameManage.AddFrame_MoveBack(_monster.direction,_monster.velocity)];
               _pathFindPt = _monster.birthPoint;
               _currentState = STATE_MOVE_BACK;
            }
            else if(_monster.angroAtPlayer)
            {
               if(!API.skillHandler.canBeAttack(_monster))
               {
                  _crtScript = [FrameManage.AddFrame_MoveBack(_monster.direction,_monster.velocity)];
                  _crtScriptIndex = 0;
                  _currentState = MonsterParameter.STATE_MOVE_BACK;
               }
               else
               {
                  resetSkill();
                  _currentState = MonsterParameter.STATE_ANGRO;
                  Util.CE_Init();
                  if(AttackExecute.getInstance().canFireSkillTo(_monster,_attackTarget))
                  {
                     _crtScript = AttackExecute.getInstance().ActionLogic(_monster,_attackTarget);
                     _crtScriptIndex = 0;
                  }
                  else
                  {
                     Util.CE_Check();
                     if(!AIParameter.isInChaseArea(_monster,_attackTarget))
                     {
                        _crtScript = [FrameManage.AddFrame_MoveBack(_monster.direction,_monster.velocity)];
                        _pathFindPt = _monster.birthPoint;
                        _currentState = MonsterParameter.STATE_MOVE_BACK;
                     }
                     else if(GeomUtil.getDistance(_monster.x,_monster.y,_attackTarget.x,_attackTarget.y) < 60)
                     {
                        _loc2_ = GeomUtil.getRectangleDirection(_monster.outerBodyRect,_attackTarget.outerBodyRect);
                        _crtScript = [FrameManage.AddFrame_Stand(_loc2_)];
                     }
                     else if(!_monster.canJumpNow() || _attackTarget.floor == _monster.floor)
                     {
                        if(Math.abs(_attackTarget.y - _monster.y) > 40 && _attackTarget.movementAction != Action.jump)
                        {
                           if(!_attackTarget.climbing)
                           {
                              _crtScript = AngroExecute.getInstance().MoveGetAngroLogic(new Point(_attackTarget.x,_attackTarget.y),_monster,_dir);
                           }
                           else
                           {
                              _crtScript = [FrameManage.AddFrame_MoveBack(_monster.direction,_monster.velocity)];
                              _pathFindPt = _monster.birthPoint;
                              _currentState = MonsterParameter.STATE_MOVE_BACK;
                           }
                        }
                        else
                        {
                           _crtScript = ChaseExecute.getInstance().MoveChaseLogic(new Point(_attackTarget.x,_attackTarget.y),_monster);
                        }
                     }
                     else if(_attackTarget.currFoothold)
                     {
                        _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                        _pathFindPt = _attackTarget;
                     }
                  }
               }
            }
            else if(Boolean(_monster.mobInfo.firstAttack == 1 && _attackTarget.currFoothold) && Boolean(!_attackTarget.climbing) && Boolean(API.skillHandler.canBeAttack(_monster)) && AIParameter.isInPetrolArea(_monster,_attackTarget))
            {
               _crtScript = AngroExecute.getInstance().MoveGetAngroLogic(new Point(_attackTarget.x,_attackTarget.y),_monster,_dir);
               _crtScript[0]["angroAtPlayer"] = true;
               _currentState = MonsterParameter.STATE_ANGRO;
            }
            else if(_monster.mobInfo.boss)
            {
               if(AIParameter.getDistanceFromBirthPoint(_monster) > 50)
               {
                  _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                  _pathFindPt = _monster.birthPoint;
                  _currentState = STATE_MOVE_FREE;
               }
               else
               {
                  _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                  _currentState = STATE_MOVE_FREE;
               }
            }
            else if(_monster.hasMoveAction)
            {
               _crtScript = FreeExecute.getInstance().MoveFreeLogic(_monster,_dir);
               _currentState = STATE_MOVE_FREE;
            }
            else
            {
               _currentState = STATE_STAND;
            }
         }
         executeScript();
      }
      
      private function getAttackTarget() : AbstractLifeObject
      {
         var _loc1_:Character = API.player;
         var _loc2_:Monster = API.monsterHandler.protectMob;
         if(Boolean(_loc2_) && !_loc2_.isDie)
         {
            if(_loc1_.isDie || Boolean(API.skillHandler.canBeAttack(_loc2_)))
            {
               return _loc2_;
            }
            return _loc1_;
         }
         return _loc1_;
      }
   }
}

