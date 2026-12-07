package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.executes.AttackExecute;
   import com.mxw.roles.ai.utils.FrameManage;
   import com.mxw.roles.enums.MobAction;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class ProtectMonsterAIController extends MonsterParameter
   {
      
      private static const ZHAO_HUAN_MOB_TIME:int = 30;
      
      private var _lastZhaoHuanTime:Number = 0;
      
      private var _isFinished:Boolean = false;
      
      public function ProtectMonsterAIController()
      {
         super();
      }
      
      private function getAttackMob() : Monster
      {
         var _loc3_:Monster = null;
         var _loc1_:int = _monster.attacMobs ? int(_monster.attacMobs.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = API.monsterHandler.monsters[_monster.attacMobs[_loc2_]];
            if(Boolean(_loc3_) && !_loc3_.isDie)
            {
               if(!_attackTarget || _attackTarget.objectId != _loc3_.objectId)
               {
                  return _loc3_;
               }
            }
            _loc2_++;
         }
         return null;
      }
      
      private function stopMonster() : void
      {
         _monster.standMonster();
      }
      
      private function pathToPoint(param1:Point) : void
      {
         _monster.setMovementAction(MobAction.stand);
         _monster.pathHandler.pathFind({
            "x":param1.x,
            "y":param1.y
         });
      }
      
      public function stopAI() : void
      {
         _monster.AIStop = true;
         if(_monster.pathHandler != null)
         {
            _monster.pathHandler.isPathing = false;
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc3_:Object = null;
         if(_monster.AIStop)
         {
            return;
         }
         if(_monster.buff_stun)
         {
            this.stopMonster();
            return;
         }
         if(!synchroCheck())
         {
            return;
         }
         if(Boolean(_attackTarget) && _attackTarget.isDie)
         {
            _attackTarget = null;
         }
         if(!_attackTarget)
         {
            _attackTarget = this.getAttackMob();
         }
         var _loc2_:int = getTimer();
         if((_loc2_ - this._lastZhaoHuanTime) / 1000 >= ProtectMonsterAIController.ZHAO_HUAN_MOB_TIME && !this._isFinished && !_monster.isDie)
         {
            this._lastZhaoHuanTime = _loc2_;
            _loc3_ = AttackExecute.getInstance().getZhaoHuanSkill(_monster);
            executeUseFullSkill(_loc3_.skillInfo,_loc3_.index,true);
         }
         if(_attackTarget)
         {
            this.attackMob();
         }
         else if(!_monster.pathHandler.isPathing && _monster.spawnInfo.hasTargetPos)
         {
            this.pathToPoint(_monster.spawnInfo.targetPosition);
         }
         this.onFinishEscort();
      }
      
      private function onFinishEscort() : void
      {
         if(_monster.spawnInfo.hasTargetPos)
         {
            if(Math.abs(_monster.x - _monster.spawnInfo.targetPosition.x) < 100 && Math.abs(_monster.y - _monster.spawnInfo.targetPosition.y) < 100)
            {
               if(!this._isFinished)
               {
                  API.client.requestCopy_finishEscort();
                  this._isFinished = true;
               }
            }
         }
      }
      
      private function attackMob() : void
      {
         var _loc1_:int = 0;
         if(_monster.isDie)
         {
            return;
         }
         if(_crtScript == null)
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
               if(GeomUtil.getDistance(_monster.x,_monster.y,_attackTarget.x,_attackTarget.y) < 60)
               {
                  _loc1_ = GeomUtil.getRectangleDirection(_monster.outerBodyRect,_attackTarget.outerBodyRect);
                  _crtScript = [FrameManage.AddFrame_Stand(_loc1_)];
               }
               else if(_attackTarget.currFoothold)
               {
                  _crtScript = [FrameManage.AddFrame_Stand(_monster.direction)];
                  _pathFindPt = _attackTarget;
               }
            }
         }
         executeScript();
      }
   }
}

