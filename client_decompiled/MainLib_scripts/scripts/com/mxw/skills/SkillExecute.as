package com.mxw.skills
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.map.data.MapData;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.MarryTable;
   import com.mxw.roles.Monster;
   import com.mxw.roles.NPC;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import com.mxw.skills.skills.CommonAttack;
   import flash.geom.Rectangle;
   
   public class SkillExecute
   {
      
      private static var _instance:SkillExecute;
      
      public static const avoidCheckDistance:int = 50;
      
      public static const avoidDistance:int = 60;
      
      private var _lastSkillId:int = -1;
      
      public function SkillExecute()
      {
         super();
      }
      
      public static function getInstance() : SkillExecute
      {
         if(_instance == null)
         {
            _instance = InstanceManager.createSingletonInstance(SkillExecute);
         }
         return _instance;
      }
      
      private function __confirm(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.checkAndFire(this._lastSkillId);
         }
         this._lastSkillId = -1;
      }
      
      protected function moveToAttack() : void
      {
         var _loc5_:MapData = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:* = undefined;
         var _loc1_:Object = API.targetHandler;
         var _loc2_:int = int(_loc1_.defaultSkill);
         var _loc3_:AbstractLifeObject = _loc1_.curTarget;
         var _loc4_:Character = API.world.player;
         if(API.skillHandler.isYuedu)
         {
            _loc1_.toAttackAnemy = false;
         }
         API.world.pathPindingGuajiHandler.stop();
         if(SkillDataTool.isLongCdSkill(_loc2_) && Boolean(API.skillHandler.isCooling(_loc2_)) || !AbstractAttackSkill.canUseSkill(_loc2_))
         {
            _loc2_ = 0;
         }
         else if(Job0.isSkillForbiden(_loc2_))
         {
            _loc1_.defaultSkill = _loc2_ = 0;
         }
         if(Boolean(_loc1_.toAttackAnemy) && Boolean(API.skillHandler.canAttack(_loc3_)) && AbstractAttackSkill.canUseSkill(_loc2_))
         {
            Util.CE_Init();
            if(AbstractAttackSkill.canReachTarget(_loc2_,_loc3_) && Boolean(_loc4_.currFoothold))
            {
               Util.CE_Check();
               Util.CE_Init();
               _loc5_ = API.map.data;
               _loc6_ = _loc5_.rightWall.x1 - 10;
               _loc7_ = _loc5_.leftWall.x1 + 10;
               if(_loc4_.currFoothold && _loc4_.currFoothold == _loc3_.currFoothold && Math.abs(_loc4_.x - _loc3_.x) < avoidCheckDistance && _loc3_.x + avoidDistance < _loc6_ && _loc3_.x - avoidDistance > _loc7_ && (_loc3_.currFoothold.x2 - _loc3_.x > avoidDistance || _loc3_.currFoothold.x1 - _loc3_.x < -avoidDistance))
               {
                  if(!(_loc4_.isGPathFinding() || !(_loc4_.controller as KeyController).pathFindStateEnable))
                  {
                     if(_loc3_.currFoothold.x2 - _loc3_.x > avoidDistance && _loc3_.currFoothold.x1 - _loc3_.x < -avoidDistance)
                     {
                        if(_loc3_.x > _loc4_.x)
                        {
                           _loc8_ = _loc3_.currFoothold.getPointByX(_loc3_.x - avoidDistance);
                        }
                        else
                        {
                           _loc8_ = _loc3_.currFoothold.getPointByX(_loc3_.x + avoidDistance);
                        }
                     }
                     else if(_loc3_.currFoothold.x2 - _loc3_.x > avoidDistance)
                     {
                        _loc8_ = _loc3_.currFoothold.getPointByX(_loc3_.x + avoidDistance);
                     }
                     else
                     {
                        _loc8_ = _loc3_.currFoothold.getPointByX(_loc3_.x - avoidDistance);
                     }
                  }
                  if(_loc8_)
                  {
                     _loc4_.pathFind(_loc8_.x,_loc8_.y - 5);
                  }
               }
               else if(!API.skillHandler.isCooling(_loc2_))
               {
                  Util.CE_Check();
                  API.player.direction = GeomUtil.getRectangleDirection(API.player.outerBodyRect,_loc3_["outerBodyRect"]);
                  API.skillHandler.fireSkill(_loc2_);
               }
               else
               {
                  _loc4_.stopPathFind();
               }
            }
            else if(!_loc4_.isGPathFinding() && (_loc4_.controller as KeyController).pathFindStateEnable)
            {
               if(GeomUtil.getDistance(_loc4_.x,_loc4_.y,_loc3_.x,_loc3_.y) > 30)
               {
                  if(_loc3_ is Character && _loc3_.climbing && _loc4_.x - _loc3_.x < 10)
                  {
                     _loc1_.toAttackAnemy = false;
                  }
                  else if(!API.guajiHandler.isWrong(_loc3_) || !API.guajiHandler.isStart)
                  {
                     if(_loc4_.pathFind(_loc3_.x,_loc3_.y - 5) != 1)
                     {
                        API.guajiHandler.signWrong(_loc3_);
                        _loc1_.toAttackAnemy = false;
                        _loc3_ = null;
                     }
                  }
                  else
                  {
                     _loc1_.toAttackAnemy = false;
                  }
               }
               else if(_loc3_ is Monster && Boolean(_loc3_["outerBodyRect"]))
               {
                  _loc4_.direction = GeomUtil.getRectangleDirection(_loc4_.outerBodyRect,_loc3_["outerBodyRect"]);
               }
            }
            if(API.healHandler.nowInHeal)
            {
               API.healHandler.requestHealStop();
            }
         }
         else
         {
            _loc1_.toAttackAnemy = false;
            if(_loc4_.isPathFinding() && !_loc4_.climbing)
            {
               _loc4_.stopPathFind();
            }
         }
      }
      
      public function checkAndFire(param1:int, param2:Boolean = false) : void
      {
         var _loc4_:AbstractLifeObject = null;
         var _loc5_:AbstractLifeObject = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Rectangle = null;
         var _loc8_:Rectangle = null;
         var _loc9_:Rectangle = null;
         var _loc10_:Monster = null;
         var _loc11_:Character = null;
         var _loc12_:Flag = null;
         var _loc13_:AbstractLifeObject = null;
         var _loc14_:Character = null;
         var _loc15_:AbstractLifeObject = null;
         API.world.pathPindingGuajiHandler.stop();
         if(Job0.isSkillForbiden(param1))
         {
            param1 = 0;
         }
         if(param1 != Job0.AddAttack && param1 != Job0.AddDefence && API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            if(this._lastSkillId == -1)
            {
               this._lastSkillId = param1;
               API.gameKey.setKeyControl(1,0);
               API.ui.showMessageDialog(CNCore.SHUANGXIU_ZHONGDUAN,API.stage,this.__confirm,true,1 | 2);
            }
            return;
         }
         var _loc3_:* = API.targetHandler;
         if(param1 == _loc3_.defaultSkill && Boolean(_loc3_.toAttackAnemy) && _loc3_.curTarget == _loc3_.viewTarget)
         {
            return;
         }
         if(param1 == Job0.couple5)
         {
            _loc4_ = _loc3_.getSpouse();
            if(_loc4_ != null && !DisplayUtil.outOfStage(_loc4_,false))
            {
               _loc3_.toAttackAnemy = false;
               _loc3_.toBuff = true;
               _loc3_.viewTarget = _loc4_;
               _loc3_.curTarget = _loc4_;
               _loc3_.buffSkill = param1;
            }
         }
         else if(param1 == Job0.couple6)
         {
            _loc4_ = _loc3_.getSpouse();
            if(_loc4_ == null)
            {
               return;
            }
            _loc5_ = _loc3_.getSpouseTarget();
            if(_loc5_ == null)
            {
               _loc3_.curTarget = null;
               _loc3_.viewTarget = null;
               API.skillHandler.fireSkill(param1);
               return;
            }
            _loc6_ = SkillDataTool.getSkillHitRect(param1);
            _loc7_ = _loc6_.clone();
            _loc7_.left = -_loc6_.right;
            _loc7_.right = _loc7_.left + _loc6_.width;
            _loc6_.offset(_loc4_.x,_loc4_.y);
            _loc7_.offset(_loc4_.x,_loc4_.y);
            _loc8_ = _loc5_["outerBodyRect"];
            if(_loc6_.intersects(_loc8_) || _loc7_.intersects(_loc8_))
            {
               if(_loc5_ is Character)
               {
                  if(API.pvpHandler.canAttackSpousePlayer(_loc4_,_loc5_))
                  {
                     _loc3_.curTarget = _loc5_;
                     _loc3_.viewTarget = _loc5_;
                  }
                  else
                  {
                     _loc3_.curTarget = null;
                     _loc3_.viewTarget = null;
                  }
               }
               else
               {
                  _loc3_.curTarget = _loc5_;
                  _loc3_.viewTarget = _loc5_;
               }
            }
            else
            {
               _loc3_.curTarget = null;
               _loc3_.viewTarget = null;
            }
            API.skillHandler.fireSkill(param1);
         }
         else if(param1 == Job0.feint8 || param1 == Job0.feint13)
         {
            _loc13_ = API.targetHandler.viewTarget ? API.targetHandler.viewTarget : API.targetHandler.curTarget;
            if(!(_loc13_ is Character) || !(_loc13_ as Character).isDead())
            {
               API.targetHandler.toAttackAnemy = false;
               API.ui.addNotice("请先选中当前场景内尚未复活的死亡玩家");
               return;
            }
            if(Boolean(API.skillHandler.isCooling(param1)) || !AbstractAttackSkill.canUseSkill(param1))
            {
               return;
            }
            API.targetHandler.viewTarget = _loc13_;
            API.targetHandler.curTarget = _loc13_;
            API.targetHandler.toAttackAnemy = false;
            API.player.stopPathFind();
            if(Boolean(API.player.outerBodyRect) && Boolean(_loc13_.outerBodyRect))
            {
               API.player.direction = GeomUtil.getRectangleDirection(API.player.outerBodyRect,_loc13_.outerBodyRect);
            }
            API.skillHandler.fireSkill(param1);
         }
         else if(param1 == Job0.SpecialSkill4)
         {
            _loc13_ = API.targetHandler.viewTarget ? API.targetHandler.viewTarget : API.targetHandler.curTarget;
            if(!(_loc13_ is Monster) && !(_loc13_ is Character) || _loc13_ is Character && (_loc13_ as Character).isDead())
            {
               API.targetHandler.toAttackAnemy = false;
               API.ui.addNotice("请选择同图怪物、敌对玩家或队友作为飞雷神目标");
               return;
            }
            if(Boolean(API.skillHandler.isCooling(param1)) || !AbstractAttackSkill.canUseSkill(param1))
            {
               return;
            }
            API.targetHandler.viewTarget = _loc13_;
            API.targetHandler.curTarget = _loc13_;
            API.targetHandler.toAttackAnemy = false;
            API.player.stopPathFind();
            if(Boolean(API.player.outerBodyRect) && Boolean(_loc13_.outerBodyRect))
            {
               API.player.direction = GeomUtil.getRectangleDirection(API.player.outerBodyRect,_loc13_.outerBodyRect);
            }
            API.skillHandler.fireSkill(param1);
         }
         else if(SkillDataTool.isSkillFireLocal(param1))
         {
            Util.CE_Init();
            if(!API.skillHandler.isCooling(param1))
            {
               Util.CE_Check();
               API.skillHandler.fireSkill(param1);
            }
         }
         else if(Job0.isRangeSkill(param1))
         {
            API.targetHandler.defaultSkill = param1;
            if(!param2)
            {
               _loc9_ = AbstractAttackSkill.getSkillHitRect(param1,API.player.getPosition(),API.player.direction);
               if(_loc9_.width > 500 || _loc9_.height > 500)
               {
                  Util.CE_Init();
                  Util.CE_Check();
               }
               if(!(Boolean(API.targetHandler.viewTarget) && Boolean(API.skillHandler.canAttack(API.targetHandler.viewTarget)) && _loc9_.intersects(API.targetHandler.viewTarget.outerBodyRect)))
               {
                  Util.CE_Init();
                  if(Boolean(API.skillHandler.isCooling(param1)) || !AbstractAttackSkill.canUseSkill(param1))
                  {
                     return;
                  }
                  Util.CE_Check();
                  for each(_loc10_ in API.monsterHandler.monsters)
                  {
                     if(Boolean(_loc10_.outerBodyRect) && _loc10_.outerBodyRect.intersects(_loc9_))
                     {
                        API.skillHandler.fireSkill(param1);
                        return;
                     }
                  }
                  for each(_loc11_ in API.characterHandler.characters)
                  {
                     if(!_loc11_.showHuSongIcon && _loc11_.outerBodyRect && _loc11_.outerBodyRect.intersects(_loc9_) && Boolean(API.skillHandler.canAttack(_loc11_)))
                     {
                        API.skillHandler.fireSkill(param1);
                        return;
                     }
                  }
                  for each(_loc12_ in API.flagHandler.flags)
                  {
                     if(Boolean(_loc12_.outerBodyRect) && _loc12_.outerBodyRect.intersects(_loc9_) && Boolean(API.skillHandler.canAttack(_loc12_)))
                     {
                        API.skillHandler.fireSkill(param1);
                        return;
                     }
                  }
               }
            }
            if(Boolean(API.targetHandler.viewTarget) && Boolean(API.skillHandler.canAttack(API.targetHandler.viewTarget)))
            {
               API.targetHandler.curTarget = API.targetHandler.viewTarget;
            }
            if(Boolean(API.targetHandler.curTarget) && Boolean(API.skillHandler.canAttack(API.targetHandler.curTarget)))
            {
               API.targetHandler.toAttackAnemy = true;
               API.player.stopPathFind();
            }
         }
         else
         {
            if(Boolean(API.targetHandler.viewTarget) && !(API.targetHandler.viewTarget is NPC))
            {
               API.targetHandler.curTarget = API.targetHandler.viewTarget;
            }
            _loc13_ = API.targetHandler.curTarget;
            if(Boolean(_loc13_) && !(_loc13_ is NPC) && !(_loc13_ is MarryTable))
            {
               if(_loc13_ is Monster)
               {
                  API.targetHandler.toAttackAnemy = true;
                  API.player.stopPathFind();
               }
               else if(_loc13_ is Flag)
               {
                  if(API.skillHandler.canAttack(_loc13_))
                  {
                     API.targetHandler.toAttackAnemy = true;
                     API.player.stopPathFind();
                  }
                  else
                  {
                     API.targetHandler.showNoAttackFlagMsg(_loc13_);
                  }
               }
               else if(_loc13_)
               {
                  if(API.skillHandler.canAttack(_loc13_))
                  {
                     API.targetHandler.toAttackAnemy = true;
                     API.player.stopPathFind();
                  }
                  else
                  {
                     API.ui.addNotice(API.pvpHandler.getNoAttackWarning(_loc13_));
                  }
               }
            }
            else
            {
               _loc14_ = API.player;
               _loc6_ = AbstractAttackSkill.getSkillHitRect(param1,_loc14_,_loc14_.direction);
               _loc15_ = CommonAttack.getNearestMonsterInArea(CommonAttack.toArray(API.monsterHandler.monsters),_loc6_);
               if(Boolean(_loc15_) && Boolean(_loc15_["outerBodyRect"]) && _loc6_.intersects(_loc15_["outerBodyRect"]))
               {
                  if(API.skillHandler.canAttack(_loc15_))
                  {
                     API.targetHandler.viewTarget = _loc15_;
                     API.targetHandler.curTarget = _loc15_;
                     API.targetHandler.toAttackAnemy = true;
                     API.player.stopPathFind();
                  }
               }
            }
            API.targetHandler.defaultSkill = param1;
         }
      }
      
      public function tick(param1:int) : void
      {
         if(API.targetHandler.toAttackAnemy)
         {
            this.moveToAttack();
         }
         else if(API.targetHandler.toBuff)
         {
            this.moveToBuff();
         }
      }
      
      protected function moveToBuff() : void
      {
         var _loc1_:Object = API.targetHandler;
         var _loc2_:int = int(_loc1_.buffSkill);
         var _loc3_:AbstractLifeObject = _loc1_.curTarget;
         var _loc4_:Character = API.world.player;
         if(_loc3_ == null || Boolean(API.skillHandler.isYuedu) || SkillDataTool.isLongCdSkill(_loc2_) && Boolean(API.skillHandler.isCooling(_loc2_)) || !AbstractAttackSkill.canUseSkill(_loc2_))
         {
            _loc1_.curTarget = null;
            _loc1_.toBuff = false;
         }
         if(_loc1_.toBuff)
         {
            if(API.healHandler.nowInHeal)
            {
               API.healHandler.requestHealStop();
            }
            if(AbstractAttackSkill.canReachTarget(_loc2_,_loc3_) && Boolean(_loc4_.currFoothold))
            {
               if(!API.skillHandler.isCooling(_loc2_))
               {
                  API.player.direction = GeomUtil.getRectangleDirection(API.player.outerBodyRect,_loc3_["outerBodyRect"]);
                  API.skillHandler.fireSkill(_loc2_);
               }
               else
               {
                  _loc4_.stopPathFind();
                  _loc1_.curTarget = null;
                  _loc1_.toBuff = false;
               }
            }
            else if(!_loc4_.isGPathFinding() && (_loc4_.controller as KeyController).pathFindStateEnable)
            {
               if(GeomUtil.getDistance(_loc4_.x,_loc4_.y,_loc3_.x,_loc3_.y) > 30)
               {
                  if(_loc3_ is Character && _loc3_.climbing && _loc4_.x - _loc3_.x < 10)
                  {
                     _loc1_.curTarget = null;
                     _loc1_.toBuff = false;
                  }
                  else if(!API.guajiHandler.isWrong(_loc3_) || !API.guajiHandler.isStart)
                  {
                     if(_loc4_.pathFind(_loc3_.x,_loc3_.y - 5) != 1)
                     {
                        API.guajiHandler.signWrong(_loc3_);
                        _loc1_.toBuff = false;
                        _loc1_.curTarget = null;
                     }
                  }
                  else
                  {
                     _loc1_.toBuff = false;
                     _loc1_.curTarget = null;
                  }
               }
            }
         }
         else
         {
            _loc1_.toBuff = false;
            _loc1_.curTarget = null;
            if(_loc4_.isPathFinding() && !_loc4_.climbing)
            {
               _loc4_.stopPathFind();
            }
         }
      }
   }
}

